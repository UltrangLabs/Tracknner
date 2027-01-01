# 🤖 Instrucciones para Agentes de IA (AGENTS.md) - Tracknner

Este documento establece las directrices obligatorias, estándares de arquitectura, reglas de análisis estático y convenciones de calidad que todo agente de IA o desarrollador debe seguir rigurosamente al generar o modificar código en este repositorio.

---

## 1. 🏗️ Arquitectura y Organización del Proyecto

Tracknner implementa una **Arquitectura Limpia Modular (Clean Architecture)** con separación estricta de dominios, submódulos e infraestructura.

### 1.1. Estructura de Directorios (`lib/`)

Estructura modular por **módulos** (macro-dominios) y **features**. La referencia completa, con el árbol detallado y todas las reglas, es [`.docs/architecture/project-structure.md`](../.docs/architecture/project-structure.md).

```text
lib/
├── main.dart                       # Entrada: arranca la DI de app/ y el router
├── app/                            # Ensamblado: el único lugar que conoce todos los módulos
│   ├── di/                         # Llama a register<Módulo>Module() y registra los coordinadores de app/
│   ├── router/                     # Rutas (go_router) y constantes de rutas
│   ├── layout/                     # Esqueleto con barra inferior
│   ├── onboarding/                 # Coordinador del alta (profile → pet)
│   └── home/                       # Pantalla de inicio: compone widgets de varios módulos
├── core/                           # Plomería sin lógica de negocio
│   ├── di/                         # Service locator global (get_it: sl)
│   ├── domain/                     # Errores (CustomError), tipos (Unknown, AppUuid) y contrato de casos de uso
│   ├── infrastructure/             # Adaptadores de librerías, config y base de datos
│   │   └── database/               # Conexión, MigrationRunner y migrations/<módulo>/ (todas las tablas)
│   └── presentation/               # BaseController
├── shared/                         # UI transversal sin lógica de negocio (tema, espaciados, widgets genéricos)
├── dev_tools/                      # Seeders de desarrollo (solo los importa main.dart)
└── modules/                        # Macro-dominios de negocio
    ├── profile/                    # Compartido: account (usuario) y wallet (saldo)
    ├── activity/                   # Esfuerzo físico: tracking (sesión de carrera) …
    ├── gamification/               # Objetivos y recompensas: missions …
    └── pet/                        # Mascota virtual: pet_core …
```

### 1.2. Reglas de Capas por Módulo / Submódulo
Cada módulo o submódulo sigue una estructura de capas estricta:
Las carpetas se crean bajo demanda (una feature sin pantallas no tiene `presentation/`).
1. **`domain/`**: Entidades, contratos de repositorios (`*Repository`), interfaces de fuentes de datos (`*Datasource`), contratos de DTOs (`abstract interface class *Dto`) y reglas de negocio puras. **Sin dependencias externas ni de Flutter.**
2. **`application/`**: Casos de uso (`*UseCase`), implementaciones de DTOs (`*DtoImpl` con método estático `.create({rawData, validator})`), esquemas de validación con `LucidValidator` y orquestación de la lógica de negocio.
3. **`infrastructure/`**: Implementaciones de repositorios (`*RepositoryImpl`), implementaciones de datasources locales o remotos (`*LocalDatasource`, `*RemoteDatasource`), mappers (`*Mapper`) y adaptadores externos.
4. **`presentation/`**: Controladores de estado (BLoC / Cubit / Riverpod / Notifiers / BaseController), pantallas (`*Screen`), vistas y widgets propios del módulo.
5. **`di/`**: Inyección de dependencias de la feature (`init*Di()`, que solo llama el `register<Módulo>Module()` de su módulo) registrando DB, esquemas, validadores, datasources, repositorios, use cases y actions/controllers.
6. **`*_module.dart`**: fachada con la **API pública** del módulo (lo que otros pueden usar) y la función `register<Módulo>Module()`. Nadie de fuera importa archivos internos de otro módulo; las tablas y migraciones viven en `core/infrastructure/database/migrations/<módulo>/`.

