-- =====================================================================
--  BM Eventos · Instalación de la base de datos en Supabase
--  Pega TODO este archivo en Supabase → SQL Editor → New query → Run.
--  Se puede volver a ejecutar sin problema cada vez que se actualice
--  (no borra datos).
-- =====================================================================


-- ---------------------------------------------------------------------
--  FASE 1 · Quién es administrador
-- ---------------------------------------------------------------------

-- Lista de correos con permiso de administrador.
create table if not exists public.admins (
  email  text primary key,
  creado timestamptz not null default now()
);

-- Nadie puede leer ni cambiar esta lista desde la web. Solo aquí, en Supabase.
alter table public.admins enable row level security;

-- "¿La persona conectada es administrador?"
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


-- ---------------------------------------------------------------------
--  FASE 2 · Contenido de la web (textos, trabajos, ajustes) y fotos
-- ---------------------------------------------------------------------

-- Una fila por tipo de contenido: 'textos', 'textos_en', 'ajustes', 'trabajos'.
create table if not exists public.sitio (
  clave       text primary key check (clave in ('textos','textos_en','ajustes','trabajos')),
  valor       jsonb not null,
  actualizado timestamptz not null default now()
);

alter table public.sitio enable row level security;

-- Todos los visitantes pueden LEER el contenido.
drop policy if exists "sitio: lectura publica" on public.sitio;
create policy "sitio: lectura publica" on public.sitio
  for select to anon, authenticated using (true);

-- Solo un administrador puede CREAR, CAMBIAR o BORRAR.
drop policy if exists "sitio: admin agrega" on public.sitio;
create policy "sitio: admin agrega" on public.sitio
  for insert to authenticated with check (public.es_admin());
drop policy if exists "sitio: admin cambia" on public.sitio;
create policy "sitio: admin cambia" on public.sitio
  for update to authenticated using (public.es_admin()) with check (public.es_admin());
drop policy if exists "sitio: admin borra" on public.sitio;
create policy "sitio: admin borra" on public.sitio
  for delete to authenticated using (public.es_admin());

grant select on public.sitio to anon, authenticated;
grant insert, update, delete on public.sitio to authenticated;

-- Carpeta pública "fotos" para las fotos de los trabajos (máx. 5 MB por foto).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos', 'fotos', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
  set public = true,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Cualquiera puede VER las fotos; solo un administrador puede subirlas o borrarlas.
drop policy if exists "fotos: admin sube" on storage.objects;
create policy "fotos: admin sube" on storage.objects
  for insert to authenticated with check (bucket_id = 'fotos' and public.es_admin());
drop policy if exists "fotos: admin cambia" on storage.objects;
create policy "fotos: admin cambia" on storage.objects
  for update to authenticated using (bucket_id = 'fotos' and public.es_admin());
drop policy if exists "fotos: admin borra" on storage.objects;
create policy "fotos: admin borra" on storage.objects
  for delete to authenticated using (bucket_id = 'fotos' and public.es_admin());


-- ---------------------------------------------------------------------
--  FASE 3 · Empleados y carnets verificables
-- ---------------------------------------------------------------------

-- El "id" es el código secreto que va dentro del QR del carnet.
create table if not exists public.empleados (
  id           uuid primary key default gen_random_uuid(),
  nombre       text not null,
  cargo        text,
  area         text,
  codigo       text,
  cedula       text,          -- privada: nunca se muestra al escanear
  telefono     text,          -- privado: nunca se muestra al escanear
  sangre       text,
  emerg_nombre text,
  emerg_tel    text,
  emision      date,
  vence        date,
  foto         text,
  activo       boolean not null default true,
  creado       timestamptz not null default now(),
  actualizado  timestamptz not null default now()
);

-- Solo los administradores pueden ver la lista completa y cambiarla.
alter table public.empleados enable row level security;
drop policy if exists "empleados: solo admin" on public.empleados;
create policy "empleados: solo admin" on public.empleados
  for all to authenticated using (public.es_admin()) with check (public.es_admin());
revoke all on public.empleados from anon;
grant select, insert, update, delete on public.empleados to authenticated;

-- Lo que ve quien escanea un carnet: solo los datos públicos de ESE carnet.
create or replace function public.verificar_carnet(token uuid)
returns table (
  nombre text, cargo text, area text, codigo text, sangre text,
  emerg_nombre text, emerg_tel text, emision date, vence date, foto text, activo boolean
)
language sql
stable
security definer
set search_path = public
as $$
  select nombre, cargo, area, codigo, sangre, emerg_nombre, emerg_tel, emision, vence, foto, activo
  from public.empleados
  where id = token;
$$;

revoke all on function public.verificar_carnet(uuid) from public;
grant execute on function public.verificar_carnet(uuid) to anon, authenticated;
