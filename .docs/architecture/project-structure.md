# 🏗️ Arquitectura y Estructura del Proyecto

Este documento describe la organización de directorios y módulos de la aplicación. El proyecto sigue un enfoque modular, separando las responsabilidades de infraestructura, UI compartida y dominios de negocio específicos.

---

## 📂 Directorios Raíz

La carpeta principal `lib/` se divide lógicamente en áreas clave para soportar la aplicación:

```text
lib/
├── main.dart                       # Punto de entrada y orquestador principal
├── app/                            # 🧩 Ensamblado: el único lugar que conoce todos los módulos
├── core/                           # ⚙️ El "Núcleo" Global (Plomería, sin negocio)
├── shared/                         # 🛠️ UI y utilidades compartidas
├── modules/                        # 🏗️ Macro-Dominios de Negocio
└── dev_tools/                      # 🌱 Herramientas solo de desarrollo (seeders de escenarios)
```

### 🌱 `dev_tools/` (solo desarrollo)

Carga la base de **dev** con escenarios de prueba (`make dev SCENARIO=<id>`). Comandos y escenarios disponibles: [Escenarios de desarrollo](../dev-tools/seed-scenarios.md).

```text
lib/dev_tools/
└── seeders/
    ├── dev_seeder.dart              # runDevSeeder(): solo con ENVIRONMENT=dev y SEED_SCENARIO; borra la base de dev y carga el escenario
    ├── dev_scenario.dart            # DevScenario { id, ticket, description, seed }
    ├── dev_scenarios_registry.dart  # ÚNICA lista de escenarios
    ├── primitives/<módulo>/         # una pieza por entidad (seed_user.dart, seed_pet.dart); solo inserta
    └── scenarios/<módulo>/<feature>/<tema>_scenarios.dart   # espejo de lib/modules/
```

- **IDs** `<tema>.<escenario>` en kebab-case (ej. `pet-progression.max-level`); cada escenario declara su `ticket` y su `description`.
- Todo escenario se registra en `dev_scenarios_registry.dart`; los IDs repetidos o desconocidos detienen el arranque y muestran en el log los disponibles.
- Las primitivas reciben parámetros; los valores de negocio viven en el escenario. **Excepción deliberada:** `dev_tools/` y `test/` pueden importar mappers internos de un módulo para insertar directo en SQLite, sin obligar a que `<módulo>_module.dart` exponga infraestructura interna.
- **Dependencia en un solo sentido:** solo `main.dart` importa `dev_tools/`; `core/`, `shared/` y `modules/` nunca lo importan. Los seeders de `test/helpers/` son independientes.

Fuera de `lib/`, las pruebas replican esta misma organización por feature:

```text
test/                               # 🧪 Casos de uso vía sl + SQLite en memoria (sin UI)
├── helpers/                        # DI de prueba, seeders, lectura de la base y matchers
└── modules/<módulo>/<feature>/
    └── flows/                      # Tests de flujo de casos de uso (<flujo>_flow_test.dart)
integration_test/                   # 📱 Evento de UI → caso de uso → resultado (en dispositivo)
├── app_test.dart                   # Punto de entrada único
├── helpers/                        # Arranque de la app de prueba y esperas
└── modules/<módulo>/<feature>/flows/
```

Reglas: [Criterios de Calidad para Tests](../quality/quality-presentation-criteria-tests.md). Procedimiento: [`.agents/skills/create-use-case-test/SKILL.md`](../../.agents/skills/create-use-case-test/SKILL.md).

---

## 🧩 App (Ensamblado y Orquestación)

Une los módulos: es el **único lugar que importa todos los `*_module.dart`**. No contiene reglas de negocio, ni entidades propias, ni tablas de base de datos; su responsabilidad es:

1. **Cableado:** DI global (`app/di`), navegación (`app/router`) y layout base (`app/layout`).
2. **Composición visual:** pantallas esqueleto que reúnen widgets exportados por varios módulos (p. ej. `app/home/`).
3. **Orquestación multi-módulo:** coordinadores delgados para flujos que cruzan dos o más módulos y requieren secuencia o navegación (p. ej. `app/onboarding/`, que crea el usuario en `profile` y luego adopta la mascota en `pet`, o el cierre de carrera, que recibe el fin de `activity`, invoca a `gamification/rewards` y navega al resumen).

