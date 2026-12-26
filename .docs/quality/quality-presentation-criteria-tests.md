# 🧪 Criterios de Calidad para Tests (`test/` & `integration_test/`)

Este documento define los estándares obligatorios para escribir y mantener los tests de Tracknner: qué se prueba, en qué carpeta, cómo se estructura, cómo se localizan los widgets y qué debe verificarse.

Todo desarrollador y agente de IA debe aplicar estas reglas. El procedimiento paso a paso y las plantillas están en la skill [`create-use-case-test`](../../.agents/skills/create-use-case-test/SKILL.md).

---

## 1. 🎯 Objetivo de los Tests

Los tests validan que **los casos de uso funcionen**: que guarden lo correcto en la base y que fallen con el `CustomError` correcto.

- **Se prueba:** la ejecución del caso de uso, sus validaciones, sus errores y el estado que deja en la base; en la UI, que el evento dispare el caso de uso y que se muestre su resultado.
- **No se prueba:** estilos, colores, textos visibles (cambian con `l10n`) ni navegación pura.
- **Un test nunca cambia el código de producción para pasar.** Si revela un bug, se reporta.

---

## 2. 🧭 Niveles de Test

| | `test/` | `integration_test/` |
|---|---|---|
| Qué se ejecuta | El caso de uso real, obtenido de `sl` | La app completa (`MyApp`) |
| Base de datos | SQLite en memoria, nueva en cada test | Archivo `databaseName` de `.env.test`, borrado en cada test |
| Dispositivo | No | Sí (móvil por defecto; escritorio si no hay) |
| Velocidad | Milisegundos | Segundos (compila e instala la app) |
| Úsalo para | Toda la lógica: reglas, validaciones, errores, persistencia | Comprobar que la pantalla dispara el caso de uso y muestra su resultado |

- **Todo caso de uso tiene sus tests en `test/`.**
- `integration_test/` se suma solo cuando hay una pantalla que lo consume, y no repite todos los casos de error: basta con el flujo feliz y el error que la UI debe mostrar.
- **Tests unitarios** (sin `sl` ni base) solo para funciones puras de dominio, como `domain/services/*_rules.dart`.

---

## 3. 📂 Estructura y Nombres

Ambas carpetas son un **espejo de `lib/` por feature** (`modules/profile/account`, `modules/activity/tracking`, `modules/pet/pet_core`...).

```text
test/
├── architecture/dependency_rules_test.dart  # reglas duras de dependencia entre módulos
├── helpers/                                   # solo en la raíz, nunca dentro de una feature
│   ├── test_dependencies.dart                 # useTestDependencies()
│   ├── seeders.dart                           # seedUser(), seedPet()
│   ├── database_reader.dart                   # readUsers(), readUserById(), readPets(), readPetByUser()
│   └── custom_error_matchers.dart             # throwsCustomError(), throwsValidationError()
└── modules/<módulo>/[<submódulo>/]
    ├── flows/<flujo>_flow_test.dart           # flujo de casos de uso
    └── domain/services/<archivo>_test.dart    # unitario: misma ruta que en lib/

integration_test/
├── app_test.dart                              # ÚNICO punto de entrada: llama al main() de cada flujo
├── app/flows/<flujo>_flow_test.dart       # flujos que cruzan módulos (alta, inicio), espejo de lib/app/
├── helpers/
│   ├── test_app.dart                          # useIntegrationTestApp(), pumpTestApp()
│   └── pump_helpers.dart                      # pumpUntil(), pumpUntilFound(), pumpUntilGone(), tapVisible()
└── modules/<módulo>/[<submódulo>/]flows/<flujo>_flow_test.dart
```

- **Archivos de flujo:** `<flujo>_flow_test.dart` en `snake_case`, dentro de `flows/` (ej. `wallet_coins_flow_test.dart`).
- **Tests unitarios:** misma ruta que el archivo en `lib/`, con sufijo `_test.dart`.
- **Carpetas:** una feature solo tiene carpeta cuando tiene al menos un test.
- **Imports:** `lib/` con `package:running/...`; helpers con import relativo.
- **Helpers compartidos:** `integration_test/` reutiliza `seeders.dart` y `database_reader.dart` de `test/helpers/` con import relativo (p. ej. `../../../test/helpers/...` desde `integration_test/app/flows/`). No se duplican.

---

## 4. 🔑 Keys para Tests de Integración

Los tests de integración validan que un evento de la UI ejecute correctamente su caso de uso, no los estilos ni los textos (que cambian con `l10n`). Por eso las keys se limitan a lo que participa en un caso de uso.

### 4.1. Qué widgets llevan key
- **Entradas:** widgets cuyo valor llega al caso de uso (campos de texto, selectores).
- **Disparos:** widgets cuyo callback llama al controller para ejecutar un caso de uso (botón de envío).
- **Resultados:** widgets que muestran el resultado del caso de uso (contenido, error, error de validación) y el indicador de carga que precede a ese resultado.
- **No llevan key:** textos decorativos, navegación pura, botones de cerrar ni contenedores visuales.

