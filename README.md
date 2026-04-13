# CRM Productora de Eventos

## Archivos incluidos
- `index.html` — La aplicación completa (un solo archivo)
- `schema.sql` — La base de datos para ejecutar en Supabase
- `README.md` — Esta guía

---

## PASO 1 — Configurar la base de datos en Supabase

1. Entrá a https://supabase.com y abrí tu proyecto
2. En el menú izquierdo, hacé clic en **"SQL Editor"**
3. Hacé clic en **"New query"**
4. Abrí el archivo `schema.sql` de este repositorio
5. Copiá TODO el contenido y pegalo en el editor
6. Hacé clic en el botón **"Run"** (ícono de play ▶)
7. Deberías ver "Success" — eso significa que la base de datos y los 106 leads ya están cargados

---

## PASO 2 — Configurar autenticación en Supabase

1. En Supabase, andá a **Authentication → Providers**
2. Asegurate de que **Email** esté habilitado (toggle ON)
3. Andá a **Authentication → URL Configuration**
4. En "Site URL", ponés la URL de Vercel una vez que la tengas (ej: https://crm-productora.vercel.app)

---

## PASO 3 — Subir a GitHub

1. Entrá a https://github.com y abrí tu repositorio `crm-productora`
2. Hacé clic en **"uploading an existing file"** o **"Add file → Upload files"**
3. Arrastrá los archivos: `index.html`, `schema.sql`, `README.md`
4. Hacé clic en **"Commit changes"**

---

## PASO 4 — Publicar en Vercel

1. Entrá a https://vercel.com
2. Hacé clic en **"Add New Project"**
3. Seleccioná el repositorio **crm-productora** de GitHub
4. Hacé clic directo en **"Deploy"** (sin configurar nada más)
5. En ~2 minutos tenés tu URL: algo como `crm-productora-xxx.vercel.app`

---

## PASO 5 — Crear tu usuario administrador

1. En Supabase, andá a **Authentication → Users**
2. Hacé clic en **"Add user → Create new user"**
3. Ingresá tu correo y una contraseña
4. Hacé clic en **"Create user"**
5. Luego andá a **Table Editor → profiles**
6. Buscá tu usuario y cambiá el campo `rol` a `admin`

---

## PASO 6 — Invitar al equipo

Una vez que entrés como admin en el CRM:
1. Andá a la sección **Admin** (ícono de engranaje en el menú)
2. Hacé clic en **"+ Invitar usuario"**
3. Ingresá el correo de cada persona, su nombre, rol y encargado
4. Ellas recibirán un correo con link para crear su contraseña
5. Al entrar, el sistema filtra automáticamente según su rol

---

## Roles disponibles

| Rol | Qué puede hacer |
|-----|----------------|
| **Admin** | Todo: ver todos los leads, editar metas, gestionar usuarios |
| **Ejecutiva** | Ver y editar solo sus leads (los que tienen su nombre en "Encargado") |
| **Asistente** | Crear y editar todos los leads, ver pipeline completo |

---

## Soporte
Si algo no funciona, describí el error exacto en el chat de Claude y se resuelve de inmediato.
