# Prode Liga

MVP privado de Proyecto Bochini para el Torneo Clausura 2026.

## Estado

El Bloque 1 incluye:

- proyecto Next.js con TypeScript estricto;
- autenticación por email y contraseña con Supabase;
- ruta privada protegida en el servidor;
- cierre de sesión;
- distinción inicial entre roles `ADMIN` y `USER`.

Todavía no incluye partidos, pronósticos, resultados ni ranking.

## Versiones instaladas

- Next.js: 16.2.10
- React y React DOM: 19.2.7
- TypeScript: 5.9.3 (última versión estable compatible con el ESLint incluido por Next.js 16.2.10)
- Supabase JS: 2.110.7
- Supabase SSR: 0.12.3
- ESLint: 9.39.5 (versión estable compatible con los plugins de Next.js 16.2.10)
- PostCSS: 8.5.10 (fijado mediante `overrides` por seguridad)

## Requisitos

- Node.js 20.9 o superior.
- npm.
- Un proyecto de Supabase.

## Configuración de Supabase

1. Crear un proyecto en Supabase.
2. En Authentication, mantener habilitado el acceso por email y contraseña.
3. Deshabilitar el registro público para conservar el acceso privado.
4. Crear manualmente en Authentication los tres usuarios del MVP: Ari, Usuario 1 y Usuario 4. No se incluyen usuarios ni contraseñas en este repositorio.
5. Copiar la URL del proyecto y la clave pública o publishable key desde la configuración de API de Supabase.

La aplicación reconoce el rol seguro almacenado en `app_metadata.role`:

- `ADMIN` para Ari;
- `USER` para los demás usuarios o cuando el metadato no exista.

El rol debe asignarse mediante una operación administrativa de Supabase. La
aplicación cliente no permite modificar `app_metadata`. En el Bloque 1 el rol
solo se muestra. Los scripts del Bloque 2 definen las políticas RLS iniciales
junto con las tablas; su ejecución requiere aprobación.

## Variables de entorno

Crear `.env.local` a partir de `.env.example`:

```bash
cp .env.example .env.local
```

Completar:

```dotenv
NEXT_PUBLIC_SUPABASE_URL=https://tu-proyecto.supabase.co
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=tu-clave-publica
```

La publishable key es pública y está diseñada para el cliente. No agregar `service_role` ni otros secretos a variables que comiencen con `NEXT_PUBLIC_`.

## Ejecución local

```bash
npm install
npm run dev
```

Abrir `http://localhost:3000`. Sin sesión, `/` y `/privado` redirigen a `/login`.

## Comprobaciones

```bash
npm run typecheck
npm run lint
npm run build
```

## Prueba manual del Bloque 1

1. Abrir `/privado` sin sesión y comprobar la redirección a `/login`.
2. Intentar ingresar con credenciales inválidas y comprobar el mensaje de error.
3. Ingresar con un usuario existente de Supabase.
4. Comprobar que se ve el email y el rol en `/privado`.
5. Cerrar sesión.
6. Intentar volver a `/privado` y comprobar que el acceso vuelve a quedar bloqueado.
