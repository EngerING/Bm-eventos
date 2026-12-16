# Guía: conectar la web con Supabase

Supabase es el servicio en la nube que guarda los datos de la web y maneja el login del administrador. El plan gratuito es suficiente.

> Los nombres de los botones pueden cambiar un poco con el tiempo. Si algo no aparece igual, busca la palabra más parecida.

## Primera vez (login, contenido en la nube y carnets)

### 1. Crear la cuenta y el proyecto
1. Entra a **supabase.com** y pulsa **Start your project**. Puedes entrar con tu cuenta de GitHub.
2. Pulsa **New project**.
   - **Name:** `bm-eventos`
   - **Database Password:** pulsa *Generate a password* y guárdala en un lugar seguro (no la necesitas para la web, pero no la pierdas).
   - **Region:** *East US* (la más cercana a República Dominicana).
3. Pulsa **Create new project** y espera uno o dos minutos.

### 2. Preparar la base de datos
1. En el menú de la izquierda abre **SQL Editor** y pulsa **New query**.
2. Copia todo el archivo [`instalar.sql`](instalar.sql), pégalo y pulsa **Run**. Debe decir *Success*.
3. Pulsa **New query** otra vez, pega esta línea con **tu correo** y pulsa **Run**:
   ```sql
   insert into public.admins (email) values ('tu-correo@ejemplo.com');
   ```

### 3. Crear tu usuario
1. Menú izquierdo: **Authentication → Users**.
2. **Add user → Create new user**.
3. Escribe el mismo correo que pusiste en el paso 2 y una contraseña nueva (esta es la que usarás en el botón Admin de la web).
4. Marca **Auto Confirm User** y pulsa **Create user**.

### 4. Registro solo para invitados
La base de datos ya bloquea a cualquier correo que no haya sido invitado desde el panel, así que el registro puede quedar abierto.
1. **Authentication → Sign In / Providers**: deja **Allow new users to sign up** encendido y guarda.
2. **Authentication → URL Configuration**:
   - **Site URL:** `https://engering.github.io/Bm-eventos/carnet/`
   - **Redirect URLs → Add URL:** `https://engering.github.io/Bm-eventos/**`
   Así, los enlaces de los correos (confirmar cuenta, olvidé mi contraseña) llevan al panel.

### 5. Pasar los datos de conexión
1. **Project Settings** (engranaje) **→ API Keys** (o *Data API*).
2. Copia:
   - **Project URL** (algo como `https://abcdxyz.supabase.co`)
   - **Publishable key** (empieza por `sb_publishable_…`). Si solo ves *anon public*, copia esa.
3. Envíalas a Claude en el chat. Estas dos son públicas por diseño: no pasa nada si se ven.

⚠️ **Nunca compartas** la clave llamada **secret** o **service_role**, ni la contraseña de la base de datos.

### Dar acceso a otra persona
Ya no hace falta entrar a Supabase: en el panel (`/carnet/`) ve a **Usuarios → Invitar**, elige el rol (**Administrador** o **Recursos Humanos**) y envíale el mensaje que aparece. La persona entra al panel, pulsa **«Me invitaron: crear mi cuenta»** y confirma desde su correo. Para quitar el acceso, pulsa **Quitar** en la misma lista.

## Cuando haya una fase nueva
Claude te avisará. Solo hay que volver a pegar el archivo `instalar.sql` actualizado en **SQL Editor** y pulsar **Run**. No borra nada.

## Pasar a la nube lo que ya editaste en modo demo
Si hiciste cambios en el admin de demostración (se guardaban solo en tu navegador):
1. Antes de conectar Supabase, entra al admin demo → **Ajustes → Exportar respaldo**. Se descarga un archivo `.json`.
2. Ya con Supabase conectado, entra al admin con tu correo → **Ajustes → Importar respaldo** y elige ese archivo. Se publica para todos.