> **Límite sano:** si un coordinador en `app/` empieza a hacer cálculos de negocio o a persistir datos propios, esa lógica pertenece a un módulo.

```text
lib/app/
├── di/                         # Llama a register<Módulo>Module() de cada módulo, conecta avisos simples y la DI de core
├── router/                     # GoRouter: rutas y constantes; las pantallas salen de cada *_module.dart
├── layout/                     # Layout principal y barra inferior
├── onboarding/                 # Flujo de alta: coordina account (profile) + selección inicial (pet)
└── home/                       # Pantalla de inicio: esqueleto con espacios que llenan pet, gamification y profile
```

Cada milestone solo agrega aquí unas pocas líneas (registrar su módulo, su ruta, un widget en un espacio o conectar un flujo), manteniendo triviales los conflictos entre fases.

---

## ⚙️ Core (El "Núcleo" Global)

Contiene lo **indispensable** para que la app funcione y **nada de negocio**: configuración, infraestructura base y la base de la capa de presentación (controller base, traducciones). No importa ningún módulo. Si se quita un archivo de `core`, la app deja de arrancar.

```text
lib/core/
├── di/                         # Instancia del Service Locator (sl, get_it)
├── domain/
│   ├── errors/                 # CustomError y sus tipos
│   ├── types/                  # Tipos base (p. ej. AppUuid)
│   └── use_cases/              # Contrato base de los casos de uso
├── infrastructure/
│   ├── adapters/               # Reloj (GetCurrentTime), UUID, logger, validador
│   ├── config/                 # Variables de entorno (AppEnvs)
│   └── database/
│       ├── config/             # Conexión SQLite
│       ├── interfaces/         # LocalDbClient, DatabaseMigration
│       ├── migrations/         # MigrationRunner, tabla schema_migrations y una carpeta por módulo con sus migraciones (<módulo>/create_<tabla>_table_migration.dart)
│       └── di/                 # Registro de la conexión en sl
└── presentation/
    ├── controllers/            # BaseController (State Middleware)
    └── l10n/                   # Traducciones
```

---

## 🛠️ Shared (UI y utilidades compartidas)

Elementos transversales **no indispensables** y **sin lógica de negocio**: mejoran o unifican la UI, pero la app funciona sin ellos (p. ej. una ventana modal es solo visual; un router o un layout no, por eso van en `app/`). No importa ningún módulo.

```text
lib/shared/
├── constants/                  # Cadenas estáticas, rutas de assets
├── theme/                      # Paleta de colores, tipografías (AppTheme)
├── utils/                      # Formateadores (p. ej. duraciones), helpers matemáticos
└── widgets/                    # Componentes UI reutilizables (WindowModal, botones, tarjetas base)
```

---

## 🏗️ Módulos de Negocio

Cada módulo corresponde a una **épica** de los requerimientos ([`.docs/tracknner/`](../tracknner/)) y se divide en **features**. Cada feature tiene sus capas `domain/`, `application/`, `infrastructure/`, `presentation/` y `di/`. Las features marcadas **MVP** son las de la tabla «Requerimientos para el MVP»; el resto se crea cuando llegue su milestone.

### 👤 `profile` (módulo compartido)

**Responsabilidad:** el jugador y su billetera. Es el **único módulo que los demás pueden importar** (siempre por `profile_module.dart`), y **él no importa ningún otro módulo**. Como todos dependen de él, se mantiene pequeño y estable: solo contiene lo del jugador, y lo nuevo se agrega a su API sin cambiar lo que ya existe.

| Feature | Alcance | REQ / HU |
|---|---|---|
| `account` | Crear usuario y comprobar si existe; campo de nombre del alta (la pantalla de alta la coordina `app/onboarding/`) | — · **MVP** |
| `wallet` | Saldo de monedas; sumar y descontar de forma atómica; widget del saldo para el inicio | REQ-2.4, 3.3 · **MVP** |

### 🏃 `activity` (Épica 1: Motor de Actividad Física)

