-- Returns one JSON model input per invocation.
WITH relations AS (
    SELECT r.oid, r.relname FROM pg_class r
    JOIN pg_namespace n ON n.oid = r.relnamespace
    WHERE n.nspname = :'schema' AND r.relkind IN ('r','p')
), cols AS (
    SELECT r.relname AS tablename, a.attname AS name,
           format_type(a.atttypid, a.atttypmod) AS type, a.attnotnull AS required,
           nullif(a.attidentity, '') AS identity,
           pg_get_expr(d.adbin, d.adrelid) AS default, a.attnum AS position
    FROM relations r JOIN pg_attribute a ON a.attrelid = r.oid
    LEFT JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
    WHERE a.attnum > 0 AND NOT a.attisdropped
), keys AS (
    SELECT r.relname AS tablename, c.conname AS name, c.contype AS kind, t.relname AS target,
           c.convalidated AS validated, pg_get_constraintdef(c.oid) AS definition,
           ARRAY(SELECT a.attname FROM unnest(c.conkey) WITH ORDINALITY k(attnum, ordinality)
                 JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = k.attnum
                 ORDER BY k.ordinality) AS columns,
           ARRAY(SELECT a.attname FROM unnest(c.confkey) WITH ORDINALITY k(attnum, ordinality)
                 JOIN pg_attribute a ON a.attrelid = c.confrelid AND a.attnum = k.attnum
                 ORDER BY k.ordinality) AS target_columns
    FROM relations r JOIN pg_constraint c ON c.conrelid = r.oid
    LEFT JOIN pg_class t ON t.oid = c.confrelid
)
SELECT jsonb_build_object(
    'columns', (SELECT jsonb_agg(to_jsonb(cols) ORDER BY tablename, position) FROM cols),
    'keys', (SELECT jsonb_agg(to_jsonb(keys) ORDER BY tablename, name) FROM keys),
    'schema', :'schema'
);
