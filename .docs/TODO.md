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

---

## 🌱 Menú de escenarios dentro de la app (después del MVP)

**Cuándo:** crear el ticket una vez terminado el MVP.

**Contexto:** hoy un escenario de desarrollo se elige al compilar (`make dev SCENARIO=<id>`, ver [Escenarios de desarrollo](dev-tools/seed-scenarios.md)). Cambiar de escenario obliga a relanzar la app desde la PC.

**Alcance propuesto para el ticket:**
- [ ] Pantalla oculta, solo en `ENVIRONMENT=dev` y modo debug, que liste `kDevScenarios` con su descripción.
- [ ] Al elegir uno: borrar la base de dev, cargar el escenario y reiniciar la navegación, sin recompilar.
- [ ] Mantener la dependencia en un solo sentido: `core/`, `shared/` y `modules/` no importan `dev_tools/`.

---

## 🐧 Compilación de Linux falló una vez

**Cuándo:** revisar cuando se vuelva a usar el escritorio Linux para desarrollo.

**Contexto:** el 2026-12-19, durante el issue #12, `flutter run -d linux` terminó con `Error: Build process failed` sin más detalle, poco antes de un reinicio inesperado de la sesión. Antes, `make test-e2e DEVICE=linux` había compilado sin problemas. No se investigó para priorizar las pruebas en el teléfono.

- [ ] Ejecutar `flutter build linux --debug -v` y revisar el error; limpiar `build/linux` si quedó a medias.

---

## 🪙 Monedas ganadas en la sesión de carrera (milestone de `activity` / cierre de carrera)

**Cuándo:** al crear los tickets del milestone de `activity` (o el del cierre de carrera, si va aparte).

**Contexto:** la tabla `RunningSession` tiene la columna `earnedCoins`, y el historial debe mostrar las monedas ganadas en cada carrera (HU 1.4, REQ-1.8). Antes de la reestructura (#32) se planeaba que `gamification` emitiera `RewardGranted` y `activity` lo guardara. Con la arquitectura actual no hay eventos: el cierre de carrera lo coordina `app/` (regla 4 de [`project-structure.md`](architecture/project-structure.md)).

**Alcance propuesto para el ticket:**
- [x] `activity/tracking` expone en su API pública un caso de uso para anotar en una sesión ya guardada las monedas ganadas (p. ej. `RecordEarnedCoins(sessionId, coins)`).
- [ ] El coordinador del cierre de carrera en `app/` lo llama después de que `gamification/rewards` calcule y acredite las monedas: `activity` guarda la sesión → `rewards` acredita → `activity` anota las monedas → navegar al resumen.
- [ ] Test de flujo: al cerrar una carrera que cumple la misión, la sesión guardada tiene `earnedCoins` igual a lo acreditado en `wallet`.

---

## 🔔 Ícono propio para las notificaciones (antes de publicar la app)

**Cuándo:** cuando exista el diseño del ícono de la app.

**Contexto:** la notificación de carrera en curso (#47) usa `@mipmap/launcher_icon`. Android pinta el ícono pequeño de las notificaciones solo con su silueta, así que un ícono a color se ve como un cuadro blanco en algunos teléfonos.

- [ ] Crear un ícono blanco y monocromo con fondo transparente en `android/app/src/main/res/drawable/` (p. ej. `ic_notification`).
- [ ] Cambiar `_defaultIcon` en `lib/core/infrastructure/adapters/local_notifications_adapter.dart`.

---

## 📦 Subir `flutter_local_notifications` a la versión 23

**Cuándo:** cuando Flutter compile por defecto con la API 37 de Android, o si se sube a mano el Android Gradle Plugin.

**Contexto:** la versión 23 exige `compileSdk` 37, y el proyecto usa 36 (el valor de Flutter) con AGP 9.1, que recomienda 36 como máximo. Por eso #47 quedó en `^22.3.3`, que tiene la misma API.

- [ ] Subir `compileSdk` a 37 y el AGP a una versión que lo soporte, o esperar a que Flutter lo haga.
- [ ] Actualizar a `^23.x` y comprobar `flutter build apk` y `make test-e2e`.
