-- Torneo Relámpago Navideño · Massé Club de Billar
-- Se puede ejecutar varias veces sin error (Supabase → SQL Editor → New query → Run)

create table if not exists public.relampago_docs (
  path        text primary key,          -- 'meta/indice' o 'torneos/<id>'
  data        jsonb not null,
  updated_at  timestamptz not null default now()
);
alter table public.relampago_docs enable row level security;

-- Administradores: solo estos correos pueden modificar datos.
-- Las demás cuentas creadas en Authentication son de CONSULTA (para cuando la consulta pública está desactivada).
create table if not exists public.relampago_admins (email text primary key);
alter table public.relampago_admins enable row level security;
insert into public.relampago_admins(email) values ('pamplonabillar@gmail.com') on conflict do nothing;
-- Para agregar otro administrador:  insert into public.relampago_admins(email) values ('otro@correo.com');

create or replace function public.relampago_es_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.relampago_admins
                where lower(email) = lower(coalesce(auth.jwt()->>'email','')));
$$;

create or replace function public.relampago_publico() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select (data->>'publico')::boolean from public.relampago_docs where path = 'meta/indice'), true);
$$;

grant execute on function public.relampago_es_admin() to anon, authenticated;
grant execute on function public.relampago_publico() to anon, authenticated;

-- LEER: el índice siempre; el resto si la consulta es pública o si la persona inició sesión
drop policy if exists "leer_todos" on public.relampago_docs;
create policy "leer_todos" on public.relampago_docs
  for select using (path = 'meta/indice' or public.relampago_publico() or auth.role() = 'authenticated');

-- ESCRIBIR: solo administradores
drop policy if exists "admin_inserta" on public.relampago_docs;
create policy "admin_inserta" on public.relampago_docs
  for insert to authenticated with check (public.relampago_es_admin());

drop policy if exists "admin_actualiza" on public.relampago_docs;
create policy "admin_actualiza" on public.relampago_docs
  for update to authenticated using (public.relampago_es_admin()) with check (public.relampago_es_admin());

drop policy if exists "admin_borra" on public.relampago_docs;
create policy "admin_borra" on public.relampago_docs
  for delete to authenticated using (public.relampago_es_admin());

-- Resultados en vivo (Realtime)
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'relampago_docs'
  ) then
    alter publication supabase_realtime add table public.relampago_docs;
  end if;
end $$;

-- =====================================================================
-- INSCRIPCIÓN POR ENLACE (agregado el 3 de diciembre)
-- Los jugadores envían su inscripción sin cuenta; solo el administrador la ve.
-- =====================================================================
create table if not exists public.relampago_inscripciones (
  id          uuid primary key default gen_random_uuid(),
  torneo      text not null,
  data        jsonb not null,
  created_at  timestamptz not null default now()
);
alter table public.relampago_inscripciones enable row level security;

-- ¿Están abiertas las inscripciones de esa jornada? (lo decide el administrador en la app)
create or replace function public.relampago_insc_abierta(t text) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select (data->'insc'->>'on')::boolean and data->'insc'->>'id' = t
                   from public.relampago_docs where path = 'meta/indice'), false);
$$;
grant execute on function public.relampago_insc_abierta(text) to anon, authenticated;

-- Cualquiera puede ENVIAR una inscripción mientras estén abiertas (sin poder leer las de otros)
drop policy if exists "insc_enviar" on public.relampago_inscripciones;
create policy "insc_enviar" on public.relampago_inscripciones
  for insert to anon, authenticated
  with check (public.relampago_insc_abierta(torneo) and length(data::text) < 2000);

-- Solo el administrador las ve y las borra (al aceptarlas o rechazarlas)
drop policy if exists "insc_admin_lee" on public.relampago_inscripciones;
create policy "insc_admin_lee" on public.relampago_inscripciones
  for select to authenticated using (public.relampago_es_admin());

drop policy if exists "insc_admin_borra" on public.relampago_inscripciones;
create policy "insc_admin_borra" on public.relampago_inscripciones
  for delete to authenticated using (public.relampago_es_admin());

-- Avisos en vivo de nuevas inscripciones
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'relampago_inscripciones'
  ) then
    alter publication supabase_realtime add table public.relampago_inscripciones;
  end if;
end $$;
-- =====================================================================
-- FOTO Y PAGO EN LA INSCRIPCIÓN (agregado el 4 de diciembre)
-- Ejecutar DESPUÉS de supabase_inscripciones.sql. Se puede correr varias veces.
-- =====================================================================

-- 1) Los comprobantes de pago se guardan en rutas 'privado/...':
--    solo el administrador puede leerlos (aunque la consulta sea pública).
drop policy if exists "leer_todos" on public.relampago_docs;
create policy "leer_todos" on public.relampago_docs
  for select using (
    (path = 'meta/indice' or public.relampago_publico() or auth.role() = 'authenticated')
    and (path not like 'privado/%' or public.relampago_es_admin())
  );

-- 2) La inscripción ahora puede traer foto (pequeña) y captura del comprobante:
--    se amplía el tamaño máximo permitido por solicitud (~400 KB).
drop policy if exists "insc_enviar" on public.relampago_inscripciones;
create policy "insc_enviar" on public.relampago_inscripciones
  for insert to anon, authenticated
  with check (public.relampago_insc_abierta(torneo) and length(data::text) < 400000);
