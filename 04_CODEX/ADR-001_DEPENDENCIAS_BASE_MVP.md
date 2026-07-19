# ADR-001 — Dependencias base del MVP

**Proyecto:** Proyecto Bochini  
**Aplicación:** Prode Liga  
**Fecha:** 19/07/2026  
**Estado:** Aprobado  

## Contexto

Durante la inicialización del MVP se verificaron las versiones estables disponibles y su compatibilidad con Next.js 16.2.10 y sus herramientas oficiales.

## Decisiones

### TypeScript 5.9.3

Se utiliza TypeScript 5.9.3 porque TypeScript 7.0.2, aunque compilaba el proyecto, resultó incompatible con el parser incluido por la configuración oficial de ESLint de Next.js 16.2.10.

### ESLint 9.39.5

Se utiliza ESLint 9.39.5 porque ESLint 10.7.0 todavía no era compatible con varios plugins incluidos por `eslint-config-next` 16.2.10. Esta versión permite ejecutar el análisis estático sin sobreescribir dependencias pares incompatibles.

### Override de PostCSS 8.5.10

Se fuerza PostCSS 8.5.10 mediante `overrides` porque Next.js 16.2.10 declara PostCSS 8.4.31, versión afectada por una vulnerabilidad XSS de severidad moderada. Con el override, la auditoría de npm no informa vulnerabilidades y el proyecto mantiene correctamente sus comprobaciones de tipos, lint y build.

El override se retirará cuando una versión estable de Next.js declare oficialmente una versión de PostCSS igual o posterior a 8.5.10, y esa actualización supere las comprobaciones `npm run typecheck`, `npm run lint`, `npm run build` y `npm audit` sin vulnerabilidades relacionadas.

## Alcance

Estas decisiones corresponden a las dependencias base del Sprint Exprés Clausura 2026. Deberán revisarse únicamente durante una actualización deliberada de dependencias.
