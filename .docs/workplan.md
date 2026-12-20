# Plan de trabajo: preparación para tests de integración

Marca cada paso con `x` cuando quede resuelto: `- [x]`.

## Estado (2026-12-19)

- Pasos 1–10 y 12 completados; todas las decisiones tomadas.
- Paso 11 (CI) implementado y validado en local; queda abierto hasta su **primera ejecución real en GitHub Actions** (PR hacia `develop` para Linux; `develop → production` para el emulador).
- Reglas de tests: [`.docs/quality/quality-presentation-criteria-tests.md`](quality/quality-presentation-criteria-tests.md). Procedimiento: [`.agents/skills/create-use-case-test/SKILL.md`](../.agents/skills/create-use-case-test/SKILL.md).

### Criterios de aceptación del issue #24

- [x] Los flujos funcionales actuales cuentan con pruebas de integración que pasan en local (perfil: onboarding y usuario que vuelve; Linux y Android físico). Activity y game_engine aún no tienen pantallas: sus casos de uso se cubren en `test/`.
- [x] `AGENTS.md` refleja la guía técnica, estructura y convenciones (sección 1.3: entorno `.env.test`, base de prueba inyectada con `pumpTestApp`, `WidgetTester`, `pumpAndSettle` y keys obligatorias).
- [x] Skills de IA creadas: `create-use-case-test`, con las reglas en `quality-presentation-criteria-tests.md`.
- [ ] `ci-pr.yml` ejecuta los tests sin ventana y `Validate PR` bloquea el merge (rulesets de `develop`, `production` y `phase/*`). Rulesets verificados en GitHub (2026-12-19): ambos `active`, sin bypass, con `Validate PR` obligatorio y `strict`; Actions permite acciones de terceros. Pendiente: la primera ejecución real del nuevo workflow en un PR.

### Hallazgos fuera de alcance (pendientes)

- `QueryUserLocalDatasource.queryUser`, `queryUserIsPremium` y `queryUserVirtualCoins` filtran por `id = ?`, pero la columna es `userId`: fallarían al usarse (hoy ningún caso de uso los llama).
- Un nombre de usuario duplicado lanza `CustomError.badRequest`; por `AGENTS.md` correspondería `conflict`. El test `create_user_flow_test.dart` refleja el comportamiento actual.
- `BaseController.executeUseCase` no registra en el log los errores que captura, lo que dificulta diagnosticar fallos en tests de integración.
- `l10n` no está conectada a `MaterialApp` (trabajo futuro).

## Diagnóstico de partida

| # | Hallazgo | Archivo | Gravedad |
|---|---|---|---|
| A | `integration_test` no está en `dev_dependencies` ni en `pubspec.lock` | `pubspec.yaml` | 🔴 Bloqueante |
| B | `integration_test/` no existe, aunque `launch.json` y el `Makefile` ya la usan | raíz | 🔴 |
| C | El nombre de la base (`tracknner_db.sqlite`) está fijo; los tests borrarían la base de desarrollo (`~/Documents` en Linux, mismo applicationId en Android) | `lib/core/infrastructure/database/config/database_connection.dart` | 🔴 |
| D | `main()` valida el entorno, registra la DI y llama a `runApp` en línea; no se puede arrancar la app dos veces | `lib/main.dart` | 🔴 |
| E | No hay forma de reiniciar la DI: `sl` es global, registrar dos veces falla y nadie cierra la base antes de `sl.reset()` | `lib/core/di/injection_container.dart`, `database_di.dart`, `*_di.dart` | 🔴 |
| F | `disconnect()` no está en `LocalDbClient` y no existe un método para borrar la base | `local_db_client.dart`, `database_di.dart` | 🟠 |
| G | `appRouter` es un `GoRouter` global; su ubicación pasa de un test al siguiente | `lib/core/presentation/routers/app_router.dart` | 🟠 |
| H | `AppEnvs.validateRequired()` llama a `exit(1)` y cierra el proceso de pruebas | `lib/core/infrastructure/config/app_envs.dart` | 🟡 |
| I | No hay ninguna `Key`; los textos están fijos en constantes y `l10n` no está conectada a `MaterialApp` | `lib/modules/profile/presentation/**`, `lib/shared/widgets/bottom_nav.dart`, `lib/main.dart` | 🟠 |
| J | Los `CircularProgressIndicator` indeterminados y la I/O real de SQLite pueden agotar `pumpAndSettle()` | `my_profile_screen.dart`, `user_form.dart` | 🟡 |
| K | `.gitignore` ignora `.env*`: en CI no existirá `.env.test` | `.gitignore` | 🟡 (CI) |
| L | La carpeta `test/` está borrada localmente; el `flutter test` del CI fallaría | `test/` | 🟡 |