### 4.2. Formato
- Un archivo por módulo: `lib/modules/<módulo>/presentation/constants/<módulo>_keys.dart`; los compartidos van en `lib/shared/constants/shared_keys.dart`.
- Un `enum <Feature>Keys implements LocalKey` por feature (o por carpeta de `app/`, p. ej. `HomeKeys`), en `presentation/constants/`, con valores `<widget><Elemento>` en `lowerCamelCase`. Si otro módulo o `app/` la necesita, se exporta desde `<módulo>_module.dart`. La key sigue siendo `const` y el compilador evita duplicados.
- **Prohibido** `Key('…')` y `ValueKey('…')` con literales en `lib/`.
- Si un test necesita una key que no existe, se agrega al `enum` y al widget en la misma tarea.

```dart
// lib/app/onboarding/constants/onboarding_keys.dart
import 'package:flutter/widgets.dart';

enum OnboardingKeys implements LocalKey { error, submitButton }
```

```dart
// ✅ Widget
ElevatedButton(key: OnboardingKeys.submitButton, onPressed: onPressed, child: label);

// ✅ Test
await tester.tap(find.byKey(OnboardingKeys.submitButton));

// ❌ Literal suelto
ElevatedButton(key: const ValueKey('submit'), onPressed: _onSubmit, child: label);
```

### 4.3. Ubicación de la key
- En widgets privados reutilizados (`_NavigationArrowButton`), se agrega `super.key` al constructor y la key se pasa en la llamada.
- En campos y botones únicos, la key va directamente en el `TextField` / `ElevatedButton`, para que el test lo encuentre sin buscar dentro de otro widget.
- Un error de validación que se muestra como `errorText` de un `TextField` no lleva key propia: se lee desde la key del campo.

---

## 5. 🧱 Criterios para `test/` (sin UI)

### 5.1. Preparación y ejecución
- **`useTestDependencies()`** al inicio de `main()`: arma la DI real con una base en memoria antes de cada test y la cierra después.
- **El caso de uso se obtiene de `sl`**, igual que lo consume la app (`sl<ExecuteCreateUserUseCase>()`). Las acciones con la misma firma se piden por `instanceName` (ej. `addCoinsActionName`). Nunca se instancia el caso de uso a mano.
- **Arrange con `seeders.dart`:** los datos previos se insertan directo en la base, **nunca** llamando al caso de uso bajo prueba ni a otro caso de uso.

### 5.2. Verificación
- **Assert contra la base con `database_reader.dart`**, no solo contra el valor devuelto.
- Un error **no debe dejar cambios**: se comprueba que la base sigue igual (ej. el saldo no cambió).
- **Errores con los matchers:**
  - `throwsValidationError('<campo>')` para `badRequest` de validación (el campo es la `key` del schema o `Dto.fieldKey`).
  - `throwsCustomError(kErrorCodes.<código>)` para el resto.
- Errores asíncronos: `await expectLater(future, matcher)`. Síncronos: `expect(() => ..., matcher)`.

### 5.3. Cobertura mínima por caso de uso
- [ ] Camino feliz: valor devuelto **y** estado guardado en la base.
- [ ] Cada regla del schema relevante (al menos un dato inválido) → `throwsValidationError`, sin cambios en la base.
- [ ] Cada error del datasource (`notFound`, `conflict`, duplicados...) → `throwsCustomError`, sin cambios en la base.
- [ ] Idempotencia o casos límite propios del caso de uso (ej. `ensurePet` no duplica; subir varios niveles de una vez).
- [ ] Si el flujo encadena casos de uso, un test que los recorra en orden.

---

## 6. 📱 Criterios para `integration_test/` (con UI)

### 6.1. Arranque
- **`useIntegrationTestApp()`** al inicio de `main()`.
- Cada test arranca con **`await pumpTestApp(tester, seed: ...)`**: valida `ENVIRONMENT=test`, reinicia la DI, borra la base de prueba, ejecuta `seed` y monta `MyApp` con un router nuevo.
- Los datos previos van en `seed`, antes de montar la app.
- Los seeders usan **datos reales de la app** cuando la pantalla los renderiza (ej. imágenes de `kAvailablePets`): un asset inexistente hace fallar el test.

### 6.2. Esperas
- `pumpUntilFound(tester, finder)` para pasar del spinner al contenido, al modal o a un resultado asíncrono.
- `pumpUntil(tester, condition: ..., description: ...)` para condiciones que no son un widget (ej. `errorText` de un `TextField`).
- `pumpUntilGone(tester, finder)` para comprobar que algo se cerró.
- `pumpAndSettle()` **solo** tras animaciones finitas (flechas del carrusel, entrada de un modal). Con un `CircularProgressIndicator` indeterminado en pantalla, `pumpAndSettle` se agota.
- Cuando aparece un modal o una ruta nueva, `pumpAndSettle()` antes de interactuar: escribir o tocar durante la animación de entrada puede perderse y el test falla de forma intermitente.
- La espera máxima se configura con `E2E_TIMEOUT_SECONDS` (por defecto 10 s; 30 s en CI). No se agregan `Future.delayed` ni esperas fijas.