### 1.3. Reglas de dependencia (resumen)

| Reglas duras (las vigilan `test/architecture/dependency_rules_test.dart` y `migration_rules_test.dart`) | Reglas blandas (se revisan en el PR) |
|---|---|
| `core/` y `shared/` no importan `app/` ni `modules/` | Elegir entre callback en `app/di` o coordinador en `app/` |
| `profile` no importa otro módulo; un módulo de negocio solo puede importar `profile` | Cuándo usar espacios de composición (`extraCards`) o componer la pantalla en `app/` |
| Desde fuera de un módulo solo se importa su `*_module.dart` (excepción: `dev_tools/` y `test/` pueden importar mappers internos) | Evitar en lo posible imports entre features de un mismo módulo |
| Sin ciclos entre features de un mismo módulo | Mantener delgados los coordinadores de `app/` |
| Solo `main.dart` y `dev_tools/` importan `dev_tools/` | |
| Id de migración `<módulo>.<feature>.<nnn>`: módulo y feature donde vive el código que usa la tabla, numerado `001`, `002`… por feature, en la carpeta de su módulo y registrado en `appMigrations()`; un id publicado no cambia | |

Un módulo nunca llama a otro: si una acción cruza módulos, la coordina `app/` (detalle en la regla 4 de `project-structure.md`).

### 1.4. Tests (`test/` e `integration_test/`)
Ambas carpetas son un espejo de `lib/` por feature, con los tests de flujo de casos de uso en `flows/`:
- **`test/`**: casos de uso reales vía `sl` con SQLite en memoria, sin dispositivo; también tests unitarios de dominio puro.
- **`integration_test/`**: evento de la UI → caso de uso → resultado, en un dispositivo. Punto de entrada único: `integration_test/app_test.dart`.

```text
test/helpers/                     # useTestDependencies, seeders, database_reader, matchers de CustomError
test/architecture/                # reglas duras de dependencia entre módulos
test/modules/<módulo>/.../flows/<flujo>_flow_test.dart
integration_test/app_test.dart    # registra el main() de cada flujo
integration_test/helpers/         # useIntegrationTestApp, pumpTestApp, pumpUntil*, tapVisible
integration_test/app/flows/<flujo>_flow_test.dart   # flujos que cruzan módulos (alta, inicio)
integration_test/modules/<módulo>/flows/<flujo>_flow_test.dart
```

Convenciones obligatorias en `integration_test/`:
- **Entorno aislado:** se ejecuta con `--dart-define-from-file=.env.test` (`ENVIRONMENT=test` y un `databaseName` propio). `pumpTestApp` se niega a correr fuera de `ENVIRONMENT=test`.
- **Base de datos de prueba inyectada:** cada `testWidgets` arranca con `pumpTestApp(tester, seed: ...)`, que reinicia la DI, borra la base de prueba, inicializa las dependencias reales con ella, ejecuta los seeders y monta `MyApp` con un router nuevo.
- **`WidgetTester`:** interactuar con `tester.enterText` (comprobando que el texto llegó) y `tapVisible`; verificar primero la base (`database_reader.dart`) y después la pantalla.
- **Esperas:** `pumpUntilFound` / `pumpUntil` mientras haya un spinner indeterminado; `pumpAndSettle` solo tras animaciones finitas (carrusel, entrada de un modal) y siempre antes de interactuar con un modal recién abierto.
- **Keys obligatorias:** los widgets se localizan solo con `enum <Módulo>Keys implements LocalKey` (`find.byKey(AccountKeys.userNameField)`), nunca por texto visible. Prohibido `Key('…')`/`ValueKey('…')` con literales.
- **Ejecución:** `make test-e2e` (móvil conectado o, si no hay, el escritorio); en CI corre sin ventana (`xvfb-run` / emulador `-no-window`). En Android corre por Gradle (`FlutterTestRunner` / `connectedDebugAndroidTest`, reporte JUnit XML en `build/app/outputs/androidTest-results/`); en escritorio e iOS, con `flutter test`. En un Android físico usa siempre `make test-e2e`, no la configuración del IDE.