## Pasos

- [x] **1. Dependencia** (A)
  - Agregar `integration_test: sdk: flutter` en `dev_dependencies` del `pubspec.yaml`.
  - Ejecutar `flutter pub get`.

- [x] **2. Separar la base de datos por entorno** (C, F)
  - En `app_envs.dart`, agregar un getter `databaseName`: `tracknner_test.sqlite` si `isTest`, `tracknner_db.sqlite` en otro caso (opcional: variable `DB_NAME` en los `.env`).
  - En `database_di.dart`, pasar `databaseName: AppEnvs.databaseName` a `DatabaseConnection`.
  - En `DatabaseConnection`, agregar `deleteFromDisk()`, que cierra la conexión y llama a `deleteDatabase(path)`.
  - Registrar la base con su cierre: `sl.registerSingleton<LocalDbClient>(conn, dispose: (_) => conn.disconnect())`.

- [x] **3. Bootstrap reutilizable** (D, E)
  - Crear `lib/core/di/app_di.dart` con:
    - `initAppDependencies()`: base de datos, profile, petCore, missions y tracking, en el orden actual.
    - `resetAppDependencies()`: `await sl.reset(dispose: true)`.
  - Reducir `main.dart` a `validateRequired()`, `ensureInitialized()`, `initAppDependencies()` y `runApp`.

- [x] **4. Router nuevo por test** (G)
  - Convertir `appRouter` en una función `createAppRouter()`; las ramas y el shell también se construyen dentro de funciones para no compartir `GlobalKey` entre routers.
  - Hacer que `MyApp` reciba el router como parámetro obligatorio (`main.dart` en producción, `pumpTestApp()` en los tests).

- [x] **5. `validateRequired` sin cerrar el proceso** (H)
  - Lanzar `CustomError.internalServer` en lugar de llamar a `exit(1)`, sin evaluar el entorno.

- [x] **6. Convención de `Key`** (I)
  - Alcance: los tests validan que un evento de la UI ejecute el caso de uso correcto, no los estilos ni la navegación. Solo llevan key los widgets que **alimentan o disparan un caso de uso** y los que **muestran su resultado**.
  - Un archivo por módulo: `lib/modules/<módulo>/presentation/constants/<módulo>_keys.dart` (compartidos: `lib/shared/constants/shared_keys.dart`).
  - Formato: `enum <Módulo>Keys implements LocalKey`, con valores `<widget><Elemento>` en lowerCamelCase. Así las keys siguen siendo `const` y el compilador evita duplicados.

    ```dart
    enum ProfileKeys implements LocalKey { userFormNameField, userFormSubmitButton }

    const _SubmitButton(key: ProfileKeys.userFormSubmitButton);  // widget
    find.byKey(ProfileKeys.userFormSubmitButton);                // test
    ```

  - Prohibido `Key('…')` y `ValueKey('…')` en `lib/`.
  - Sin plugin de linter por ahora: la regla queda en `.docs/quality/quality-presentation-criteria-tests.md` (sección 4) y se revisa en el PR. Si se quiere obligar más adelante, la única regla útil es `avoid_literal_keys`.
  - Elementos de perfil:
    - [x] Entradas: `TextField` del nombre (`userFormNameField`) y flechas del carrusel (`userFormPreviousPetButton`, `userFormNextPetButton`); `choosePet` define los datos de `EnsureUserPetUseCase`.
    - [x] Disparo: botón de `_SubmitButton` (`userFormSubmitButton`, `createUser`). `checkExistingAccount` se dispara al montar `MyProfileScreen`, así que no necesita key.
    - [x] Resultados: indicador de carga (`myProfileLoading`), `_ProfileContent` (`myProfileContent`), `_ProfileError` (`myProfileError`) y error general del formulario (`userFormError`). El error de validación del nombre es el `errorText` del `TextField`: se lee con `userFormNameField`.
  - Sin key: saludo, `_StartRunButton`, bottom nav, contenedor de `WindowModal` y `PageView` del carrusel (no consumen casos de uso).

