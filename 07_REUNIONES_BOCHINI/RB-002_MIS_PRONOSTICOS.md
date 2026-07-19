# RB-002 — Mis pronósticos

**Proyecto:** Proyecto Bochini  
**Aplicación:** Prode Liga  
**Versión:** 0.1  
**Fecha:** 18/07/2026  
**Estado:** Aprobado  

---

## Tema de la reunión

Definir cómo un jugador consulta, completa, guarda y edita sus pronósticos dentro de un torneo.

## Objetivo de experiencia

La pantalla debe responder rápidamente:

> ¿Qué partidos me faltan pronosticar?

El jugador debe poder:

1. identificar los partidos pendientes;
2. cargar un marcador con pocos pasos;
3. confirmar que el pronóstico quedó guardado;
4. editarlo mientras el partido siga abierto;
5. consultar posteriormente el resultado oficial y los puntos obtenidos.

## Nombre de la sección

La sección se llamará:

# Mis pronósticos

La aplicación distinguirá siempre entre:

- pronóstico: marcador ingresado por el jugador;
- resultado oficial: marcador real del partido.

No se utilizará la expresión “tu resultado” para referirse a un pronóstico.

## Organización principal

La pantalla tendrá dos vistas:

1. Pendientes
2. Historial

### Pendientes

Mostrará:

- partidos que todavía admiten pronósticos;
- partidos con pronósticos ya guardados pero todavía editables;
- primero los partidos sin pronóstico;
- luego los partidos ya completados;
- orden cronológico por fecha y horario.

### Historial

Mostrará:

- partidos iniciados o finalizados;
- pronóstico del jugador;
- resultado oficial, cuando esté disponible;
- puntos obtenidos, cuando hayan sido calculados;
- explicación breve del motivo del puntaje.

Ejemplos futuros:

- Resultado exacto.
- Acertaste el ganador.
- Acertaste el empate.
- Sin puntos.

Los valores concretos se definirán en RB-004.

## Resumen superior

La vista Pendientes mostrará un resumen compacto de la fecha activa.

Ejemplo:

> Fecha 3  
> 5 de 7 pronósticos completados  
> Te faltan 2

Cuando existan partidos sin pronóstico, podrá mostrarse la acción:

> Completar pendientes

Esta acción llevará al primer partido pendiente.

Cuando todos los partidos estén completos, se mostrará:

> Fecha completada

Cuando no existan partidos disponibles:

> No hay pronósticos pendientes

## Agrupación de partidos

Los partidos se agruparán por:

- fecha del torneo;
- día calendario, cuando una fecha se dispute durante varios días.

Ejemplo:

> Fecha 3  
> Viernes 24 de julio

## Tarjeta de partido

Todos los partidos utilizarán una estructura visual común.

La tarjeta mostrará, como mínimo:

- fecha o nombre de la fecha;
- horario de inicio;
- estado del partido;
- escudo y nombre del equipo local;
- escudo y nombre del equipo visitante;
- pronóstico del jugador, si existe;
- acción disponible según el estado.

## Estados de un pronóstico

### 1. Pendiente

El jugador todavía no cargó un pronóstico.

La tarjeta deberá indicar claramente:

> Falta tu pronóstico

Y ofrecer la acción:

> Pronosticar

### 2. Guardado y editable

El jugador ya cargó un pronóstico y el partido todavía no comenzó.

La tarjeta mostrará:

- el marcador pronosticado;
- confirmación de que fue guardado;
- acción Editar;
- horario de cierre.

### 3. Próximo a cerrar

Cuando falten menos de 24 horas, la aplicación podrá mostrar una cuenta regresiva simplificada.

Ejemplos:

- Cierra en 5 h 20 min.
- Cierra en 45 minutos.
- Cierra en 8 minutos.

No se mostrarán segundos ni cuentas regresivas extensas cuando falte más de un día.

### 4. Cerrado

Al comenzar el partido, el pronóstico quedará bloqueado.

La tarjeta mostrará:

> Pronóstico cerrado

El jugador podrá ver lo que pronosticó, pero no editarlo.

### 5. En juego

La tarjeta podrá mostrar:

> Partido en juego

El pronóstico seguirá visible y bloqueado.

### 6. Finalizado

La tarjeta mostrará:

- resultado oficial;
- pronóstico del jugador;
- puntos obtenidos;
- motivo resumido del puntaje.

### 7. Sin pronóstico

Si el partido comenzó y el jugador no ingresó un pronóstico, se mostrará explícitamente:

