-- =====================================================================
-- AVISOS POR TELEGRAM DE CADA NUEVA INSCRIPCIÓN (paso 1 de 2)
-- Ejecutar UNA vez en Supabase → SQL Editor. Se puede volver a correr sin problema.
-- =====================================================================

-- Extensión para que la base de datos pueda llamar a Telegram
create extension if not exists pg_net with schema extensions;

-- Aquí se guardan el token del bot y el chat (nadie puede leerlos desde la app)
create table if not exists public.relampago_telegram (
  id       int primary key default 1 check (id = 1),
  token    text not null,
  chat_id  text not null,
  app_url  text not null default 'https://torneo-relampago-pamplona.vercel.app',
  activo   boolean not null default true
);
alter table public.relampago_telegram enable row level security;
revoke all on public.relampago_telegram from anon, authenticated;

-- Envía un mensaje al chat configurado
create or replace function public.relampago_tg_enviar(msg text) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare cfg record;
begin
  select * into cfg from public.relampago_telegram where id = 1 and activo;
  if not found then return; end if;
  perform net.http_post(
    url  := 'https://api.telegram.org/bot' || cfg.token || '/sendMessage',
    body := jsonb_build_object('chat_id', cfg.chat_id, 'text', msg, 'disable_web_page_preview', true)
  );
exception when others then
  null;  -- si Telegram falla, la inscripción se guarda igual
end $$;
revoke execute on function public.relampago_tg_enviar(text) from public, anon, authenticated;

-- Arma el mensaje con los datos de la inscripción
create or replace function public.relampago_tg_insc() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  d   jsonb := new.data;
  nom text;
  url text;
begin
  select data->'insc'->>'nombre' into nom from public.relampago_docs where path = 'meta/indice';
  select app_url into url from public.relampago_telegram where id = 1;
  perform public.relampago_tg_enviar(
    '🎱 Nueva inscripción' || coalesce(' · ' || nom, '') || E'\n\n' ||
    '👤 ' || coalesce(d->>'nombre', '(sin nombre)') || E'\n' ||
    '📱 ' || coalesce(nullif(d->>'tel', ''), '—') || E'\n' ||
    '📍 ' || coalesce(nullif(d->>'ciudad', ''), '—') || coalesce(' · ' || nullif(d->>'club', ''), '') || E'\n' ||
    case when d ? 'foto' then '📷 Con foto' || E'\n' else '' end ||
    case when (d->'pago'->>'comp') is not null then '🧾 Comprobante de pago adjunto' || E'\n' else '' end ||
    E'\nRevísala en Participantes → Solicitudes pendientes:\n' || coalesce(url, '')
  );
  return new;
exception when others then
  return new;
end $$;

drop trigger if exists relampago_tg_insc on public.relampago_inscripciones;
create trigger relampago_tg_insc
  after insert on public.relampago_inscripciones
  for each row execute function public.relampago_tg_insc();