- [x] **7. Tests de casos de uso con SQLite real, sin UI** (L)
  - Ubicación: `test/`. Usan `initAppDependencies(inMemoryDatabasePath)` con `sqflite_common_ffi`; no necesitan dispositivo.
  - Base SQLite en memoria, nueva en cada test: `path_provider` no funciona en `flutter test`, así que `DatabaseConnection` no resuelve carpeta cuando el nombre es `inMemoryDatabasePath`.
  - Cada archivo llama a `useTestDependencies()` (setUp: DI + base; tearDown: `resetAppDependencies()`, que cierra la base).
  - Los casos de uso se obtienen de `sl` (mismas acciones que usa la app); los datos previos se insertan con `seeders.dart` y la base se comprueba con `database_reader.dart`, nunca con el caso de uso bajo prueba.
  - Cubren los módulos sin pantallas (tracking, missions, pet_core) y la lógica de perfil: 27 tests.

- [x] **8. Tests de flujo con UI en `integration_test/`** (B)
  - Solo flujos con pantalla: evento de la UI → caso de uso → resultado. Se comprueba primero la base, con `test/helpers/database_reader.dart` (los repositorios no están registrados en `sl`), y después la UI.
  - Cada archivo llama a `useIntegrationTestApp()` (binding de integración + `resetAppDependencies()` en tearDown) y cada test arranca con `pumpTestApp(tester, seed: ...)`.
  - `pumpTestApp` exige `ENVIRONMENT=test` antes de borrar la base, para no tocar nunca la de desarrollo.
  - Flujos de perfil (4 tests): onboarding con elección de mascota, nombre inválido, usuario con mascota y usuario sin mascota.

### Estructura de `test/` e `integration_test/`

Ambas carpetas son un espejo de `lib/` por feature: misma ruta que el submódulo (`modules/profile`, `modules/activity/tracking`, `modules/game_engine/pet_core`...).

- `flows/`: dentro de cada feature, los tests del flujo de sus casos de uso. Se nombran `<flujo>_flow_test.dart`.
- Tests unitarios de una pieza concreta (servicio, validador): misma ruta que el archivo en `lib/`, con sufijo `_test.dart`.
- `helpers/`: solo en la raíz de cada carpeta, nunca dentro de una feature.
- Una feature solo tiene carpeta cuando tiene al menos un test.

```
test/                                         # casos de uso + SQLite real, sin UI
├── helpers/
│   ├── test_dependencies.dart                # useTestDependencies(): DI con base en memoria por test y reset al terminar
│   ├── seeders.dart                          # seedUser() y seedPet(): inserción directa en la base; también lo usa integration_test/
│   ├── database_reader.dart                  # readUsers(), readUserById(), readPets(), readPetByUser(): verificación de la base
│   └── custom_error_matchers.dart            # throwsCustomError(statusCode) y throwsValidationError(fieldPath)
└── modules/
    ├── profile/
    │   └── flows/
    │       └── create_user_flow_test.dart    # CreateUser + GetUserAlreadyHaveAnAccount + EnsureUserPet
    ├── activity/
    │   └── tracking/
    │       ├── domain/services/run_session_rules_test.dart   # unitario
    │       └── flows/
    │           └── run_session_flow_test.dart # StartRunSession → FinishRunSession
    └── game_engine/
        ├── missions/
        │   └── flows/
        │       └── daily_mission_flow_test.dart   # GetDailyMission → ValidateMission
        └── pet_core/
            └── flows/
                ├── pet_coins_flow_test.dart       # AddCoins / DeductCoins
                └── pet_experience_flow_test.dart  # AddExperience

integration_test/                             # evento de UI → caso de uso → resultado
├── app_test.dart                             # único punto de entrada (Makefile y launch.json): llama al main() de cada flujo
├── helpers/
│   ├── test_app.dart                         # useIntegrationTestApp() y pumpTestApp(tester, seed): valida ENVIRONMENT=test, resetea la DI, borra la base, siembra y monta MyApp
│   └── pump_helpers.dart                     # pumpUntil(), pumpUntilFound(), pumpUntilGone() y tapVisible()
└── modules/
    └── profile/
        └── flows/
            ├── onboarding_flow_test.dart     # sin usuario: modal → nombre + mascota → enviar → perfil
            └── returning_user_flow_test.dart # usuario precargado: perfil directo
```