Reglas completas: [`quality-presentation-criteria-tests.md`](../.docs/quality/quality-presentation-criteria-tests.md). Procedimiento y plantillas: [`.agents/skills/create-use-case-test/SKILL.md`](skills/create-use-case-test/SKILL.md).

---

## 2. 🚨 Manejo Estricto de Errores (`CustomError`)

> [!CRITICAL]
> **PROHIBIDO EL USO DE ERRORES GENÉRICOS:**
> Queda estrictamente prohibido lanzar excepciones genéricas como `throw Exception(...)`, `throw 'string'`, `throw Error()` o crear clases de excepción ad-hoc dispersas sin justificación.

Todo error, fallo de infraestructura o validación de negocio debe modelarse y propagarse mediante la clase canónica `CustomError` ubicada en:
`lib/core/domain/errors/custom_error.dart`

### 2.1. Constructores Factory Disponibles

| Factory | Propósito | Parámetros Requeridos |
|---|---|---|
| `CustomError.badRequest` | Error de validación o payload incorrecto | `payload: List<FormattedErrorResponse>`, `path: String` |
| `CustomError.unauthorized` | Sesión inválida o falta de credenciales | `message: String = "No autorizado"`, `path: String` |
| `CustomError.forbidden` | Permisos insuficientes para la acción | `message: String = "No autorizado"`, `path: String` |
| `CustomError.notFound` | Recurso o registro inexistente | `message: String = "No encontrado"`, `path: String` |
| `CustomError.conflict` | Conflicto de estado (ej. duplicados) | `message: String = "Conflicto"`, `path: String` |
| `CustomError.internalServer` | Error grave no controlado / inesperado | `message: String`, `path: String = "desconocido"` |
| `CustomError.serviceUnavailable` | Fallo de red temporal o servicio caído | `message: String`, `path: String = "desconocido"` |

### 2.2. Reglas al Crear Errores y Validaciones
- Siempre especificar el parámetro `path` indicando la procedencia del error (ej. `'modules.profile.create_user'`, `'database.history.query'`).
- Para validaciones, utilizar `FormattedErrorResponse = ({String message, String path})`.
- **Seguridad en Validaciones de IDs:** En los esquemas de validación de identificadores internos (`userId`, `petId`, etc.), evitar mensajes explícitos que expongan detalles de arquitectura interna o cómo se manipulan los IDs. Utilizar mensajes genéricos y seguros como `'Parámetro inválido'`.
- **El `message` de un `CustomError` lo ve el usuario:** debe explicar qué pasó y qué puede hacer, sin detalles internos (SQL, nombres de tablas o columnas, ids, valores, rutas de archivos). El detalle técnico va solo al `ErrorLogger`, que en debug lo imprime completo y en release no registra nada. Para fallos que no son validaciones, usar `kUserErrorMessages` (`core/domain/errors/user_error_messages.dart`).
- **Registra quien oculta el error original:** quien convierte un error en un mensaje seguro lo registra con `ErrorLogger.record(error, stackTrace, source:, shownMessage:)` (`core/domain/errors/error_logger.dart`, en `sl`). `SqfliteDbClient` registra el `DatabaseException` y lo traduce con `translateDatabaseError`; un mapper registra los datos dañados; `BaseController` registra los errores que no son `CustomError` (los `CustomError` ya se registraron donde se crearon o son errores de negocio). Así nada se registra dos veces. Los datasources no capturan `DatabaseException`.
- **Un solo formato:** `toCustomError` (`core/infrastructure/errors/error_normalizer.dart`) lleva cualquier error a un `CustomError`. Un error desconocido se muestra con `kUserErrorMessages.unexpected`, nunca con `toString()`.
- **Red de seguridad global:** `installGlobalErrorHandler` se instala en `main` antes de `runApp`. Registra los errores del framework y los asíncronos sin capturar, y reemplaza la pantalla roja o gris por `AppErrorFallback` (`shared/widgets/`). Si el arranque falla, `main` muestra `StartupErrorApp` con «Reintentar». Los errores no controlados **no se muestran en un SnackBar**: van solo al log.
- **Guardar antes de mostrar:** un controller actualiza el estado de la pantalla solo después de que el caso de uso guardó con éxito. Si falla, la pantalla conserva el estado anterior y ofrece reintentar; la decisión de reintentar es del usuario (no hay reintentos automáticos).

