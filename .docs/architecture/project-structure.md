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
- Las primitivas reciben parámetros; los valores de negocio viven en el escenario. Insertan directo en la base usando solo la API pública de cada módulo (`<módulo>_module.dart`), nunca sus archivos internos.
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

## 🧩 App (Ensamblado)

Une los módulos: es el **único lugar que importa todos los `*_module.dart`**. No contiene reglas de negocio, ni casos de uso, ni tablas: solo el cableado de la DI y la capa de presentación que reúne pantallas de varios módulos. Si algo de `app/` necesita lógica, esa lógica pertenece a un módulo, que la expone por su API pública.

```text
lib/app/
├── di/                         # 🔜 Llama a XModule.register() de cada módulo y a la DI de core
├── router/                     # 🔜 GoRouter: rutas y sus constantes; las pantallas salen de cada *_module.dart
├── layout/                     # 🔜 Layout principal y barra inferior (salen de shared/)
└── home/                       # 🔜 Pantalla de inicio: esqueleto con espacios que llenan pet, gamification y profile
```

Cada milestone solo agrega aquí una o dos líneas (registrar su módulo, su ruta o un widget en un espacio), así que los conflictos entre fases son triviales.

---

## ⚙️ Core (El "Núcleo" Global)

Contiene lo **indispensable** para que la app funcione y **nada de negocio**: configuración, infraestructura base y la base de la capa de presentación (controller base, traducciones). No importa ningún módulo. Si se quita un archivo de `core`, la app deja de arrancar.

```text
lib/core/
├── di/                         # Instancia del Service Locator (sl, get_it)
├── domain/
│   ├── errors/                 # CustomError y sus tipos
│   ├── types/                  # Tipos base (p. ej. AppUuid)
│   ├── use_cases/              # Contrato base de los casos de uso
│   └── events/                 # 🔜 EventBus y contratos de eventos entre módulos (RunFinished…)
├── infrastructure/
│   ├── adapters/               # Reloj (GetCurrentTime), UUID, logger, validador
│   ├── config/                 # Variables de entorno (AppEnvs)
│   └── database/
│       ├── config/             # Conexión SQLite
│       ├── interfaces/         # LocalDbClient, DatabaseModel
│       ├── migrations/         # 🔜 Ejecutor de migraciones y tabla schema_migrations (sin tablas de negocio)
│       └── di/                 # Registro de la conexión en sl
└── presentation/
    ├── controllers/            # BaseController (State Middleware)
    └── l10n/                   # Traducciones
```

> 🔜 = definido en esta arquitectura, pendiente de implementar.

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
| `account` | Crear usuario y comprobar si existe; pantalla de alta | — · **MVP** |
| `wallet` | Saldo de monedas; sumar y descontar de forma atómica; widget del saldo para el inicio | REQ-2.4, 3.3 · **MVP** |

### 🏃 `activity` (Épica 1: Motor de Actividad Física)

**Responsabilidad:** registrar el esfuerzo físico. Es «ciego» al juego: no conoce monedas, misiones ni mascota. Al finalizar una carrera emite `RunFinished`.

| Feature | Alcance | REQ / HU |
|---|---|---|
| `tracking` | Iniciar, pausar, reanudar y finalizar; cronómetro; sesión activa persistida; guardado de la sesión finalizada; pantalla de sesión activa (con espacio `extraCards` para tarjetas de otros módulos) | HU 1.1 · REQ-1.1, 1.2, 1.6 · **MVP** |
| `history` | Lista de sesiones (más reciente arriba) y detalle | HU 1.4 · REQ-1.8 · **MVP** |
| `metrics` | GPS, distancia, ritmo (`min/km`) y mapa de la ruta | HU 1.2 · REQ-1.3, 1.4, 1.5 |
| `sync` | Sincronización con la nube | HU 1.3 · REQ-1.7 |

### 🎯 `gamification` (Épica 2: Gamificación y Misiones)

**Responsabilidad:** convertir el ejercicio en objetivos y recompensas. Escucha `RunFinished`; nunca importa `activity`. Exporta las tarjetas de misión y racha, que `app/` coloca en el inicio y en la sesión activa.