**Responsabilidad:** registrar el esfuerzo físico. Es «ciego» al juego: no conoce monedas, misiones ni mascota. Al finalizar una carrera guarda la sesión y notifica a `app/` mediante el callback de UI `onRunFinished` (con los datos de la sesión) para que `app/` coordine el cierre.

| Feature | Alcance | REQ / HU |
|---|---|---|
| `tracking` | Iniciar, pausar, reanudar y finalizar; cronómetro; sesión activa persistida; guardado de la sesión finalizada; pantalla de sesión activa (con espacio `extraCards` para tarjetas de otros módulos y callback `onRunFinished` hacia `app/`) | HU 1.1 · REQ-1.1, 1.2, 1.6 · **MVP** |
| `history` | Lista de sesiones (más reciente arriba) y detalle | HU 1.4 · REQ-1.8 · **MVP** |
| `metrics` | GPS, distancia, ritmo (`min/km`) y mapa de la ruta | HU 1.2 · REQ-1.3, 1.4, 1.5 |
| `sync` | Sincronización con la nube | HU 1.3 · REQ-1.7 |

### 🎯 `gamification` (Épica 2: Gamificación y Misiones)

**Responsabilidad:** convertir el ejercicio en objetivos y recompensas. Nunca importa `activity`. Expone la validación de misiones, el cálculo de monedas, la pantalla de resumen post-carrera y las tarjetas de misión y racha, que `app/` coordina y coloca en el inicio y en la sesión activa.

| Feature | Alcance | REQ / HU |
|---|---|---|
| `missions` | `MissionFactory` (tipo y dificultad), validación por tipo (Strategy), misión del día por fecha local y su tarjeta | HU 2.1 · REQ-2.1, 2.2, 2.3 · **MVP** |
| `rewards` | Expone el caso de uso de cierre de carrera (valida la misión, calcula monedas con multiplicadores y tope diario de [`economy-work.md`](../economy-work.md), y acredita en `wallet`) y la pantalla de resumen post-carrera que `app/` muestra al coordinar el cierre | HU 2.2 · REQ-2.4 · **MVP** |
| `streaks` | Días consecutivos, multiplicador y cofres por hito, y su tarjeta | HU 2.3 · REQ-2.5, 2.6 |
| `notifications` | Recordatorio local si la misión sigue pendiente | HU 2.4 · REQ-2.7 |

### 🐾 `pet` (Épica 3: Economía Virtual y Mascotas)

**Responsabilidad:** la mascota virtual y el gasto de monedas. Exporta los widgets del avatar y la barra de XP, que `app/home` coloca en el inicio (HU 3.1).

| Feature | Alcance | REQ / HU |
|---|---|---|
| `pet_core` | Estado, progresión, evolución, acción básica «Alimentar» (MVP: gasta monedas y suma XP), avatar y barra de XP | HU 3.1, 3.3 · REQ-3.1, 3.5, 3.6 · **MVP** |
| `store` | Catálogo y compra atómica (cuando entre la tienda, la alimentación con ítems se separa aquí o en `inventory`) | HU 3.2 · REQ-3.2, 3.3 |
| `inventory` | Ítems comprados sin usar y consumo sobre la mascota | REQ-3.4, 3.5 |
| `wardrobe` | Equipar y desequipar accesorios | HU 3.4 · REQ-3.7 |

### 💰 `monetization` (Épica 4: Monetización y Premium)

| Feature | Alcance | REQ / HU |
|---|---|---|
| `coin_packs` | Paquetes de monedas con pasarela nativa | HU 4.1 · REQ-4.1, 4.2 |
| `ads` | Anuncios recompensados y su multiplicador | HU 4.2 · REQ-4.3, 4.4 |
| `subscription` | Estado Premium y supresión de publicidad | HU 4.3 · REQ-4.5, 4.7 |
| `advanced_analytics` | Analíticas exclusivas Premium | HU 4.3 · REQ-4.6 |

### 🐕 `pack` (Épica 5: Compañeros Reales y Vínculo de Manada)

