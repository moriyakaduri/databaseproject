[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('up','rebuild','test','backup','restore-test','down')]
    [string]$Action
)
# Stage D in its own Docker project (hospital_stage_d): PostgreSQL on 55434, pgAdmin on 18082.
#   up            start the database and pgAdmin
#   rebuild       restore Stage C's backup3 into hospital_stage4 and run every Stage D file
#   test          run TestPrograms.sql again
#   backup        write backup4.dump and backup4.sql into this folder
#   restore-test  restore backup4.dump into an empty database and run TestPrograms.sql on it
#   down          stop the containers (the data stays in the Docker volume)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { throw 'Docker Desktop CLI is unavailable.' }
docker info --format '{{.ServerVersion}}'
if ($LASTEXITCODE) { throw 'Start Docker Desktop and retry.' }
if (-not (Test-Path -LiteralPath .env)) {
    Copy-Item -LiteralPath .env.example -Destination .env
    throw 'Set POSTGRES_PASSWORD and PGADMIN_DEFAULT_PASSWORD in the new .env file, then retry.'
}

New-Item -ItemType Directory -Force -Path build | Out-Null
$compose = @('compose', '--env-file', '.env', '-f', 'docker/docker-compose.yml')

function Invoke-Compose {
    & docker @compose @args
    if ($LASTEXITCODE) { throw "Docker Compose failed with exit code $LASTEXITCODE." }
}

switch ($Action) {
    up { Invoke-Compose up -d --wait db pgadmin }
    rebuild {
        Invoke-Compose up -d --wait db
        Invoke-Compose exec -T db sh /stage/scripts/build_stage_d.sh | Tee-Object -FilePath build/rebuild.log
    }
    test {
        Invoke-Compose exec -T db psql -X -q -v ON_ERROR_STOP=1 -d hospital_stage4 -f /stage/TestPrograms.sql
    }
    backup {
        Invoke-Compose exec -T db pg_dump -O -x -Fc -d hospital_stage4 -f /build/backup4.dump
        Invoke-Compose exec -T db pg_dump -O -x -Fp -d hospital_stage4 -f /build/backup4.sql
        Copy-Item -LiteralPath build/backup4.dump,build/backup4.sql -Destination .
        Get-FileHash -LiteralPath backup4.dump,backup4.sql |
            ForEach-Object { "$($_.Hash.ToLowerInvariant())  $([IO.Path]::GetFileName($_.Path))" } |
            Set-Content -Encoding utf8 build/backup4_sha256.txt
        Get-Content -LiteralPath build/backup4_sha256.txt
    }
    'restore-test' {
        Invoke-Compose exec -T db dropdb --if-exists stage_d_restore_test
        Invoke-Compose exec -T db createdb stage_d_restore_test
        Invoke-Compose exec -T db pg_restore --exit-on-error --no-owner --no-privileges -d stage_d_restore_test /stage/backup4.dump
        Invoke-Compose exec -T db psql -X -q -v ON_ERROR_STOP=1 -d stage_d_restore_test -f /stage/TestPrograms.sql
        'PASS: backup4 restores and every Stage D check passes on the restored copy.'
    }
    down { Invoke-Compose down }
}
