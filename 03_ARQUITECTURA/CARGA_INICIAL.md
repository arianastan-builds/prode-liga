# Carga inicial del MVP

## Objetivo

Cargar de forma controlada una competencia, sus fechas, sus partidos y la
participación inicial de Ari. Esta carga no incluye pronósticos, ranking,
puntuación ni datos obtenidos de APIs deportivas.

## Alternativas evaluadas

| Opción | Ventajas | Riesgos para este MVP |
|---|---|---|
| Migración SQL | Queda versionada y se aplica junto con el esquema. | Mezcla esquema con datos dependientes del entorno. El UUID de Auth puede cambiar entre proyectos y una migración desplegada no debería editarse. |
| Seed SQL manual | Es simple, transaccional, revisable y mantiene los datos separados del esquema. | Una ejecución repetida podría duplicar datos si no se valida previamente. Requiere completar y revisar cuidadosamente los valores reales. |
| Script administrativo | Puede validar archivos, reutilizarse y ofrecer mejores mensajes. | Requiere código, dependencias y una credencial privilegiada; agrega una superficie de seguridad innecesaria para una carga inicial pequeña. |

## Opción recomendada

Usar un **seed SQL manual y transaccional**, ejecutado una sola vez desde el SQL
Editor de Supabase después de revisar los datos definitivos.

No se utilizará una nueva migración porque las dos migraciones del Bloque 2 ya
representan el esquema aprobado. Tampoco se incorporará un script administrativo
para esta carga puntual.

La plantilla está en:

`supabase/seeds/initial_mvp_data.template.sql`

No se llama `supabase/seed.sql` deliberadamente: así no entra en el flujo de seed
automático de Supabase CLI. Además, sus secciones de datos están vacías y una
validación aborta la transacción si alguien intenta ejecutarla sin completarlas.

## Orden de carga resuelto por la plantilla

1. Verificar que el UUID de Ari exista en `auth.users`.
2. Crear `profiles`, o conservar el existente si coincide exactamente.
3. Crear la competencia.
4. Crear la participación de Ari en esa competencia.
5. Crear las fechas.
6. Crear los partidos vinculados a sus fechas.

El rol ADMIN no se guarda en `profiles` ni en `participations`. Debe continuar en
`app_metadata.role` de Supabase Auth y las políticas lo leen desde `auth.jwt()`.
La carga inicial no asigna ni modifica ese metadato.

## Información real necesaria

Antes de generar el seed definitivo se debe proporcionar:

### Ari

- UUID exacto de Ari en **Supabase Dashboard → Authentication → Users**;
- nombre visible exacto para `profiles.display_name`;
- confirmación de que su `app_metadata.role` ya es `ADMIN`.

No se necesita su email, contraseña, token ni ninguna clave de Supabase.

### Competencia

- nombre oficial y exacto de la competencia.

### Fechas

Por cada fecha:

- número entero positivo, único dentro de la competencia;
- nombre opcional, o confirmación de que debe quedar `NULL`.

### Partidos

Por cada partido:

- número de la fecha a la que pertenece;
- nombre exacto del equipo local;
- nombre exacto del equipo visitante;
- fecha y hora oficial de inicio con zona horaria u offset UTC explícito;
- estado: `scheduled`, `in_progress` o `finished`;
- si está `finished`, ambos marcadores oficiales;
- si no está `finished`, ambos marcadores deben ser `NULL`.

No se deben proporcionar IDs internos para competencia, fechas o partidos: la
base los genera y la plantilla conserva las relaciones.

## Procedimiento futuro de ejecución

Este procedimiento queda pendiente de aprobación y de recibir los datos reales:

1. Copiar la plantilla a un archivo de seed definitivo con nombre fechado.
2. Completar únicamente las tres secciones de entrada.
3. Revisar el diff y validar horarios, equipos, fechas y UUID.
4. Abrir el proyecto correcto en **Supabase Dashboard → SQL Editor → New query**.
5. Copiar el seed definitivo completo y ejecutarlo una sola vez.
6. Verificar los registros creados antes de conservar el seed como historial.

La transacción garantiza que un error revierte toda la carga. La validación del
nombre de competencia evita una repetición accidental simple, pero el archivo
definitivo debe tratarse como una operación de una sola ejecución.

## Estado

Estructura preparada. Sin datos reales y sin ejecución pendiente de aprobación.