| Feature | Alcance | REQ / HU |
|---|---|---|
| `real_pets` | Perfiles de mascotas reales | HU 5.1 · REQ-5.1 |
| `duo_session` | Selección de acompañantes al iniciar la carrera | HU 5.2 · REQ-5.2 |
| `pet_health` | Estadísticas y metas semanales por mascota real | HU 5.3 · REQ-5.3 |
| `bond` | Mensajes de sinergia y cosméticos de «Vínculo» | HU 5.4 · REQ-5.4 |

---

## 🔒 Reglas de Dependencia

```text
app/ ──► modules/* (por *_module.dart) ──► profile ──► core/, shared/
                                     └──────────────► core/, shared/
core/, shared/ ──► (ningún módulo)
```

### Entre módulos

1. **Un módulo de negocio solo importa `core/`, `shared/` y `profile`** (este último por `profile_module.dart`).
2. **`profile` es compartido:** los demás lo importan, pero **él no importa ningún otro módulo**.
3. **Un módulo de negocio nunca importa otro módulo de negocio.**
4. **Comunicación entre módulos (dos mecanismos, según el caso):**
   * **Reacción silenciosa de datos (callback en `app/di`):** cuando un módulo solo debe avisar a otro que algo ocurrió sin coordinar pantallas ni navegación, declara en su API pública un `typedef` con tipos de `core` o Dart (p. ej. `typedef OnMissionCompleted = Future<void> Function(AppUuid userId);` para reprogramar o cancelar un recordatorio local), lo recibe en su `register<Módulo>Module()`, y `app/di` lo conecta con la función del módulo receptor.
   * **Flujo secuencial o con navegación (coordinador en `app/`):** cuando una acción de usuario involucra validar entradas de dos módulos, encadenar llamadas en orden o navegar a una pantalla de otro módulo (p. ej. alta con mascota en `app/onboarding/` o cierre de carrera `activity` → `gamification/rewards` + resumen), se coordina en un controlador ligero dentro de `app/`. Así se evita guardar estado oculto en memoria o encadenar callbacks artificiales.
5. **Pantallas con contenido de varios módulos (composición):** la pantalla declara espacios para widgets (p. ej. `ActiveSessionScreen(extraCards: [...])`) y `app/` los rellena con widgets exportados por otros módulos. La pantalla no sabe de dónde vienen.
6. **`<módulo>_module.dart` es la API pública:** exporta lo que otros pueden usar y define `register<Módulo>Module()`, que registra sus features en `sl` (sus `init*Di` no se exportan). `app/` y los otros módulos solo importan de ahí; nadie importa archivos internos de otro módulo. **Única excepción:** `lib/dev_tools/` y `test/` pueden importar mappers internos para sembrar la base de datos de prueba sin contaminar la API pública del módulo.

### Entre features del mismo módulo

7. **Una feature puede importar a otra, pero se evita lo más posible.** Cuando haga falta, lo hace por su `di/` o los contratos de su `domain/`, nunca por archivos de `infrastructure/` o `presentation/`.
8. **Sin dependencias circulares:** si `rewards` importa `missions`, `missions` no importa `rewards`. Si las dos necesitan lo mismo, eso baja a una feature más básica del módulo o pasa a ser un aviso (regla 4).

### Base de datos

9. **Todas las tablas y migraciones viven en `core/infrastructure/database/migrations/`**, en una carpeta por módulo dueño (`<módulo>/create_<tabla>_table_migration.dart`). Así el esquema completo y sus relaciones se revisan en un solo lugar; agregar una tabla es un archivo nuevo más una línea en `database_di.dart`.
10. **Migraciones con id propio:** se nombran `<módulo>.<feature>.<nnn>` (p. ej. `activity.tracking.001`) y se registran en la tabla `schema_migrations`, en lugar de usar el número de versión único de `sqflite`. Así dos milestones en paralelo no chocan por la versión.
    - `<módulo>` y `<feature>` son la carpeta de `lib/modules/` donde vive el código que usa la tabla (p. ej. el catálogo de comida vive en `pet_core`, así que su migración es `pet.pet_core.002`, no `pet.pet_food.001`). Un nombre de tabla o de tema no es una feature.
    - Cada feature numera sus migraciones `001`, `002`… en el orden de `appMigrations()` (`database_di.dart`), y el archivo va en la carpeta de su módulo.
    - Un id publicado no cambia ni se reutiliza, y una migración publicada no se edita: los cambios van en una migración nueva.
    - Lo vigila `test/architecture/migration_rules_test.dart`.