| Feature | Alcance | REQ / HU |
|---|---|---|
| `missions` | `MissionFactory` (tipo y dificultad), validación por tipo (Strategy), misión del día por fecha local y su tarjeta | HU 2.1 · REQ-2.1, 2.2, 2.3 · **MVP** |
| `rewards` | Escucha `RunFinished`, valida la misión, calcula monedas (multiplicadores y tope diario de [`economy-work.md`](../economy-work.md)), acredita en `wallet` y muestra el resumen post-carrera | HU 2.2 · REQ-2.4 · **MVP** |
| `streaks` | Días consecutivos, multiplicador y cofres por hito, y su tarjeta | HU 2.3 · REQ-2.5, 2.6 |
| `notifications` | Recordatorio local si la misión sigue pendiente | HU 2.4 · REQ-2.7 |

### 🐾 `pet` (Épica 3: Economía Virtual y Mascotas)

**Responsabilidad:** la mascota virtual y el gasto de monedas. Exporta los widgets del avatar y la barra de XP, que `app/home` coloca en el inicio (HU 3.1).

| Feature | Alcance | REQ / HU |
|---|---|---|
| `pet_core` | Estado, progresión y evolución; widgets del avatar y la barra de XP | HU 3.1 · REQ-3.1, 3.6 · **MVP** |
| `feeding` | Botón «Alimentar»: gasta monedas y suma XP (sin inventario) | HU 3.3 · REQ-3.5 · **MVP** |
| `store` | Catálogo y compra atómica | HU 3.2 · REQ-3.2, 3.3 |
| `inventory` | Ítems comprados sin usar | REQ-3.4 |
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
4. **Comunicación por eventos:** el contrato del evento vive en `core/domain/events/`; un módulo lo emite y otro lo escucha sin conocerse. Ejemplo: `activity` emite `RunFinished` → `gamification` lo escucha, valida la misión, acredita las monedas mediante `profile/wallet` y emite `RewardGranted` → `activity` guarda las monedas ganadas en la sesión.
5. **Pantallas con contenido de varios módulos (composición):** la pantalla declara espacios para widgets (p. ej. `ActiveSessionScreen(extraCards: [...])`) y `app/` los rellena con widgets exportados por otros módulos. La pantalla no sabe de dónde vienen.
6. **`<módulo>_module.dart` es la API pública:** `app/`, `dev_tools/` y los otros módulos solo importan de ahí; nadie importa archivos internos de otro módulo.

### Entre features del mismo módulo

7. **Una feature puede importar a otra, pero se evita lo más posible.** Cuando haga falta, lo hace por su `di/` o los contratos de su `domain/`, nunca por archivos de `infrastructure/` o `presentation/`.
8. **Sin dependencias circulares:** si `rewards` importa `missions`, `missions` no importa `rewards`. Si las dos necesitan lo mismo, eso baja a una feature más básica del módulo o pasa a ser un evento.

### Base de datos

9. **Cada feature es dueña de sus tablas y migraciones** (`<feature>/infrastructure/database/`); `core/` solo tiene la conexión y el ejecutor de migraciones.
10. **Migraciones con id propio:** se nombran `<módulo>.<feature>.<nnn>` (p. ej. `pet.feeding.001`) y se registran en la tabla `schema_migrations`, en lugar de usar el número de versión único de `sqflite`. Así dos milestones en paralelo no chocan por la versión.

## 🚀 Módulos, Milestones y Fases

Cada milestone de GitHub corresponde a una **macro funcionalidad** y tiene su rama `phase/<n>-<nombre>`, de la que salen las ramas de sus tickets. La estructura busca que, durante una fase, el desarrollo se concentre en **un solo módulo de negocio** (y cualquiera de sus features), sin saltar entre carpetas de otros módulos. Así varios milestones avanzan en paralelo sin choques.

