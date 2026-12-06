\pset format unaligned
\pset tuples_only on
SET timezone = 'UTC';
SET datestyle = 'ISO, YMD';
SET intervalstyle = 'postgres';
SELECT format(
  'SELECT %L || ''|'' || count(*) || ''|'' || md5(coalesce(string_agg(row_to_json(t)::text, E''\n'' ORDER BY %s), '''')) FROM %I.%I AS t',
  tbl.relname,
  string_agg(format('t.%I', a.attname), ', ' ORDER BY k.ordinality),
  ns.nspname, tbl.relname)
FROM pg_constraint c JOIN pg_class tbl ON c.conrelid = tbl.oid
JOIN pg_namespace ns ON ns.oid = tbl.relnamespace
CROSS JOIN LATERAL unnest(c.conkey) WITH ORDINALITY k(attnum, ordinality)
JOIN pg_attribute a ON a.attrelid = tbl.oid AND a.attnum = k.attnum
WHERE ns.nspname = 'public' AND c.contype = 'p'
GROUP BY ns.nspname, tbl.relname ORDER BY tbl.relname
\gexec
