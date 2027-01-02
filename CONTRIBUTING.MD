# Guía de Contribución 🚀

¡Gracias por contribuir a este proyecto! Este documento describe las convenciones, arquitectura y flujos de trabajo que seguimos para mantener un desarrollo organizado, ágil y de alta calidad técnica en nuestra aplicación móvil multiplataforma.

Para ayudarnos a mantener el código impecable y altamente estandarizado, **te invitamos a leer detenidamente** nuestros documentos principales de estilo y arquitectura antes de escribir tu primera línea de código. ¡Son tu mejor guía para evitar rechazos en los PRs!
👉 [Criterios de Calidad de Código](.docs/quality/quality-criteria.md)
👉 [Criterios de Calidad para la Capa de Presentación (UI & Widgets)](.docs/quality/quality-presentation-criteria.md)
👉 [Criterios de Calidad para Tests (`test/` & `integration_test/`)](.docs/quality/quality-presentation-criteria-tests.md)
👉 [Estructura de Arquitectura Limpia](.docs/architecture/project-structure.md)
👉 [Diseño de Economía y Progresión](.docs/economy-work.md): reglas de negocio de monedas, XP, niveles, precios y recompensas. Es la fuente de verdad antes de tocar billetera, mascota, misiones o tienda.

---

## 📋 Requisitos Previos

Antes de comenzar a codificar, asegúrate de tener:

- **Git** instalado y configurado.
- **Flutter SDK** 3.47.6 instalado (canal `stable`), la misma versión fijada en el CI (`.github/actions/setup-flutter/action.yml`).
- **VS Code** con las extensiones oficiales de Flutter y Dart, y el archivo `.vscode/settings.json` configurado.
- **Husky y Commitlint** habilitados localmente. **IMPORTANTE:** Tras tu primer `flutter pub get`, inicializa los hooks nativos ejecutando:
  ```bash
  dart run husky install
  ```

---

## 🌳 Estrategia de Ramas (Kanban + Fases)

Para evitar el "merge hell" en el ciclo de vida de la aplicación, utilizamos **ramas de fase** como entornos de integración temporal controlados por nuestro script pre-push.

```text
production
└── develop
    └── phase/<numero>-<nombre-fase>
        ├── feat/<modulo>-<funcionalidad>-<ticket>
        ├── fix/<modulo>-<bug>-<ticket>
        ├── refactor/<modulo>-<tarea>-<ticket>
        └── chore/<modulo>-<tarea>-<ticket>
```

### Ramas Principales

- **`production`**: Código 100% estable y empaquetado para las tiendas (App Store / Play Store). Solo recibe cambios desde `develop` mediante Pull Request.
- **`develop`**: Rama principal de integración continua. Recibe los PRs de las ramas `phase/` una vez que la fase completa ha sido validada.
- **`phase/<numero>-<nombre>`** _(Ej: `phase/01-core-database`)_: Nuestro entorno de desarrollo diario. Desde aquí nacen todas las ramas de trabajo individuales.

### Ramas de Trabajo (Tickets)

El número del ticket al final de la rama es **OBLIGATORIO** para que GitHub Projects mueva las tarjetas en el tablero Kanban. Husky bloqueará el Push si no sigues esta regla.

**Formato:**

```text
<type>/<module>-<short-description>-<ticket_id>
```

**Ejemplos:**

- `feat/iam-login-screen-3`
- `fix/shared-theme-colors-12`
- `chore/infra-setup-lefthook-1`

### Sub-ramas de Trabajo (Opcional)

Si una feature es masiva, divídela en sub-ramas que hacen merge hacia la rama de trabajo principal (sin requerir el ID del ticket en las hijas).

```text
phase/01-core-database
└── feat/database-offline-first-3
    ├── feat/database-sqlite-setup
    └── feat/database-drift-models
```

---

### 🔒 Validaciones CI por Nivel de Rama

Al abrir un Pull Request, el pipeline de GitHub Actions ejecuta validaciones progresivas. Mientras más cerca de `production`, más estricto es el control:

| Validación Flutter                    | `feat → feat` | `feat → phase` | `phase → develop` | `develop → prod` |
| ------------------------------------- | :-----------: | :------------: | :---------------: | :--------------: |
| dart format (estilo de código)        |      ✅       |       ✅       |        ✅         |        ✅        |
| flutter analyze (calidad y tipos)     |      ✅       |       ✅       |        ✅         |        ✅        |
| Reglas de Arquitectura Limpia         |      ❌       |       ✅       |        ✅         |        ✅        |
| Tests de `test/` (casos de uso)       |      ✅       |       ✅       |        ✅         |        ✅        |
| Compilación (build apk)               |      ❌       |       ❌       |        ✅         |        ✅        |
| Tests de integración (Linux desktop)  |      ❌       |       ❌       |        ✅         |        ✅        |
| Tests de integración (emulador Android) |    ❌       |       ❌       |        ❌         |        ✅        |

> **¿Por qué esta progresión?**
> En ramas de trabajo (`feat/`) priorizamos la velocidad de iteración asegurando formato, tipado estricto y los tests de casos de uso, que tardan segundos. La compilación de los binarios (APK/iOS) y los tests de integración son pesados, por lo que solo se ejecutan cuando consolidamos hacia `develop` o `production`; el emulador Android, el más costoso, queda solo para `production`.

> **Tests y build solo cuando cambia código:** los jobs de tests y compilación se saltan si el PR no modifica archivos que los afecten (`.dart`, `pubspec.*`, `assets/`, `android/`, `linux/`, `analysis_options.yaml`, `Makefile` o el propio workflow). Un PR que solo cambia documentación pasa únicamente formato, análisis y título.

> **Check obligatorio:** cada validación es un job independiente que corre en paralelo. El job final **`Validate PR`** (el que exigen los rulesets) reúne sus resultados: falla si alguno falló o se canceló, y trata los saltados como correctos.

---

## 💬 Convención de Commits

Aplicamos Semantic Versioning automatizado mediante `commitlint_cli`. Todo commit debe seguir este formato exacto:

```text
type(scope): imperative description
```

**Reglas del mensaje:**

- Todo en minúsculas.
- Sin punto final.
- Describe qué hace el commit (ej. `feat(profile): add user form`).

### Tipos permitidos

- **`feat`**: Úsalo cuando agregues una nueva funcionalidad, pantalla o característica al proyecto.
- **`fix`**: Úsalo cuando corrijas un bug, error o comportamiento no deseado.
- **`docs`**: Úsalo cuando solo estés modificando archivos de documentación (README, criterios, etc).
- **`style`**: Úsalo para cambios de formato de código (como ejecutar `dart format`) que no afecten la lógica.
- **`refactor`**: Úsalo para cambios en el código que no corrigen un bug ni agregan una funcionalidad, pero mejoran su estructura (como extraer un widget).
- **`chore`**: Úsalo para tareas de mantenimiento, actualizaciones de dependencias, configuración de herramientas o CI.

### Scopes permitidos

| Scope | Carpeta / Contexto |
|---|---|
| **app** | `lib/app/` |
| **core** | `lib/core/` |
| **shared** | `lib/shared/` |
| **profile** | `lib/modules/profile/` |
| **activity** | `lib/modules/activity/` |
| **gamification** | `lib/modules/gamification/` |
| **pet** | `lib/modules/pet/` |
| **test** | Cualquier archivo dentro de `test/` o `integration_test/` |
| **deps** | Dependencias (`pubspec.yaml`) |
| **tools** | Scripts y herramientas |
| **docs** | Archivos `.md` y documentación |
| **root** | Configuración principal |
| **ci** | GitHub Actions, Husky, CI |

### Ejemplos válidos

```bash
git commit -m "feat(activity): create gps tracker component"
git commit -m "fix(shared): resolve text formatting"
git commit -m "docs(root): update contributing guide"
git commit -m "chore(ci): update commitlint configuration"
git commit -m "feat(test): add pet coins flow tests"
```

---

## 📏 Estándares de Código y Arquitectura

Tu código debe respetar el `analysis_options.yaml` en modo estricto. De lo contrario, el CI y Husky fallarán:

1. **Clean Architecture:** La capa de Dominio no debe conocer a Flutter (`package:flutter`). Mantenla en Dart puro. La capa de Presentación y de Datos se comunican exclusivamente a través del Dominio.
2. **Criterios de Presentación (UI & Widgets):** Cumplimiento obligatorio de la Stepdown Rule, widgets en clases dedicadas (`StatelessWidget`/`StatefulWidget`), extracción de elementos estáticos fuera de `build()` y liberación de controladores con `dispose()` ([Ver detalles](.docs/quality/quality-presentation-criteria.md)).
3. **Importaciones Relativas (`prefer_relative_imports`):** Dentro del código fuente de `lib/`, se deben usar importaciones relativas ordenadas (`directives_ordering`) para mantener la cohesión y modularidad interna (ej. `import '../../domain/entities/user.dart';`).
4. **Tipado Estricto:** Está estrictamente prohibido el uso de `dynamic` (`avoid_dynamic_calls: error`), con tipado fuerte activado (`strict-casts`, `strict-inference`, `strict-raw-types`) y retorno explícito en todo método o función (`always_declare_return_types: error`).
5. **Constructores Limpios:** Uso obligatorio de inicialización formal directa (`prefer_initializing_formals: true`, ej. `MyClass({required this._field})`) y el constructor principal sin nombre siempre debe ubicarse antes de los constructores nombrados (`sort_unnamed_constructors_first: true`).
6. **Comas Finales Obligatorias (`require_trailing_commas`):** Toda lista de parámetros multilínea, colección o árbol de widgets debe terminar con una coma final (`,`) para forzar el formateo en cascada de Dart.
7. **Control de Flujo con Llaves:** Siempre usar llaves `{}` en `if`, `else`, `for` y `while` (`curly_braces_in_flow_control_structures: error`).
8. **Parámetros Booleanos Nombrados:** Prohibido pasar booleanos posicionales (`avoid_positional_boolean_parameters: true`); deben ser siempre nombrados (ej. `setLoading({required bool isLoading})`).
9. **Cero Advertencias:** Todo el código debe pasar `dart analyze --fatal-infos --fatal-warnings` sin observaciones.

---

## 📝 Convención de Pull Requests

- **Título:** Semantic commit (`feat(profile): diseño inicial de la pantalla de login`).
- **Cuerpo:** Obligatorio enlazar el ticket en la sección "Resolves" (ej. `Resolves #5`) para automatizar el Kanban.
- **Destino:** Los PRs diarios deben apuntar a la rama `phase/` activa.

---

## 🔀 Flujo de Trabajo (Ejemplo Práctico)

1. **Posiciónate en la fase actual y actualízala:**

   ```bash
   git checkout phase/01-core-setup
   git pull origin phase/01-core-setup
   ```

2. **Crea tu rama de trabajo con el ticket Kanban (ej. Ticket #3):**

   ```bash
   git checkout -b feat/shared-theme-colors-3
   ```

3. **Desarrolla, guarda (VS Code formateará y ordenará los imports), y sube los cambios:**

   ```bash
   git add .
   git commit -m "feat(shared): configure material 3 color scheme"
   git push origin feat/shared-theme-colors-3
   ```
   *(Husky revisará el código automáticamente antes de enviarlo).*

4. **Abre el Pull Request en GitHub dirigido hacia `phase/01-core-setup`.**

---

## ✅ Checklist antes de solicitar un Code Review

- [ ] Entendí los Criterios de Aceptación del ticket Kanban.
- [ ] Apliqué los [Criterios de Calidad](.docs/quality/quality-criteria.md), [Criterios de Presentación](.docs/quality/quality-presentation-criteria.md) y, si agregué o cambié tests, los [Criterios de Tests](.docs/quality/quality-presentation-criteria-tests.md).
- [ ] Ejecuté `dart format .` o guardé en VS Code para ordenar el código.
- [ ] Ejecuté `flutter analyze` y solucioné todos los infos/warnings.
- [ ] El nombre de mi rama sigue la estructura con el ID del ticket al final.
- [ ] Enlacé el número del ticket en el cuerpo del Pull Request.