### Reglas duras vs. reglas blandas

| Reglas duras (vigiladas por `dependency_rules_test.dart`) | Reglas blandas (criterio pragmático por ticket) |
|---|---|
| `core/` y `shared/` nunca importan módulos | Qué subcarpetas crear dentro de una feature (solo las necesarias) |
| `profile` no importa ningún otro módulo de negocio | Cuándo dividir un caso de uso en una nueva feature del mismo módulo |
| Ningún módulo de negocio importa a otro módulo de negocio | Elegir entre callback en `app/di` o coordinador en `app/` según si hay UI/navegación |
| `app/` y los módulos solo importan `*_module.dart` (nunca archivos internos) | Cuándo usar *slots* (`extraCards`) vs. componer la pantalla en `app/` |
| Sin ciclos entre módulos ni entre features de un mismo módulo | Acceso directo de `dev_tools/` y `test/` a mappers internos |

## 🚀 Módulos, Milestones y Fases

Cada milestone de GitHub corresponde a una **macro funcionalidad** y tiene su rama `phase/<n>-<nombre>`, de la que salen las ramas de sus tickets. La estructura busca que, durante una fase, el desarrollo se concentre en **un solo módulo de negocio** (y cualquiera de sus features), sin saltar entre carpetas de otros módulos. Así varios milestones avanzan en paralelo sin choques.

- Cualquier fase puede editar `core/`, `shared/`, `dev_tools/` y la configuración del repositorio (`.github/`, `Makefile`, documentación), p. ej. agregar un widget genérico o una migración en `core/infrastructure/database/migrations/<módulo>/`.
- En `app/`, una fase solo conecta su módulo: registrarlo en la DI, agregar su ruta o colocar sus widgets en un espacio.
- El coordinador en `app/` de un flujo que cruza módulos (p. ej. el cierre de carrera `activity` → `gamification`) lo escribe el milestone que completa el flujo, cuando ya existe la API pública de los módulos que usa. Así queda claro de quién es y no bloquea a los milestones en paralelo.
- Si dos milestones trabajan el **mismo módulo** a la vez, cada uno lo hace en su propia feature; solo comparten `<módulo>_module.dart` (líneas de `export`).
- Si una fase necesita cambiar **otro módulo de negocio**, es señal de que falta un aviso, un coordinador en `app/`, un espacio de composición o una función en `profile`.

---

## 🌳 Árbol Completo del Proyecto

Estructura objetivo (MVP y siguientes milestones):

