# RB-001 — Ingreso y navegación

**Proyecto:** Proyecto Bochini  
**Aplicación:** Prode Liga  
**Versión:** 0.1  
**Fecha:** 18/07/2026  
**Estado:** Aprobado  

---

## Tema de la reunión

Definir qué encuentra un jugador al ingresar a Prode Liga y cómo navega hacia las funciones principales.

## Objetivo de experiencia

La aplicación debe responder rápidamente la siguiente pregunta:

> ¿Qué tengo que hacer ahora?

El jugador debe poder identificar en pocos segundos:

- a qué torneos pertenece;
- si tiene pronósticos pendientes;
- cómo acceder a esos pronósticos;
- cómo consultar su posición y las reglas.

## Primer ingreso

Después de autenticarse, el jugador accederá a la pantalla:

# Mis torneos

La forma exacta de autenticación se definirá en una reunión y documento posteriores.

## Mis torneos

La pantalla mostrará únicamente los torneos en los que el jugador haya sido incorporado previamente por la administración.

El jugador no podrá crear torneos desde la aplicación.

Cada tarjeta de torneo mostrará, como mínimo:

- nombre del torneo;
- posición actual del jugador;
- puntos acumulados;
- nombre y puntos del líder;
- estado de los pronósticos de la fecha.

Ejemplos de estado:

- Te faltan 3 pronósticos.
- Fecha completada.
- No hay partidos disponibles.

## Creación y administración de torneos

La creación y gestión de torneos se realizará exclusivamente desde un espacio privado de administración.

Los jugadores no podrán:

- crear torneos;
- modificar participantes;
- cargar partidos;
- cargar resultados oficiales;
- cambiar reglas;
- modificar el sistema de puntuación.

Estas funciones no estarán simplemente ocultas visualmente: deberán estar protegidas mediante permisos de administración.

## Ingreso a un torneo

Al seleccionar una tarjeta, el jugador accederá al torneo correspondiente.

La sección inicial será:

# Pronósticos

Esta será la acción principal del producto.

## Navegación interna del torneo

Cada torneo tendrá tres secciones principales:

1. Pronósticos
2. Ranking
3. Reglas

### Pronósticos

Permitirá:

- completar pronósticos pendientes;
- editar pronósticos mientras el partido siga abierto;
- consultar pronósticos anteriores;
- ver los puntos obtenidos en partidos finalizados.

### Ranking

Permitirá:

- consultar las posiciones;
- ver los puntos de cada participante;
- acceder al detalle de un participante.

### Reglas

Permitirá consultar una explicación breve y clara del funcionamiento del torneo.

Deberá explicar, como mínimo:

- cómo se obtienen los puntos;
- cuándo se cierra cada pronóstico;
- cuándo pueden verse los pronósticos de otros jugadores;
- qué sucede si un participante no pronostica;
- cómo se tratan partidos suspendidos o reprogramados;
- cómo se resuelven empates en el ranking;
- cómo se informan correcciones.

Los valores exactos y el sistema de puntuación se definirán en una Reunión Bochini posterior.

## Principios aprobados

1. La aplicación priorizará la acción pendiente del jugador.
2. Solo se mostrarán los torneos asignados al jugador.
3. La creación de torneos será una función administrativa.
4. Al ingresar a un torneo se abrirá la sección Pronósticos.
5. Pronósticos, Ranking y Reglas estarán siempre disponibles dentro del torneo.
6. Las reglas deberán ser breves, visibles y comprensibles.
7. La aplicación distinguirá entre pronóstico y resultado oficial.
8. La navegación deberá requerir pocos pasos y poca lectura.

## Flujo principal aprobado

Inicio de sesión  
↓  
Mis torneos  
↓  
Selección de torneo  
↓  
Pronósticos  
↓  
Ranking o Reglas, cuando el jugador lo necesite

## Fuera del alcance de esta reunión

Esta reunión no define:

- método de autenticación;
- sistema exacto de puntuación;
- criterios definitivos de desempate;
- diseño visual;
- carga y edición detallada de pronósticos;
- funcionamiento del panel administrativo.

## Próximas reuniones

- RB-002 — Mis pronósticos
- RB-003 — Ranking y detalle de participantes
- RB-004 — Reglas y sistema de puntuación

## Estado final

Las decisiones de RB-001 quedan aprobadas para la versión documental 0.1.
