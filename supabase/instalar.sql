-- =====================================================================
--  BM Eventos · Instalación de la base de datos en Supabase
--  Pega TODO este archivo en Supabase → SQL Editor → New query → Run.
--  Se puede volver a ejecutar sin problema cada vez que se actualice
--  (no borra datos).
-- =====================================================================


-- ---------------------------------------------------------------------
--  FASE 1 · Usuarios del panel y sus roles
--    admin → controla todo: la web, los carnets y quién entra al panel
--    rrhh  → Recursos Humanos: solo carnets (crear, editar, renovar, desactivar)
-- ---------------------------------------------------------------------

create table if not exists public.admins (
  email  text primary key,
  creado timestamptz not null default now()
);
alter table public.admins add column if not exists rol text not null default 'admin';
alter table public.admins add column if not exists invitado_por text;
alter table public.admins drop constraint if exists admins_rol_check;
alter table public.admins add constraint admins_rol_check check (rol in ('admin', 'rrhh'));

-- los correos siempre en minúsculas
create or replace function public.admins_minusculas()
returns trigger language plpgsql as $$
begin
  new.email := lower(trim(new.email));
  return new;
end $$;
drop trigger if exists admins_minusculas on public.admins;
create trigger admins_minusculas before insert or update on public.admins
  for each row execute function public.admins_minusculas();
update public.admins set email = lower(trim(email)) where email <> lower(trim(email));

alter table public.admins enable row level security;

-- Rol de la persona conectada ('admin', 'rrhh' o vacío si no tiene acceso)
create or replace function public.mi_rol()
returns text
language sql stable security definer set search_path = public
as $$
  select rol from public.admins
  where email = lower(coalesce(auth.jwt() ->> 'email', ''))
  limit 1;
$$;

create or replace function public.es_admin()
returns boolean
language sql stable security definer set search_path = public
as $$ select coalesce(public.mi_rol() = 'admin', false); $$;

create or replace function public.es_rrhh()
returns boolean
language sql stable security definer set search_path = public
as $$ select coalesce(public.mi_rol() in ('admin', 'rrhh'), false); $$;

revoke all on function public.mi_rol()   from public;
revoke all on function public.es_admin() from public;
revoke all on function public.es_rrhh()  from public;
grant execute on function public.mi_rol()   to anon, authenticated;
grant execute on function public.es_admin() to anon, authenticated;
grant execute on function public.es_rrhh()  to anon, authenticated;

-- Solo un admin ve y cambia la lista de usuarios del panel.
-- Nadie puede borrarse a sí mismo (así nunca se queda la empresa sin admin por error).
drop policy if exists "admins: admin lee"   on public.admins;
drop policy if exists "admins: admin agrega" on public.admins;
drop policy if exists "admins: admin cambia" on public.admins;
drop policy if exists "admins: admin borra"  on public.admins;
create policy "admins: admin lee" on public.admins
  for select to authenticated using (public.es_admin());
create policy "admins: admin agrega" on public.admins
  for insert to authenticated with check (public.es_admin());
create policy "admins: admin cambia" on public.admins
  for update to authenticated
  using (public.es_admin() and email <> lower(coalesce(auth.jwt() ->> 'email', '')))
  with check (public.es_admin());
create policy "admins: admin borra" on public.admins
  for delete to authenticated
  using (public.es_admin() and email <> lower(coalesce(auth.jwt() ->> 'email', '')));
revoke all on public.admins from anon;
grant select, insert, update, delete on public.admins to authenticated;

-- Solo pueden crearse una cuenta los correos invitados desde el panel.
create or replace function public.solo_invitados()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  if not exists (select 1 from public.admins where email = lower(new.email)) then
    raise exception 'Este correo no está invitado al panel de BM Eventos';
  end if;
  return new;
end $$;
drop trigger if exists solo_invitados on auth.users;
create trigger solo_invitados before insert on auth.users
  for each row execute function public.solo_invitados();


-- ---------------------------------------------------------------------
--  FASE 2 · Contenido de la web (textos, trabajos, ajustes) y fotos
-- ---------------------------------------------------------------------

create table if not exists public.sitio (
  clave       text primary key check (clave in ('textos','textos_en','ajustes','trabajos')),
  valor       jsonb not null,
  actualizado timestamptz not null default now()
);
alter table public.sitio enable row level security;

drop policy if exists "sitio: lectura publica" on public.sitio;
create policy "sitio: lectura publica" on public.sitio
  for select to anon, authenticated using (true);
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

-- Carpeta pública "fotos" (máx. 5 MB por foto).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos', 'fotos', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
  set public = true,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Cualquiera puede VER las fotos. Subir o borrar: admin en todo;