### 6.3. Interacción
- Texto: `tester.enterText(finder, ...)` y, a continuación, comprobar que llegó al campo (`tester.widget<TextField>(finder).controller?.text`), para que un fallo de entrada sea explícito y no un timeout posterior.
- Toques: `tapVisible(tester, finder)` (hace `ensureVisible` antes de tocar).
- Widgets localizados **solo** con keys del `enum <Módulo>Keys` (sección 4). Nunca por texto visible.

### 6.4. Verificación
- **Primero la base** (`database_reader.dart`), **después la pantalla** (`findsOneWidget` / `findsNothing` sobre keys).

### 6.5. Registro
- Todo flujo nuevo se registra en `integration_test/app_test.dart`; si no, `make test-e2e` no lo ejecuta.
- `make test-e2e` apunta a `app_test.dart`, no a la carpeta: si apuntara a la carpeta, cada flujo correría dos veces.

### 6.6. Ejecución
- **Android:** `make test-e2e` corre por Gradle (`FlutterTestRunner` + `connectedDebugAndroidTest`, puente en `android/app/src/androidTest/`). El reporte es JUnit XML en `build/app/outputs/androidTest-results/`; no hay salida en vivo por test ni `TEST_ARGS`.
- **Escritorio e iOS:** `make test-e2e` usa `flutter test` (salida en vivo; `TEST_ARGS` admite `--file-reporter`). Para iterar rápido, `make test-e2e DEVICE=linux` (o `windows` / `macos`).
- **IDE (`🧪 Tracknner (Integration Tests)`):** usa `flutter test` a través del VM Service; sirve en escritorio y en emuladores AOSP. En un Android físico usa `make test-e2e`: algunos fabricantes relanzan `MainActivity` tras instalar el APK y `flutter test` se queda esperando sin terminar.

---

## 7. 🧰 Helpers

- **Nueva tabla o entidad:** `seed<Entidad>()` en `test/helpers/seeders.dart` y `read<Entidades>()` / `read<Entidad>By...()` en `test/helpers/database_reader.dart`.
- Se usa el mapper de infraestructura del módulo (`fromEntityToDb` / `fromDbToEntity`) para no repetir nombres de columnas.
- Los seeders devuelven la entidad creada para usar sus ids en el test.
- Un helper que solo sirve a la UI va en `integration_test/helpers/`; uno que sirve a ambos, en `test/helpers/`.
- No se crean helpers dentro de las carpetas de features.

---

## 8. 📏 Estilo de Código en Tests

- El linter de `analysis_options.yaml` aplica también a `test/` e `integration_test/`: sin `print`, sin `dynamic`, `final`, comas finales y llaves.
- Estructura Arrange / Act / Assert, separada por líneas en blanco.
- Agrupar con `group('<CasoDeUso o flujo>', ...)`; la descripción de cada `test` / `testWidgets` dice el comportamiento esperado, no la implementación.
- Los finders se declaran una vez al inicio de `main()` (`final nameField = find.byKey(...)`).
- Pasos repetidos de un mismo archivo se extraen a funciones locales (ej. `openUserForm`, `enterName`).
- Commits que solo tocan tests usan el scope `test` (ej. `feat(test): add pet coins flow tests`).

---

## 9. 📋 Checklist para Pull Requests con Tests

- [ ] ¿El test está en el nivel correcto (`test/` para la lógica; `integration_test/` solo si una pantalla dispara el caso de uso)?
- [ ] ¿El archivo está en la ruta espejo de `lib/`, dentro de `flows/`, y se llama `<flujo>_flow_test.dart`?
- [ ] ¿`useTestDependencies()` o `useIntegrationTestApp()` al inicio de `main()`?
- [ ] ¿El caso de uso se obtiene de `sl` (o se dispara desde la UI) y no se instancia a mano?
- [ ] ¿Los datos previos se insertan con seeders y no con casos de uso?
- [ ] ¿Se verifica la base con `database_reader.dart`, incluido que los errores no dejan cambios?
- [ ] ¿Los errores se comprueban con `throwsValidationError` / `throwsCustomError` y el código correcto?
- [ ] ¿Las entradas, disparos y resultados de casos de uso tienen su key del `enum <Módulo>Keys`, sin literales `Key('…')`/`ValueKey('…')`?
- [ ] En integración: ¿`pumpUntilFound` en lugar de `pumpAndSettle` con spinners, espera del modal antes de interactuar y flujo registrado en `app_test.dart`?
- [ ] ¿No se modificó código de producción para que el test pase?
- [ ] ¿`dart format .`, `flutter analyze --fatal-infos --fatal-warnings` y `flutter test` pasan?
