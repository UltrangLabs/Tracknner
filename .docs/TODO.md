# Pendientes del proyecto

Trabajo identificado durante el desarrollo que no entra en el ticket actual. Cada sección se convierte en un ticket cuando llegue su momento.

---

## 🧪 Tests de widgets (después del MVP)

**Cuándo:** crear el ticket una vez terminado el MVP.

**Contexto:** el estándar actual ([`quality-presentation-criteria-tests.md`](quality/quality-presentation-criteria-tests.md)) cubre dos niveles: casos de uso en `test/` y flujos de UI que disparan casos de uso en `integration_test/`. No incluye tests de widgets, así que el comportamiento visual que no depende de un caso de uso no tiene cobertura.

**Casos detectados:**
- `PetProgressSection` (perfil): en el nivel máximo la barra queda llena y la etiqueta muestra «MAX» en lugar de `experiencia / requisito`; en los demás niveles el progreso se limita a `[0, 1]`. Origen: issue #12.

**Alcance propuesto para el ticket:**
- [ ] Definir el nivel «widget» en el estándar: qué se prueba (estados visuales que dependen de parámetros), qué no (estilos, colores, textos de `l10n`) y dónde viven (`test/` espejo de `lib/.../presentation/widgets/`).
- [ ] Decidir cómo se localizan los elementos sin texto visible (keys de `<módulo>_keys.dart` o finders por tipo) y documentarlo en la sección 4 de los criterios de tests.
- [ ] Actualizar la skill `create-use-case-test` (o crear una skill específica) con plantillas de `testWidgets` + `pumpWidget` sin DI ni base.
- [ ] Cubrir los casos detectados arriba.
