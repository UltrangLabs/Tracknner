# Tracknner

App Flutter de running con mascota virtual (Clean Architecture modular).

Antes de escribir código, lee y cumple:

- `.agents/AGENTS.md`: arquitectura, errores con `CustomError` y protocolo.
- `.agents/rules/code-style.md`: estilo de Dart y Flutter.
- `.docs/quality/quality-presentation-criteria.md`: reglas de UI y widgets.
- `CONTRIBUTING.MD`: ramas, commits y Pull Requests.
- `.docs/quality/quality-presentation-criteria-tests.md`: reglas de tests y keys de widgets.
- `.agents/skills/create-use-case-test/SKILL.md`: procedimiento para crear o modificar tests (`test/` e `integration_test/`).

Aclaraciones sobre el estado real del código:

- Usa imports relativos dentro de `lib/`, aunque `CONTRIBUTING.MD` pida absolutos.
- El estado se maneja con `BaseController` (`ChangeNotifier`) y `provider`.
- La base de datos está en `lib/core/infrastructure/database/`, con todas las tablas como migraciones en `migrations/<módulo>/`.
- Estructura modular (`lib/app/`, `lib/modules/<módulo>/<feature>/`): sigue `.docs/architecture/project-structure.md`. Un módulo solo importa `profile` (por `profile_module.dart`), nunca otro módulo ni `app/`; lo que cruza módulos lo coordina `app/`. Lo vigila `test/architecture/dependency_rules_test.dart`.
- En `test/` e `integration_test/`, los imports de `lib/` usan `package:running/...`; los helpers, rutas relativas.

Antes de terminar una tarea, ejecuta:

```bash
dart format .
flutter analyze --fatal-infos --fatal-warnings
flutter test
```

Si la tarea cambia una pantalla que dispara casos de uso, ejecuta también `make test-e2e` (primer móvil conectado o, si no hay, el escritorio).
