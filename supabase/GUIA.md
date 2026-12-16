# Guía: conectar la web con Supabase

Supabase es el servicio en la nube que guarda los datos de la web y maneja el login del administrador. El plan gratuito es suficiente.

> Los nombres de los botones pueden cambiar un poco con el tiempo. Si algo no aparece igual, busca la palabra más parecida.

## Fase 1 · Login real del administrador

### 1. Crear la cuenta y el proyecto
1. Entra a **supabase.com** y pulsa **Start your project**. Puedes entrar con tu cuenta de GitHub.
2. Pulsa **New project**.
   - **Name:** `bm-eventos`
   - **Database Password:** pulsa *Generate a password* y guárdala en un lugar seguro (no la necesitas para la web, pero no la pierdas).
   - **Region:** *East US* (la más cercana a República Dominicana).
3. Pulsa **Create new project** y espera uno o dos minutos.

### 2. Preparar la base de datos
1. En el menú de la izquierda abre **SQL Editor** y pulsa **New query**.
2. Copia todo el archivo [`fase1_admin.sql`](fase1_admin.sql) y pégalo.
3. En la última línea, cambia `tu-correo@ejemplo.com` por tu correo.
4. Pulsa **Run**. Debe decir *Success*.

### 3. Crear tu usuario
1. Menú izquierdo: **Authentication → Users**.
2. **Add user → Create new user**.
3. Escribe el mismo correo del paso anterior y una contraseña nueva (esta es la que usarás en el botón Admin de la web).
4. Marca **Auto Confirm User** y pulsa **Create user**.

### 4. Cerrar el registro público
Así nadie más puede crearse una cuenta.
1. **Authentication → Sign In / Providers** (o *Providers → Email*).
2. Desactiva **Allow new users to sign up** y guarda.

### 5. Pasar los datos de conexión
1. **Project Settings** (engranaje) **→ API Keys** (o *Data API*).
2. Copia:
   - **Project URL** (algo como `https://abcdxyz.supabase.co`)
   - **Publishable key** (empieza por `sb_publishable_…`). Si solo ves *anon public*, copia esa.
3. Envíalas a Claude en el chat. Estas dos son públicas por diseño: no pasa nada si se ven.

⚠️ **Nunca compartas** la clave llamada **secret** o **service_role**, ni la contraseña de la base de datos.

### Agregar otro administrador más adelante
1. Créale un usuario en **Authentication → Users** (paso 3).
2. En **SQL Editor** ejecuta: `insert into public.admins (email) values ('correo@nuevo.com');`

### Quitar un administrador
En **SQL Editor**: `delete from public.admins where email = 'correo@viejo.com';`