- `app_test.dart` reúne todos los flujos para compilar e instalar la app una sola vez por ejecución en el dispositivo.
- `integration_test/` importa `seeders.dart` y `database_reader.dart` desde `test/helpers/` con un import relativo, para no duplicar código.
- `seedPet()` usa una mascota real de `kAvailablePets`, porque la pantalla de perfil carga su imagen.
- `activity` y `game_engine` entran en `integration_test/modules/` cuando tengan pantalla.
- Cada flujo nuevo se agrega a `app_test.dart`; si no, `make test-e2e` no lo ejecuta.

- [x] **9. Esperas y animaciones** (J)
  - `pumpUntilFound` / `pumpUntil` para pasar del spinner al contenido o al modal y esperar el error de validación (el spinner indeterminado agota `pumpAndSettle`).
  - `pumpAndSettle` solo tras acciones con animación finita: flechas del carrusel.
  - `tapVisible` hace `ensureVisible` antes de tocar, porque el formulario está dentro de un `SingleChildScrollView`.

- [x] **10. Comandos**
  - `Makefile`: `test-unit` (`flutter test`), `test-e2e` (`flutter test integration_test/app_test.dart --dart-define-from-file=.env.test -d <dispositivo>`) y `test`, que ejecuta ambos.
  - `test-e2e` usa el primer móvil (Android/iOS) que lista `flutter devices --machine`; si no hay ninguno, avisa que se conecte uno y usa el escritorio de la PC (`windows`, `linux` o `macos`, según el sistema). `DEVICE=<id>` fuerza un dispositivo.
  - Se apunta a `app_test.dart` y no a la carpeta: si se pasara `integration_test/`, cada `*_flow_test.dart` correría dos veces (solo y desde `app_test.dart`).
  - `.vscode/launch.json`: `Unit Tests` (`test/`), `Integration Tests` (`app_test.dart` con `.env.test`) y el compound `All Tests`.
  - Android: `make test-e2e DEVICE=emulator-5554`.
  - Comandos documentados en el `README.md` (sección «🧪 Tests» y opciones de ejecución).