```text
lib/
├── main.dart                                 # arranque: entorno, base de datos, DI y runApp
│
├── app/                                      # 🧩 Ensamblado: el único lugar que conoce todos los módulos
│   ├── di/                                   # llama a register<Módulo>Module() de cada módulo, conecta avisos simples y la DI de core
│   ├── router/                               # GoRouter: rutas y constantes de rutas; pantallas desde cada *_module.dart
│   ├── layout/                               # layout principal y barra inferior
│   ├── onboarding/                           # flujo de alta: coordina account (profile) + selección de mascota (pet)
│   └── home/                                 # pantalla de inicio: esqueleto con espacios que llenan pet, gamification y profile
│
├── core/                                     # ⚙️ Infraestructura base, sin nada de negocio
│   ├── di/                                   # instancia de sl (get_it)
│   ├── domain/
│   │   ├── errors/                           # CustomError y sus tipos
│   │   ├── types/                            # tipos base (AppUuid, UnknownType)
│   │   └── use_cases/                        # contrato base de los casos de uso
│   ├── infrastructure/
│   │   ├── adapters/                         # reloj, UUID, logger, validador
│   │   ├── config/                           # variables de entorno (AppEnvs)
│   │   └── database/
│   │       ├── config/                       # conexión SQLite
│   │       ├── interfaces/                   # LocalDbClient, DatabaseMigration
│   │       ├── migrations/                   # ejecutor, schema_migrations y <módulo>/ con las migraciones de ese módulo
│   │       └── di/                           # registro de la conexión en sl
│   └── presentation/
│       ├── controllers/                      # BaseController (ChangeNotifier)
│       └── l10n/                             # traducciones
│
├── shared/                                   # 🛠️ UI y utilidades genéricas, sin lógica de negocio
│   ├── constants/                            # cadenas estáticas y rutas de assets
│   ├── theme/                                # colores y tipografías (AppTheme)
│   ├── utils/                                # formateadores y helpers (p. ej. formatear duraciones)
│   └── widgets/                              # componentes reutilizables (WindowModal, botones, tarjetas base)
│
├── dev_tools/                                # 🌱 Solo desarrollo; solo main.dart lo importa
│   └── seeders/
│       ├── primitives/<módulo>/              # una pieza por entidad; puede importar mappers internos (excepción de la regla 6)
│       └── scenarios/<módulo>/<feature>/     # escenarios de prueba, espejo de modules/
│
└── modules/                                  # 🏗️ Un módulo por épica
    │
    ├── profile/                              # 👤 Compartido: lo importan todos, él no importa a nadie
    │   ├── account/                          # crear usuario y comprobar si existe; campo de nombre del alta
    │   ├── wallet/                           # saldo de monedas: sumar y descontar de forma atómica; widget del saldo
    │   └── profile_module.dart               # 🚪 API pública
    │
    ├── activity/                             # 🏃 Épica 1: registro del esfuerzo físico
    │   ├── tracking/                         # iniciar, pausar, reanudar y finalizar; cronómetro; pantalla de sesión activa
    │   ├── history/                          # lista de carreras y detalle
    │   ├── metrics/                          # (post-MVP) GPS, distancia, ritmo y mapa
    │   ├── sync/                             # (post-MVP) sincronización con la nube
    │   └── activity_module.dart
    │
    ├── gamification/                         # 🎯 Épica 2: objetivos y recompensas
    │   ├── missions/                         # misión del día, validación por tipo; tarjeta de misión
    │   ├── rewards/                          # cierre de carrera: valida la misión, calcula y acredita monedas; pantalla de resumen post-carrera
    │   ├── streaks/                          # días consecutivos e hitos; tarjeta de racha
    │   ├── notifications/                    # (post-MVP) recordatorio si la misión sigue pendiente
    │   └── gamification_module.dart
    │
    ├── pet/                                  # 🐾 Épica 3: mascota virtual y gasto de monedas
    │   ├── pet_core/                         # estado, XP, nivel, evolución y «Alimentar» (MVP); widgets de avatar y barra de XP
    │   ├── store/                            # (post-MVP) catálogo y compra
    │   ├── inventory/                        # (post-MVP) ítems sin usar
    │   ├── wardrobe/                         # (post-MVP) accesorios
    │   └── pet_module.dart
    │
    ├── monetization/                         # 💰 Épica 4 (post-MVP): coin_packs, ads, subscription, advanced_analytics
    └── pack/                                 # 🐕 Épica 5 (post-MVP): real_pets, duo_session, pet_health, bond
```

Cada feature sigue la misma plantilla de capas:

```text
<feature>/
├── domain/
│   ├── entities/                             # entidades del negocio
│   ├── services/                             # reglas puras (funciones de nivel superior)
│   ├── datasources/  repositories/           # contratos (interfaces)
│   └── mappers/  dtos/  constants/           # contratos de mapeo, DTOs y valores del negocio
├── application/
│   ├── use_cases/                            # casos de uso
│   └── dtos/  validators/                    # entrada y su validación
├── infrastructure/
│   └── datasources/  repositories/  mappers/ # implementaciones
├── presentation/
│   ├── controllers/                          # BaseController de la feature
│   ├── screens/  widgets/                    # pantallas y widgets (incluidos los que se exportan a otros módulos)
│   └── constants/                            # textos y keys de la feature
└── di/                                       # registro de la feature en sl
```

> **Capas bajo demanda:** la plantilla muestra las carpetas disponibles, **no obliga a crearlas vacías**. Por ejemplo, una feature sin pantallas omite `presentation/`, y una que solo tiene reglas puras puede no tener `infrastructure/`. Solo se separa una nueva feature dentro de un módulo cuando su tamaño o su propia tabla lo justifiquen.