> No cargaste pronóstico

No se utilizará un espacio vacío ni un marcador implícito.

## Carga de un pronóstico

Para pronosticar, el jugador ingresará:

- goles del equipo local;
- goles del equipo visitante.

Solo se aceptarán números enteros iguales o mayores que cero.

No se admitirán:

- campos vacíos al guardar;
- números negativos;
- decimales;
- texto;
- símbolos.

Las restricciones máximas de goles se definirán posteriormente si fueran necesarias.

## Edición

La edición no requerirá navegar a una nueva pantalla completa.

Al tocar Pronosticar o Editar, se abrirá un panel compacto sobre la pantalla actual.

El panel mostrará:

- equipo local;
- campo de goles local;
- equipo visitante;
- campo de goles visitante;
- acción Cancelar;
- acción Guardar.

Ejemplo conceptual:

Independiente  [ 2 ]  –  [ 1 ]  Racing

Cancelar                         Guardar

## Guardado

Cada pronóstico se guardará de manera individual.

No será necesario completar toda la fecha para guardar.

Después de guardar, la aplicación deberá mostrar una confirmación visible y breve:

> Pronóstico guardado

El valor guardado deberá aparecer inmediatamente en la tarjeta correspondiente.

Si el guardado falla, la aplicación deberá informar claramente:

> No pudimos guardar el pronóstico. Intentá nuevamente.

Un error de conexión no deberá presentarse como un guardado exitoso.

## Regla de cierre

Cada pronóstico podrá cargarse o editarse hasta el horario oficial de inicio de su partido.

El cierre será individual por partido.

No se bloqueará toda la fecha cuando comience el primer encuentro.

La validación final utilizará la hora del servidor, no la hora configurada en el dispositivo del jugador.

Si un jugador intenta guardar después del cierre:

- el sistema rechazará el cambio;
- conservará el último pronóstico guardado antes del cierre;
- mostrará un mensaje claro.

Ejemplo:

> El partido ya comenzó. Tu pronóstico anterior quedó guardado y no puede modificarse.

## Salida de la pantalla

El jugador podrá salir después de guardar cada pronóstico.

No será necesario pulsar un botón general como:

> Guardar toda la fecha

Esto reduce el riesgo de perder varios pronósticos por cerrar accidentalmente la aplicación.

## Diseño y prioridad visual

La pantalla priorizará:

1. partidos sin pronóstico;
2. partidos próximos a cerrar;
3. partidos ya completados;
4. información histórica.

La información secundaria no deberá competir visualmente con la acción de pronosticar.

## Elementos descartados

No se incluirán en esta pantalla:

- noticias deportivas;
- premios;
- publicidad;
- estadísticas innecesarias;
- botón para crear torneos;
- adornos diferentes para cada partido;
- trofeos gigantes;
- cuentas regresivas con segundos;
- navegación innecesaria a una pantalla distinta para editar.

## Accesibilidad y claridad

La interfaz no dependerá únicamente del color para comunicar estados.

Cada estado deberá incluir texto, por ejemplo:

- Pendiente.
- Guardado.
- Cierra pronto.
- Cerrado.
- En juego.
- Finalizado.

Los botones y campos deberán tener un tamaño cómodo para uso móvil.

## Principios aprobados

1. Los pronósticos pendientes aparecen primero.
2. Cada pronóstico se guarda individualmente.
3. La edición ocurre en un panel compacto, sin abandonar la pantalla.
4. El cierre se produce individualmente al comenzar cada partido.
5. La hora del servidor determina si el pronóstico sigue abierto.
6. El jugador recibe confirmación explícita de cada guardado.
7. La pantalla diferencia pronóstico de resultado oficial.
8. Los errores de guardado se informan de forma visible.
9. Un partido iniciado sin pronóstico se muestra como “No cargaste pronóstico”.
10. La interfaz prioriza rapidez, claridad y pocos pasos.

## Fuera del alcance de esta reunión

Esta reunión no define:

- cantidad de puntos;
- criterios de desempate;
- reglas para partidos suspendidos o reprogramados;
- visibilidad de pronósticos ajenos;
- diseño visual definitivo;
- implementación técnica;
- funcionamiento del panel administrativo.

## Próximas reuniones

- RB-003 — Ranking y detalle de participantes
- RB-004 — Reglas y sistema de puntuación
- RB-005 — Partidos suspendidos, reprogramados y corregidos

## Estado final

Las decisiones de RB-002 quedan aprobadas para la versión documental 0.1.
