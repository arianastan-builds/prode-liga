# Base de datos

Esquema inicial de Supabase para el MVP de Prode Liga.

## Modelo

```mermaid
erDiagram
    AUTH_USERS ||--o| PROFILES : "tiene"
    PROFILES ||--o{ PARTICIPATIONS : "integra"
    COMPETITIONS ||--o{ PARTICIPATIONS : "incluye"
    COMPETITIONS ||--o{ MATCHDAYS : "organiza"
    MATCHDAYS ||--o{ MATCHES : "contiene"
    PARTICIPATIONS ||--o{ PREDICTIONS : "realiza"
    MATCHES ||--o{ PREDICTIONS : "recibe"
```

### `profiles`

Guarda los datos públicos mínimos de cada usuario de la aplicación. Su clave
primaria es el mismo UUID de `auth.users`, por lo que existe una relación uno a
uno con Supabase Auth: cada perfil corresponde a un usuario y un usuario no
puede tener dos perfiles. Como este bloque no incorpora triggers ni datos, un
usuario de Auth puede permanecer temporalmente sin perfil hasta que sea
provisionado. El email y las credenciales no se duplican.

### `competitions`

Representa cada torneo de prode. En este bloque solo necesita un nombre; las
reglas y otros ajustes se incorporarán cuando hayan sido definidos.

### `participations`

Relaciona usuarios y torneos. La restricción única sobre
`(competition_id, profile_id)` evita que un usuario participe dos veces en el
mismo torneo.

### `matchdays`

Representa las fechas de una competencia. El número de fecha es positivo y no
puede repetirse dentro del mismo torneo. `name` es opcional para admitir nombres
como "Semifinal" sin obligar a usarlos en el MVP.

### `matches`

Guarda los partidos, su horario oficial, estado y resultado oficial. El horario
usa `timestamptz`; Supabase lo conserva en UTC y la interfaz podrá mostrarlo en
la zona horaria correspondiente. El resultado solo puede existir cuando el
partido está `finished` y ambos marcadores deben informarse juntos.

`competition_id` se conserva junto con `matchday_id` para que una clave foránea
compuesta impida asignar un partido a una fecha de otro torneo.

### `predictions`

Guarda un marcador pronosticado por participante y partido. La combinación
`(participation_id, match_id)` es única. Las dos claves foráneas compuestas
garantizan que la participación y el partido pertenezcan al mismo torneo.

`points_awarded` admite `null` mientras el partido no haya sido puntuado. Cuando
tiene un valor, solo puede ser `0`, `3` o `6`, de acuerdo con las reglas
aprobadas: resultado incorrecto, resultado correcto o marcador exacto. Este
bloque no implementa el cálculo automático.

## Restricciones principales

- Los nombres obligatorios no pueden estar vacíos.
- Los números de fecha y los marcadores no pueden ser negativos.
- Los puntos solo pueden ser `null`, `0`, `3` o `6`.
- Un equipo no puede jugar contra sí mismo en un mismo partido.
- Cada usuario puede tener una sola participación por competencia.
- Cada participante puede tener un solo pronóstico por partido.
- No se permiten relaciones cruzadas entre competencias.
- Al borrar un usuario de Auth o una competencia, sus registros dependientes se
  eliminan mediante `on delete cascade`.

## Índices

Las claves primarias y las restricciones `unique` ya crean sus propios índices.
El modelo cubre solamente las consultas previstas del MVP:

- torneos de un usuario: `participations(profile_id)`;
- fechas de un torneo: el índice único de
  `matchdays(competition_id, number)`;
- partidos de un torneo por horario: `matches(competition_id, starts_at)`;
- partidos de una fecha por horario: `matches(matchday_id, starts_at)`;
- pronósticos de un partido: `predictions(match_id)`.

## Seguridad inicial

RLS queda habilitado en todas las tablas públicas:

- `anon` no tiene acceso;
- un usuario autenticado solo lee su perfil, sus participaciones, los torneos
  que integra y sus partidos asociados;
- solo puede leer sus propios pronósticos;
- no existen políticas directas de `insert`, `update` o `delete` sobre
  `predictions` para jugadores;
- un usuario con `app_metadata.role = "ADMIN"` puede administrar todas las
  tablas.

Aunque el rol PostgreSQL `authenticated` recibe permisos de tabla para que la
política administrativa pueda operar, RLS rechaza la escritura de pronósticos
de cualquier sesión que no tenga `app_metadata.role = "ADMIN"`.

### Escritura server-side pendiente

La escritura de pronósticos de jugadores se implementará posteriormente con una
**Server Action de Next.js**. Es la alternativa prevista porque la mutación se
originará en formularios de la misma aplicación y no se necesita una API pública.
Un Route Handler solo sería necesario si más adelante aparece otro consumidor
HTTP.

La Server Action deberá:

1. obtener y validar la sesión del usuario en el servidor, tomando el UUID
   verificado por Supabase Auth —la misma identidad que representa `auth.uid()`—
   y nunca un identificador de usuario enviado por el cliente;
2. utilizar una credencial de Supabase exclusivamente server-side, sin prefijo
   `NEXT_PUBLIC_`, para efectuar la escritura que el cliente no puede realizar;
3. verificar que la participación pertenece al usuario autenticado y a la misma
   competencia que el partido;
4. consultar `matches.starts_at` y compararlo con la hora del servidor;
5. insertar o actualizar el pronóstico solo si todas las validaciones anteriores
   se cumplen.

Este flujo es únicamente una decisión arquitectónica. Este bloque no agrega la
Server Action, credenciales nuevas, funciones RPC, endpoints, triggers ni lógica
temporal.

## Scripts y orden de ejecución

Los archivos están en `supabase/migrations/` y deben ejecutarse una sola vez, en
este orden:

1. `202607190001_initial_schema.sql`: tablas, relaciones, restricciones e
   índices.
2. `202607190002_initial_rls.sql`: permisos y políticas RLS iniciales.

### Dónde ejecutarlos en Supabase

Para cada archivo:

1. Abrir el proyecto correcto en el dashboard de Supabase.
2. Ir a **SQL Editor**.
3. Seleccionar **New query**.
4. Copiar el contenido completo del archivo correspondiente.
5. Pulsar **Run** y verificar que finalice sin errores antes de continuar con el
   siguiente archivo.

Ambos scripts usan una transacción. Si una sentencia falla, no queda aplicado un
esquema parcial. No contienen usuarios, competencias, partidos ni otros datos de
prueba.

## Decisiones deliberadamente postergadas

- creación automática de perfiles;
- cálculo automático de puntos;
- escritura server-side de pronósticos;
- cierre temporal de pronósticos;
- acceso de jugadores al ranking y a perfiles ajenos;
- visibilidad de pronósticos ajenos;
- partidos suspendidos, cancelados o reprogramados;
- carga desde una API deportiva.

## Estado

Propuesto para aprobación del Bloque 2.
