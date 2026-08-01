Estado: APROBADO

Fecha: 01-08-2026

Versión: MVP Express

Participantes:

- Ari
- Glo (Arquitectura)
- Codex (Implementación)

Resultado:

✅ VALIDADO


-------
# RB-003 · Validación MVP

Estado: APROBADO

Fecha: 01-08-2026

## Objetivo

Validar el primer flujo completo de Prode Liga utilizando usuarios reales, base de datos real y partidos reales.

---

## Alcance

Se probó el MVP Express con:

- 3 usuarios reales
- 1 competencia
- Fecha 3 del Clausura 2026
- 15 partidos oficiales
- Supabase
- Next.js
- Server Actions
- PostgreSQL
- Row Level Security

---

## Casos validados

### Autenticación

✅ Login ADMIN

✅ Login USER

✅ Logout

---

### Base de datos

✅ Migraciones

✅ RLS

✅ save_prediction()

✅ Seed real

---

### Pronósticos

✅ Crear

✅ Editar antes del inicio

✅ Persistencia

✅ Recarga de página

---

### Seguridad

✅ Cada usuario solamente visualiza sus propios pronósticos.

✅ ADMIN identificado mediante app_metadata.role.

✅ Escritura únicamente mediante función segura.

---

### Bloqueo horario

Validado.

Los partidos iniciados muestran:

"No cargaste pronóstico"

y no permiten edición.

Los partidos futuros permanecen editables.

---

## Conclusión

Se considera validado el primer circuito completo de Prode Liga.

El MVP deja de ser una arquitectura y pasa a ser una aplicación funcional.

---

## Próximo objetivo

Implementar:

- carga manual de resultados;
- cálculo automático de puntaje;
- ranking básico.

Posteriormente realizar deploy en Vercel y comenzar la prueba privada con Ari, Daniel y Marcela.
