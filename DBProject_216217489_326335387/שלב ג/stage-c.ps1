[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('up','rebuild','verify','backup','restore-test','fingerprint','replay','down')]
    [string]$Action,
    [ValidatePattern('^[a-zA-Z0-9_-]+$')][string]$Machine = 'local'
)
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
function Invoke-StageSql {
    param([string]$Database, [string]$File, [switch]$Quiet)
    $options = @('-X', '-v', 'ON_ERROR_STOP=1')
    if ($Quiet) { $options += '-q' }
    Invoke-Compose exec -T db psql @options -d $Database -f "/stage/$File"
}

switch ($Action) {
    up { Invoke-Compose up -d --wait db pgadmin }
    rebuild {
        Invoke-Compose --profile pipeline up -d --wait db
        Invoke-Compose --profile pipeline run --rm --no-deps converter
        Invoke-Compose --profile pipeline run --rm --no-deps pipeline | Tee-Object -FilePath build/rebuild.log
    }
    verify { Invoke-StageSql hospital_integrated Verify.sql }
    replay {
        Invoke-Compose --profile pipeline run --rm --no-deps --entrypoint psql pipeline -X -v ON_ERROR_STOP=1 -d stage_c_lab_baseline -f /lab/Queries.sql |
            Tee-Object -FilePath build/lab_before.log
        Invoke-Compose --profile pipeline run --rm --no-deps --entrypoint psql pipeline -X -v ON_ERROR_STOP=1 -d hospital_integrated -f /lab/Queries.sql |
            Tee-Object -FilePath build/lab_after.log
        Invoke-StageSql hospital_integrated stage_b_rerun/run_pharmacy_queries_safely.sql |
            Tee-Object -FilePath build/pharmacy_replay.log
    }
    backup {
        Invoke-Compose exec -T db pg_dump -O -x -Fc -d hospital_integrated -f /build/backup3.dump
        Invoke-Compose exec -T db pg_dump -O -x -Fp -d hospital_integrated -f /build/backup3.sql
        Copy-Item -LiteralPath build/backup3.dump,build/backup3.sql -Destination .
        Get-FileHash -LiteralPath backup3.dump,backup3.sql |
            ForEach-Object { "$($_.Hash.ToLowerInvariant())  $([IO.Path]::GetFileName($_.Path))" } |
            Set-Content -Encoding utf8 build/backup3_sha256.txt
        Get-Content -LiteralPath build/backup3_sha256.txt
    }
    'restore-test' {
        Invoke-Compose exec -T db dropdb --if-exists stage_c_restore_test
        Invoke-Compose exec -T db createdb stage_c_restore_test
        Invoke-Compose exec -T db pg_restore --exit-on-error --no-owner --no-privileges -d stage_c_restore_test /stage/backup3.dump
        Invoke-StageSql stage_c_restore_test Verify.sql
        $original = @(Invoke-StageSql hospital_integrated fingerprint.sql -Quiet)
        $restored = @(Invoke-StageSql stage_c_restore_test fingerprint.sql -Quiet)
        if ($original.Count -eq 0 -or ($original -join "`n") -cne ($restored -join "`n")) {
            throw 'Fingerprint mismatch after restore.'
        }
        'PASS: restored business-table fingerprints match.'
    }
    fingerprint {
        Invoke-StageSql hospital_integrated fingerprint.sql -Quiet |
            Tee-Object -FilePath "build/fingerprint_$Machine.txt"
    }
    down { Invoke-Compose down }
}
