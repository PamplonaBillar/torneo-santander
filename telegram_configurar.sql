-- =====================================================================
-- AVISOS POR TELEGRAM (paso 2 de 2): conectar tu bot
-- 1) Reemplaza PEGA_AQUI_EL_TOKEN y PEGA_AQUI_EL_CHAT_ID (deja las comillas).
-- 2) Ejecuta en Supabase → SQL Editor. Debe llegarte un mensaje de prueba.
-- No compartas el token con nadie: quien lo tenga puede escribir como tu bot.
-- =====================================================================
insert into public.relampago_telegram (id, token, chat_id)
values (1, 'PEGA_AQUI_EL_TOKEN', 'PEGA_AQUI_EL_CHAT_ID')
on conflict (id) do update set token = excluded.token, chat_id = excluded.chat_id, activo = true;

select public.relampago_tg_enviar('✅ Prueba: las inscripciones del Torneo Relámpago Navideño llegarán a este chat.');

-- Para pausar los avisos:   update public.relampago_telegram set activo = false;
-- Para reactivarlos:        update public.relampago_telegram set activo = true;