-- Recursos Humanos solo las fotos de empleados.
drop policy if exists "fotos: admin sube"   on storage.objects;
drop policy if exists "fotos: admin cambia" on storage.objects;
drop policy if exists "fotos: admin borra"  on storage.objects;
create policy "fotos: admin sube" on storage.objects
  for insert to authenticated with check (bucket_id = 'fotos' and
    (public.es_admin() or (public.es_rrhh() and name like 'empleados/%')));
create policy "fotos: admin cambia" on storage.objects
  for update to authenticated using (bucket_id = 'fotos' and
    (public.es_admin() or (public.es_rrhh() and name like 'empleados/%')));
create policy "fotos: admin borra" on storage.objects
  for delete to authenticated using (bucket_id = 'fotos' and
    (public.es_admin() or (public.es_rrhh() and name like 'empleados/%')));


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

-- Admin y Recursos Humanos ven y editan. Borrar: solo admin.
alter table public.empleados enable row level security;
drop policy if exists "empleados: solo admin"  on public.empleados;
drop policy if exists "empleados: rrhh lee"    on public.empleados;
drop policy if exists "empleados: rrhh agrega" on public.empleados;
drop policy if exists "empleados: rrhh cambia" on public.empleados;
drop policy if exists "empleados: admin borra" on public.empleados;
create policy "empleados: rrhh lee" on public.empleados
  for select to authenticated using (public.es_rrhh());
create policy "empleados: rrhh agrega" on public.empleados
  for insert to authenticated with check (public.es_rrhh());
create policy "empleados: rrhh cambia" on public.empleados
  for update to authenticated using (public.es_rrhh()) with check (public.es_rrhh());
create policy "empleados: admin borra" on public.empleados
  for delete to authenticated using (public.es_admin());
revoke all on public.empleados from anon;
grant select, insert, update, delete on public.empleados to authenticated;

-- Lo que ve quien escanea un carnet: solo los datos públicos de ESE carnet.
create or replace function public.verificar_carnet(token uuid)
returns table (
  nombre text, cargo text, area text, codigo text, sangre text,
  emerg_nombre text, emerg_tel text, emision date, vence date, foto text, activo boolean
)
language sql stable security definer set search_path = public
as $$
  select nombre, cargo, area, codigo, sangre, emerg_nombre, emerg_tel, emision, vence, foto, activo
  from public.empleados
  where id = token;
$$;
revoke all on function public.verificar_carnet(uuid) from public;
grant execute on function public.verificar_carnet(uuid) to anon, authenticated;


-- ---------------------------------------------------------------------
--  FASE 3b · Historial de cambios de los carnets (quién y cuándo)
-- ---------------------------------------------------------------------

create table if not exists public.historial (
  id          bigint generated always as identity primary key,
  cuando      timestamptz not null default now(),
  quien       text,
  accion      text not null,
  empleado_id uuid,
  empleado    text,
  detalle     jsonb
);
alter table public.historial enable row level security;
drop policy if exists "historial: rrhh lee" on public.historial;
create policy "historial: rrhh lee" on public.historial
  for select to authenticated using (public.es_rrhh());
revoke all on public.historial from anon;
revoke insert, update, delete on public.historial from authenticated;
grant select on public.historial to authenticated;

-- Se llena solo: cada vez que alguien crea, edita, renueva, activa,
-- desactiva o borra un empleado. Guarda QUÉ campos cambiaron, no los valores.
create or replace function public.registrar_empleado()
returns trigger
language plpgsql security definer set search_path = public
as $$
declare
  quien   text := coalesce(auth.jwt() ->> 'email', 'sistema');
  accion  text;
  campos  jsonb;
begin
  if tg_op = 'INSERT' then
    insert into public.historial (quien, accion, empleado_id, empleado)
    values (quien, 'creó', new.id, new.nombre);
    return new;
  elsif tg_op = 'DELETE' then
    insert into public.historial (quien, accion, empleado_id, empleado)
    values (quien, 'borró', old.id, old.nombre);
    return old;
  end if;

  select coalesce(jsonb_agg(n.key), '[]'::jsonb) into campos
  from jsonb_each(to_jsonb(new)) n
  where n.key not in ('actualizado', 'creado')
    and n.value is distinct from (to_jsonb(old) -> n.key);
  if jsonb_array_length(campos) = 0 then
    return new;
  end if;

  if new.activo is distinct from old.activo then
    accion := case when new.activo then 'activó' else 'desactivó' end;
  elsif new.vence is distinct from old.vence and new.vence > coalesce(old.vence, '1900-01-01'::date) then
    accion := 'renovó';
  else
    accion := 'editó';
  end if;

  insert into public.historial (quien, accion, empleado_id, empleado, detalle)
  values (quien, accion, new.id, new.nombre, campos);
  return new;
end $$;
drop trigger if exists registrar_empleado on public.empleados;
create trigger registrar_empleado after insert or update or delete on public.empleados
  for each row execute function public.registrar_empleado();