---

## 🧠 Principios Arquitectónicos y Reglas de Flujo (Guía Práctica)

Para mantener la aplicación escalable y que el código sea predecible, todo el equipo debe respetar cómo viaja la información. Dado que Tracknner es temporalmente una app "Offline-First" (nuestra base de datos local SQLite actúa como nuestro propio servidor), **debemos separar las validaciones en 3 niveles estrictos.** 

Si no sabes dónde escribir una validación, utiliza esta guía:

### Nivel 1: Validaciones de Estructura y Formato (Capa de DTOs)
* **¿Quién es el responsable?** Los DTOs (Data Transfer Objects) y sus Validadores.
* **¿Qué se valida aquí?** La forma cruda de los datos. 
  * ¿El texto está vacío?
  * ¿El nombre tiene menos de 3 caracteres?
  * ¿El correo tiene un arroba (`@`)?
  * ¿El dato recibido es un número válido?
* **Regla estricta:** Estas validaciones ocurren en la frontera, justo antes de que el dato ingrese al Caso de Uso. Si el dato tiene mala forma, se rechaza inmediatamente.

### Nivel 2: Validaciones de Reglas de Negocio Centrales (Capa de Casos de Uso / Dominio)
* **¿Quién es el responsable?** Los Casos de Uso (Capa de Aplicación) o las Entidades/Servicios (Capa de Dominio).
* **¿Qué se valida aquí?** El comportamiento, algoritmos y reglas del "juego" o la aplicación en sí.
  * Cálculos matemáticos (ej. algoritmo para subir de nivel a la mascota según la experiencia).
  * Lógica transaccional de la app (ej. verificar si el usuario tiene suficientes `virtualCoins` antes de permitirle comprar un ítem en la tienda).
  * Mapeo de roles o permisos internos del usuario.
* **Reglas que necesitan datos guardados** (ej. sumar XP al nivel actual de la mascota): el cálculo se escribe como **funciones puras de nivel superior** en `domain/services/` (ej. `progression_rules.dart`), sin inyección. El `LocalDatasource`, que simula el backend, lee los datos, **importa y aplica** la función y guarda el resultado. Un futuro `RemoteDatasource` no la usa: el backend calcula y devuelve el resultado. Así el contrato del datasource, el repositorio, el caso de uso y la DI no cambian al migrar, y la presentación puede reutilizar la misma función (ej. `requiredExperienceFor` para la barra de progreso).
* **⛔ REGLA DE ORO:** Un Caso de Uso **NUNCA** debe consultar a la base de datos (a través de un `QueryRepository`) para verificar si un registro ya existe (como comprobar nombres duplicados) antes de guardarlo. Esa NO es una regla del negocio móvil, es una restricción de la base de datos.

### Nivel 3: Validaciones de Integridad de Datos (Capa de Infraestructura / Datasource)
* **¿Quién es el responsable?** El Datasource (Nuestra capa de Infraestructura que simula ser el Backend).
* **¿Qué se valida aquí?** Restricciones de CRUD y conflictos con datos existentes en la base de datos.
  * ¿El nombre de usuario que intento registrar ya está ocupado por otro?
  * ¿El ID de la mascota que intento actualizar realmente existe en la base de datos?
* **Mecanismo:** El Datasource es el guardián de los datos. Antes de hacer un `insert` o `update`, el Datasource hace un `query` rápido de verificación (o confía en las restricciones `UNIQUE` de SQLite). Si detecta un conflicto, detiene la operación y lanza un error (`CustomError.badRequest`), el cual viaja de regreso hasta la UI.

> **💡 ¿Por qué dividimos esto de forma tan estricta? (El Principio Abierto/Cerrado)**
> Imagina que el día de mañana Tracknner conecta un Backend real con una API en la nube. 
> Gracias a esta separación, nuestro Backend se encargará de las validaciones del **Nivel 3** (devolverá un error HTTP 400 si el nombre ya existe). Nosotros solo tendremos que crear un nuevo `ApiDatasource` en la capa de Infraestructura. **Los Casos de Uso (Nivel 2) y los DTOs (Nivel 1) no sufrirán ni una sola modificación.**