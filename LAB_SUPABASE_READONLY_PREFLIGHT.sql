-- Elfat7 Lab — read-only Supabase preflight
-- Run this in Supabase Dashboard > SQL Editor for project:
-- zlrpaivzqibjlduefbxa
-- This script performs SELECTs only. It does not create, alter, or delete anything.
-- Review/export the result sets before any schema migration is proposed.

-- 1) Tables and Row Level Security status in exposed schemas
select
  n.nspname as schema_name,
  c.relname as table_name,
  c.relkind as relation_kind,
  c.relrowsecurity as rls_enabled,
  c.relforcerowsecurity as rls_forced
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname in ('public', 'storage')
  and c.relkind in ('r','p','v','m','f')
order by n.nspname, c.relname;

-- 2) Columns, types, defaults, and nullability
select
  table_schema, table_name, ordinal_position, column_name,
  data_type, udt_name, is_nullable, column_default
from information_schema.columns
where table_schema in ('public', 'storage')
order by table_schema, table_name, ordinal_position;

-- 3) Primary keys, foreign keys, unique and check constraints
select
  ns.nspname as schema_name,
  tbl.relname as table_name,
  con.conname as constraint_name,
  case con.contype
    when 'p' then 'PRIMARY KEY'
    when 'f' then 'FOREIGN KEY'
    when 'u' then 'UNIQUE'
    when 'c' then 'CHECK'
    else con.contype::text
  end as constraint_type,
  pg_get_constraintdef(con.oid, true) as definition
from pg_constraint con
join pg_class tbl on tbl.oid = con.conrelid
join pg_namespace ns on ns.oid = tbl.relnamespace
where ns.nspname in ('public', 'storage')
order by ns.nspname, tbl.relname, con.conname;

-- 4) RLS policies (including command, roles, USING and WITH CHECK)
select
  schemaname, tablename, policyname, permissive, roles,
  cmd, qual as using_expression, with_check
from pg_policies
where schemaname in ('public', 'storage')
order by schemaname, tablename, policyname;

-- 5) Triggers and trigger definitions
select
  event_object_schema as schema_name,
  event_object_table as table_name,
  trigger_name, event_manipulation, action_timing,
  action_orientation, action_statement
from information_schema.triggers
where event_object_schema in ('public', 'storage')
order by event_object_schema, event_object_table, trigger_name;

-- 6) Indexes
select
  schemaname, tablename, indexname, indexdef
from pg_indexes
where schemaname in ('public', 'storage')
order by schemaname, tablename, indexname;

-- 7) Views and materialized views
select
  schemaname, viewname, definition
from pg_views
where schemaname = 'public'
order by viewname;

select
  schemaname, matviewname, definition
from pg_matviews
where schemaname = 'public'
order by matviewname;

-- 8) Functions in public: inspect signatures and security mode before reuse
select
  n.nspname as schema_name,
  p.proname as function_name,
  pg_get_function_identity_arguments(p.oid) as arguments,
  pg_get_function_result(p.oid) as return_type,
  p.prosecdef as security_definer,
  l.lanname as language
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
join pg_language l on l.oid = p.prolang
where n.nspname = 'public'
order by p.proname, arguments;

-- 9) Storage buckets (metadata only; no file contents)
select id, name, public, file_size_limit, allowed_mime_types, created_at, updated_at
from storage.buckets
order by name;

-- 10) Storage policies
select
  schemaname, tablename, policyname, permissive, roles,
  cmd, qual as using_expression, with_check
from pg_policies
where schemaname = 'storage'
order by tablename, policyname;

-- 11) Existing staff authorization model (metadata only)
-- This checks whether staff_users exists and exposes its column layout;
-- it does not read staff records or personal data.
select table_schema, table_name, ordinal_position, column_name, data_type, is_nullable
from information_schema.columns
where table_schema = 'public' and table_name = 'staff_users'
order by ordinal_position;
