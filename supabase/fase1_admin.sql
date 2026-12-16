-- =====================================================================
--  BM Eventos · Fase 1: quién es administrador
--  Pega todo este archivo en Supabase → SQL Editor → New query → Run.
--  ANTES de pulsar Run, cambia el correo de la última línea por el tuyo.
--  Se puede ejecutar varias veces sin problema.
-- =====================================================================

-- Lista de correos con permiso de administrador.
create table if not exists public.admins (
  email  text primary key,
  creado timestamptz not null default now()
);

-- Seguridad: nadie puede leer ni cambiar esta lista desde la web.
-- Solo se edita aquí, en el panel de Supabase.
alter table public.admins enable row level security;

-- Pregunta "¿la persona conectada es administrador?". La usa la web al entrar
-- y la usarán las reglas de las próximas fases.
create or replace function public.es_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.admins
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

revoke all on function public.es_admin() from public;
grant execute on function public.es_admin() to anon, authenticated;

-- 👇 Cambia este correo por el tuyo (el mismo con el que crearás tu usuario).
insert into public.admins (email) values ('tu-correo@ejemplo.com')
on conflict (email) do nothing;
