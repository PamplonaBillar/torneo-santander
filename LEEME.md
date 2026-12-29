# Torneo Relámpago · Club Deportivo Santander

Misma aplicación del torneo de Massé, con la marca del Club Deportivo Santander.

## Archivos
- index.html ............ la aplicación (igual para todos los clubes)
- marca.js .............. nombre, textos, logo y colores del Club Santander
- config.js ............. llaves del Supabase NUEVO del club (completar)
- logo-santander.png .... logo cuadrado
- santander-grande.png .. logo grande
- portada.jpg ........... foto de portada (se cambia por la del establecimiento)
- supabase.sql .......... crea las tablas en Supabase
- supabase_telegram.sql / telegram_configurar.sql .. avisos por Telegram (opcional)

## Pasos
1. Supabase: crear proyecto nuevo → SQL Editor → pegar y ejecutar supabase.sql.
2. Supabase → Project Settings → API Keys: copiar Project URL y Publishable key en config.js.
3. GitHub: crear repositorio nuevo (ej. torneo-santander) y subir TODOS estos archivos.
4. Vercel: Add New → Project → escoger el repositorio → Deploy.
5. Abrir la dirección que da Vercel, entrar como Administrador y crear el primer torneo.

## Cambiar la foto de portada
Reemplaza portada.jpg por la foto del establecimiento (mismo nombre).
Si la foto se ve cortada, ajusta portadaPos en marca.js (0% = arriba, 100% = abajo).