```dart
// ❌ INCORRECTO
throw Exception('User already exists');
throw 'Error al obtener datos';

// ✅ CORRECTO
throw CustomError.conflict(
  message: 'El usuario con este identificador ya existe',
  path: 'modules.profile.infrastructure.user_repository',
);
```

---

## 3. 🔍 Reglas de Linter y Análisis Estático (`analysis_options.yaml`)

El proyecto cuenta con reglas de análisis muy estrictas que rompen el build si se ignoran:

### 3.1. Tipado Fuerte y Seguridad
- **`strict-casts: true`**, **`strict-inference: true`**, **`strict-raw-types: true`**.
- **`avoid_dynamic_calls: error`**: Prohibido el uso de `dynamic`. Si un dato es de tipo desconocido, utilizar `Unknown` (`Map<String, dynamic>`) u `Object?` con validación explícita.
- **`always_declare_return_types: true` (y error)**: Toda función, método y getter debe tipar explícitamente su retorno (ej. `Future<void>`, `Stream<Activity>`, `int`).

### 3.2. Inmutabilidad y Constructores
- **`prefer_const_constructors: error`** y **`prefer_const_declarations: error`**: Todo widget u objeto inmutable debe usar `const`.
- **`prefer_final_locals: true`** y **`prefer_final_in_for_each: true`**: Prohibido usar `var` para variables reasignables innecesarias. Usar `final` siempre.
- **`prefer_initializing_formals: true`**: Inicializar campos directamente en los parámetros formales del constructor (`this.campo` o `this._campo`).
- **`sort_unnamed_constructors_first: true`**: El constructor principal sin nombre debe ubicarse siempre antes que los constructores nombrados (`.fromJson`, `.create`, etc.).

### 3.3. Estilo, Formato y Estructura
- **`curly_braces_in_flow_control_structures: true` (y error)**: Obligatorio el uso de llaves `{}` en todas las estructuras de control (`if`, `else`, `for`, `while`), incluso si son de una sola línea.
- **`require_trailing_commas: true`**: Toda lista de parámetros, colección o árbol de widgets multilínea **debe terminar con una coma final (`,`)** para forzar el formateo en cascada limpio.
- **`directives_ordering: true`**: Orden estricto en imports (Dart SDK -> Paquetes externos -> Proyecto).
- **`prefer_relative_imports: true`**: Dentro de `lib/`, se deben usar importaciones relativas para mantener la modularidad y cohesión interna.
- **`avoid_classes_with_only_static_members: true` (y error)**: No crear clases utilitarias de puros miembros estáticos. Usar funciones top-level o extensiones según corresponda en Dart.
- **`avoid_print: true`**: Prohibido usar `print()`. Utilizar el sistema de logs configurado.

---

## 4. 📐 Convenciones de Parámetros y Firmas de Métodos

Siguiendo la norma de `quality-criteria.md`:

1. **Parámetro Único (Posicional):**
   - Si una función o método recibe **exactamente un parámetro** que no sea booleano (ej. un DTO de entrada en un Caso de Uso o Datasource), debe ser **posicional**.
   ```dart
   // ✅ Correcto
   Future<void> execute(CreateUserDto dto);
   Future<void> saveProgress(SavePetProgressDto dto);
   ```
2. **Múltiples Parámetros (Nombrados):**
   - Si la función recibe **2 o más parámetros**, deben ser **nombrados con `required`** para prevenir confusiones de orden en los sitios de llamada.
   ```dart
   // ✅ Correcto
   Future<User> updateUser({
     required String id,
     required UserDto data,
   });
   ```