- [ ] **11. CI** (K, L)

  Tests en `.github/workflows/ci-pr.yml` con rigor creciente según la rama destino:

  | Destino del PR | Se agrega |
  |---|---|
  | Todas las ramas | Formato, análisis y **tests de `test/`** |
  | `phase/**` | (sin cambios) |
  | `develop` | **Integración en Linux desktop** (`xvfb-run`) y compilación del APK |
  | `production` | **Integración en emulador Android** |

  > Implementado y validado en local (sintaxis YAML, lógica del job final, `make` con `TEST_ARGS` y 4 ejecuciones de `e2e-linux` con la configuración del CI). Falta la **primera ejecución real en GitHub Actions** para cerrar el paso: abrir un PR hacia `develop` (Linux) y, cuando toque, uno de `develop` a `production` (emulador).

  - [x] **11.1. Jobs en paralelo con un job final `Validate PR`**
    - Jobs: `quality` (rama, título, formato y análisis), `changes`, `unit-tests`, `e2e-linux`, `build-apk` y `e2e-android`.
    - Preparación de Flutter compartida en la acción compuesta `.github/actions/setup-flutter`.
    - Cada job decide con `if:` si corre según `github.base_ref`; un job saltado cuenta como correcto.
    - Job final `Validate PR` con `needs:` a todos y `if: always()`: falla si alguno falló o se canceló. Conserva el nombre del *required status check*, así que `ruleset-core.json` y `ruleset-phase.json` no cambian.
    - Validación de rama y concurrencia (`cancel-in-progress`) se mantienen.
  - [x] **11.2. `unit-tests` en todos los PR** (si cambia código, ver 11.8)
    - `make test-unit` sin dispositivo (SQLite en memoria). Confirmar en la primera ejecución que el runner trae `libsqlite3`.
  - [x] **11.3. `e2e-linux` (destino `develop` y `production`)**
    - Paquetes: `libgtk-3-dev`, `ninja-build`, `clang`, `cmake`, `pkg-config`, `libsqlite3-dev`, `xvfb`.
    - `.env.test` generado desde `env.TEST_ENV_FILE` del workflow (`ENVIRONMENT=test`, `databaseName=tracknner_test.sqlite`, `E2E_TIMEOUT_SECONDS=30`), `mkdir -p ~/Documents` y `xvfb-run -a make test-e2e DEVICE=linux`, el mismo comando que en local.
  - [x] **11.4. `e2e-android` (destino `production`)**
    - `reactivecircus/android-emulator-runner@v2` (API 34, `google_apis`, x86_64) en `ubuntu-latest` con KVM habilitado; Java 17 con caché de Gradle y caché del AVD.
    - Mismo `.env.test` que en 11.3 y `make test-e2e DEVICE=emulator-5554`.
  - [x] **11.5. `build-apk` (destino `develop` y `production`)**: `flutter build apk --debug`, como hoy, en su propio job y con caché de Gradle.
  - [x] **11.6. Timeout configurable en `pumpUntil`**
    - `E2E_TIMEOUT_SECONDS` (`int.fromEnvironment`, por defecto 10 s; 30 s en CI), documentado en `.env.template`. Vacío o ausente usa el valor por defecto.
    - `timeout-minutes` en cada job.
  - [x] **11.7. Diagnóstico al fallar**: `TEST_ARGS="--file-reporter json:build/reports/<job>.json"` en `make`, y el job sube `build/reports/` como artifact solo si falla.
  - [x] **11.8. Ejecutar tests solo si cambian archivos que los afectan**
    - Job `changes` al inicio (`dorny/paths-filter`) con la salida `code`, que es `true` si cambió alguno de: `**/*.dart`, `pubspec.yaml`, `pubspec.lock`, `assets/**`, `android/**`, `linux/**`, `analysis_options.yaml`, `Makefile`, `.github/workflows/ci-pr.yml`, `.github/actions/**`.
    - `unit-tests`, `e2e-linux`, `e2e-android` y `build-apk` agregan `needs: changes` y `needs.changes.outputs.code == 'true'` a su `if:`; si no hay cambios quedan `skipped`.
    - `quality` corre siempre.
    - No usar `paths:` en `on:`: el workflow no correría, el check obligatorio quedaría pendiente y bloquearía el merge.
    - Rulesets sin cambios: solo exigen `Validate PR`, que corre siempre y trata `skipped` como correcto.
  - [x] **11.9. Documentación**: cabecera de `ci-pr.yml`, tabla «Validaciones CI por Nivel de Rama» de `CONTRIBUTING.MD`, sección «🧪 Tests» del `README.md` y skill `create-use-case-test`.
  - [x] **11.10. Estabilidad del onboarding**: tras aparecer el modal se espera su animación (`pumpAndSettle`) y se comprueba que el texto llegó al campo; se observó un fallo intermitente antes del ajuste.

- [x] **12. Verificación final** (2026-12-19)
  - `dart format --set-exit-if-changed .`: 0 archivos cambiados (mismo comando que el CI).
  - `flutter analyze --fatal-infos --fatal-warnings`: sin problemas.
  - `flutter test`: 27 tests, todos pasan.
  - `make test-e2e DEVICE=linux`: 4 tests de integración, todos pasan (también pasaron antes en Android físico).

## Decisiones pendientes

- [x] Plataforma principal: móvil conectado (Android/iOS); escritorio de la PC (Windows/Linux/macOS) como respaldo con advertencia.
- [x] Base de prueba: en memoria para `test/`; archivo aparte (`databaseName` de `.env.test`) para `integration_test/`.
- [x] Carpeta `test/` borrada: se crea de nuevo siguiendo el estándar definido; no se restaura.
- [x] CI: tests de `test/` en todos los PR; integración en Linux hacia `develop` y en emulador Android hacia `production`; jobs en paralelo con job final `Validate PR` (paso 11).
- [x] CI: los jobs de tests y build solo corren si cambian archivos que los afectan (`.dart`, `pubspec.*`, `assets/`, carpetas nativas, configuración de análisis/ejecución); `quality` corre siempre; rulesets sin cambios (11.8).
- [x] Keys: `enum <Módulo>Keys implements LocalKey` en un `*_keys.dart` por módulo, solo para entradas, disparos y resultados de casos de uso; sin plugin de linter.
- [x] Estructura de `test/` e `integration_test/`: espejo de `lib/` por feature, con `flows/` dentro de cada feature para los flujos de casos de uso.
- [x] `l10n`: fuera de esta tarea (trabajo futuro). Los tests ya no dependen de textos visibles: localizan widgets con keys.