- Cualquier fase puede editar `core/`, `shared/`, `dev_tools/` y la configuración del repositorio (`.github/`, `Makefile`, documentación), p. ej. agregar un evento o un widget genérico.
- En `app/`, una fase solo conecta su módulo: registrarlo en la DI, agregar su ruta o colocar sus widgets en un espacio.
- Si dos milestones trabajan el **mismo módulo** a la vez, cada uno lo hace en su propia feature; solo comparten `<módulo>_module.dart` (líneas de `export`).
- Si una fase necesita cambiar **otro módulo de negocio**, es señal de que falta un evento, un espacio de composición o una función en `profile`.

---

## 🌳 Árbol Completo del Proyecto

Estructura objetivo (MVP y siguientes milestones):

```text
lib/
├── main.dart                                 # arranque: entorno, base de datos, DI y runApp
│
├── app/                                      # 🧩 Ensamblado: el único lugar que conoce todos los módulos
│   ├── di/                                   # llama a XModule.register() de cada módulo y a la DI de core
│   ├── router/                               # GoRouter: rutas y constantes de rutas; pantallas desde cada *_module.dart
│   ├── layout/                               # layout principal y barra inferior
│   └── home/                                 # pantalla de inicio: esqueleto con espacios que llenan pet, gamification y profile
│
├── core/                                     # ⚙️ Infraestructura base, sin nada de negocio
│   ├── di/                                   # instancia de sl (get_it)
│   ├── domain/
│   │   ├── errors/                           # CustomError y sus tipos
│   │   ├── types/                            # tipos base (AppUuid, UnknownType)
│   │   ├── use_cases/                        # contrato base de los casos de uso
│   │   └── events/                           # EventBus y contratos de eventos entre módulos (RunFinished…)
│   ├── infrastructure/
│   │   ├── adapters/                         # reloj, UUID, logger, validador
│   │   ├── config/                           # variables de entorno (AppEnvs)
│   │   └── database/
│   │       ├── config/                       # conexión SQLite
│   │       ├── interfaces/                   # LocalDbClient, DatabaseModel
│   │       ├── migrations/                   # ejecutor de migraciones y tabla schema_migrations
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
│       ├── primitives/<módulo>/              # una pieza por entidad; usa la API pública del módulo
│       └── scenarios/<módulo>/<feature>/     # escenarios de prueba, espejo de modules/
│
└── modules/                                  # 🏗️ Un módulo por épica
    │
    ├── profile/                              # 👤 Compartido: lo importan todos, él no importa a nadie
    │   ├── account/                          # crear usuario y comprobar si existe; pantalla de alta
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
    │   ├── rewards/                          # escucha RunFinished, calcula y acredita monedas; resumen post-carrera
    │   ├── streaks/                          # días consecutivos e hitos; tarjeta de racha
    │   ├── notifications/                    # (post-MVP) recordatorio si la misión sigue pendiente
    │   └── gamification_module.dart
    │
    ├── pet/                                  # 🐾 Épica 3: mascota virtual y gasto de monedas
    │   ├── pet_core/                         # estado, XP, nivel y evolución; widgets del avatar y la barra de XP
    │   ├── feeding/                          # botón «Alimentar»: gasta monedas y suma XP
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
│   ├── database/                             # modelos de tabla y migraciones de la feature
│   └── datasources/  repositories/  mappers/ # implementaciones
├── presentation/
│   ├── controllers/                          # BaseController de la feature
│   ├── screens/  widgets/                    # pantallas y widgets (incluidos los que se exportan a otros módulos)
│   └── constants/                            # textos y keys de la feature
└── di/                                       # registro de la feature en sl
```

> **Estado actual vs. objetivo:** hoy existen `profile` (sin dividir en features, con widgets de mascota y misión, e importando `game_engine`), `activity/tracking`, `game_engine/missions` y `game_engine/pet_core` (que también contiene la billetera). El router y la DI de la app están en `core/`, el layout y el dashboard en `shared/`, y los modelos de tablas en `core/infrastructure/database/models/`. La migración a esta estructura (crear `app/`, dividir `profile` en `account` y `wallet`, separar `game_engine` en `gamification` y `pet`, mover las tablas a sus features con migraciones por id, y crear el `EventBus`) es un milestone propio, sin cambios de comportamiento.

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