3. **Excepción Estricta para Booleanos (Siempre Nombrados):**
   - Todo parámetro de tipo `bool` debe ser **nombrado**, sin importar si es el único parámetro de la función (`avoid_positional_boolean_parameters: true`).
   ```dart
   // ❌ Incorrecto
   void setEnabled(bool enabled);

   // ✅ Correcto
   void setEnabled({required bool isEnabled});
   ```

---

## 5. 🎯 Principio de Responsabilidad Única (SRP) y Descomposición de Métodos

> [!IMPORTANT]
> **PROHIBIDAS LAS FUNCIONES Y MÉTODOS "MONOLÍTICOS":**
> Toda función o método debe tener una única responsabilidad bien delimitada. En lugar de que un método o función haga un montón de cosas a la vez, se debe descomponer obligatoriamente en métodos o funciones más pequeños y cohesivos con responsabilidad única.

### 5.1. Regla de Descomposición y Métodos Auxiliares
1. **Método Principal como Orquestador:** El método público principal (ej. `createUser`, `saveProgress`, etc.) debe actuar como un orquestador limpio y secuencial de alto nivel, delegando cada sub-tarea, validación o transformación a métodos auxiliares privados.
2. **Validaciones en Métodos Independientes:** Si una operación requiere verificar una o más condiciones de negocio o integridad (ej. si un usuario ya existe, si el correo está duplicado, si hay saldo suficiente o si se alcanzó un límite), cada validación debe aislarse en su propio método privado (ej. `_validateUserExist(dto)`, `_validateEmail(dto)`, `_validateBalance(dto)`).
3. **Escalabilidad y Extensibilidad:** En caso de que se requiera validar otra necesidad en el futuro, nunca se debe saturar el método principal ni añadir bloques de lógica dentro de métodos existentes; simplemente se crea un nuevo método privado para validar dicha necesidad específica y se invoca en el orquestador.

### 5.2. Ejemplo Canónico del Proyecto (`MutationUserLocalDatasource`)
Ubicación: `lib/modules/profile/account/infrastructure/datasources/mutation_local_datasource.dart`

```dart
// ❌ INCORRECTO: Método monolítico haciendo múltiples tareas no relacionadas
@override
Future<AppUuid> createUser({required CreateUserDto dto}) async {
  // Mezclando consulta de validación en línea
  final queryExisting = await _dbClient.query(
    _userTableName,
    conditions: (where: 'name = ?', whereArgs: [dto.name]),
  );

  if (queryExisting.isNotEmpty) {
    throw CustomError.badRequest(
      payload: [
        (message: "There is an user with that name", path: "create user"),
      ],
      path: "MutationUserLocalDatasource",
    );
  }

  // Mezclando mapeo, inserción y manejo de error del insert
  final valuesToInsert = _mapperUser.fromCreateDtoToDb(dto);
  final insertedId = await _dbClient.insert(_userTableName, valuesToInsert);

  if (insertedId == 0) {
    throw CustomError.internalServer(message: "Error al crear el usuario");
  }

  return AppUuid(valuesToInsert[_userIdColumn] as String);
}

// ✅ CORRECTO: Responsabilidad única. createUser orquesta; la validación tiene su propio método dedicado
@override
Future<AppUuid> createUser({required CreateUserDto dto}) async {
  await _validateUserExist(dto);

  final DbValues valuesToInsert = _mapperUser.fromCreateDtoToDb(dto);
  final int insertedId = await _dbClient.insert(
    _userTableName,
    valuesToInsert,
  );

  if (insertedId == 0) {
    throw CustomError.internalServer(message: "Error al crear el usuario");
  }

  return AppUuid(valuesToInsert[_userIdColumn] as String);
}

Future<void> _validateUserExist(CreateUserDto dto) async {
  final queryExisting = await _dbClient.query(
    _userTableName,
    conditions: (where: 'name = ?', whereArgs: [dto.name]),
  );

  if (queryExisting.isNotEmpty) {
    throw CustomError.badRequest(
      payload: [
        (message: "There is an user with that name", path: "create user"),
      ],
      path: "MutationUserLocalDatasource",
    );
  }
}
```

---

## 6. 🏷️ Nomenclatura y Buenas Prácticas de Código

- **Archivos y Directorios:** Estrictamente `snake_case` (ej. `create_user_use_case.dart`, `custom_error.dart`).
- **Clases, Mixins y Enums:** `PascalCase` (ej. `CreateUserUseCase`, `ActivityHistoryScreen`).
- **Repositorios y Datasources:**
  - Las implementaciones de repositorios se nombran como `*RepositoryImpl` (ej. `PetRepositoryImpl`), **no** como locales.
  - Solo los datasources llevan el sufijo `Local` o `Remote` según la procedencia del dato (ej. `PetLocalDatasource`).
- **Variables, Métodos y Constantes:** `lowerCamelCase` (ej. `maxRetries = 3;`, `loadUserData()`). **En Dart las constantes NO van en UPPER_SNAKE_CASE.**
- **Booleanos:** Prefijos afirmativos (`isValid`, `hasPermission`, `isLoading`).
- **Privacidad:** Anteponer guion bajo `_` para variables, clases o métodos privados del archivo.
- **Widgets de Flutter (ver `quality-presentation-criteria.md`):**
  - Extraer widgets en nuevas clases `StatelessWidget` o `StatefulWidget`, nunca en métodos como `Widget _buildRow()`.
  - Aplicar la *Stepdown Rule* (widget público arriba, widgets privados abajo en orden de uso).
  - Límite de 250-300 líneas por archivo: extraer widgets privados a `widgets/` si se supera.
  - Liberar controladores (`dispose()`) en `StatefulWidget` con `super.dispose()` al final.
  - Optimización de `build()`: variables u objetos que no dependan del `BuildContext` deben ir fuera del `build()` como atributos `final`.
  - Usar operadores de colección (`[if (condition) Widget()]`) en vez de ternarios que devuelvan `SizedBox.shrink()`.
  - Usar métodos funcionales (`.map()`, `.where()`, `.fold()`) y operador en cascada (`..`).

---

## 7. 🛡️ Protocolo para Agentes al Modificar el Repositorio

Antes de dar por finalizada cualquier tarea en el código:
1. **Respetar la Arquitectura:** Ubicar cada archivo en el módulo y capa correspondiente (`domain`, `application`, `infrastructure`, `presentation`).
2. **DTOs y Esquemas:** Al definir entradas, modelar la interfaz en `domain/dtos/in/`, la implementación con constructor privado y método factory `.create({rawData, validator})` en `application/dtos/in/`, y el validador `LucidValidator` en `application/validators/schemas/`.
3. **Responsabilidad Única (SRP):** Descomponer cualquier método que realice múltiples acciones en métodos privados pequeños y enfocados (separando validaciones, comprobaciones de existencia o integridad en métodos individuales).
4. **Cumplir con `CustomError`:** Nunca capturar y ocultar errores ni lanzar excepciones genéricas.
5. **Verificar el Formato y Linter:** Comprobar que no se violen las reglas de `analysis_options.yaml` (tipado de retornos, comas finales, sin `dynamic`, imports relativos, constructores sin nombre primero).
6. **Preservar la Documentación:** No alterar comentarios ni documentaciones existentes a menos que el usuario lo solicite.
7. **Tests:** Al crear o modificar un caso de uso, agregar o actualizar sus tests en `test/` (y en `integration_test/` si una pantalla lo dispara) siguiendo la skill `create-use-case-test`, y verificar con `flutter test` (y `make test-e2e` si cambió la UI).
8. **Commits sin coautoría de agentes:** los mensajes de commit no llevan la línea `Co-Authored-By` ni otra atribución a un agente de IA (por ejemplo, `Co-Authored-By: Claude …`), aunque la herramienta del agente la agregue por defecto. Los Pull Requests tampoco llevan esa atribución.
