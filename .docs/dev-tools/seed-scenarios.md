# 🌱 Escenarios de desarrollo (seeders)

Cargan la base de **dev** con un usuario y una mascota con avance, para probar la app en el teléfono sin empezar desde cero.

```bash
make dev                    # arranque normal: conserva los datos
make dev SCENARIO=<id>      # borra la base de dev y carga el escenario
```

> [!WARNING]
> Elegir un escenario **borra la base de dev** del dispositivo. Solo funciona con `ENVIRONMENT=dev`; en `test` nunca actúa.

También hay un launcher por escenario en VS Code: `🌱 Seed: <id>`.

---

## Progresión de la mascota (#12)

| Escenario | Estado inicial | Qué permite probar | Comando |
|---|---|---|---|
| `pet-progression.near-level-up` | Nivel 1, 90/100 XP, 200 monedas | Subir un nivel con poca XP | `make dev SCENARIO=pet-progression.near-level-up` |
| `pet-progression.multi-level-up` | Nivel 1, 0 XP, 1000 monedas | Subir varios niveles de golpe | `make dev SCENARIO=pet-progression.multi-level-up` |
| `pet-progression.near-max-level` | Nivel 29, 1490/1500 XP, 500 monedas | Llegar al nivel 30 y la barra a «MAX» | `make dev SCENARIO=pet-progression.near-max-level` |
| `pet-progression.max-level` | Nivel 30, 0 XP, 300 monedas | Barra en «MAX»; la XP extra se ignora | `make dev SCENARIO=pet-progression.max-level` |
| `pet-progression.low-coins` | Nivel 3, 40 XP, 10 monedas | Fondos insuficientes al alimentar | `make dev SCENARIO=pet-progression.low-coins` |
| `pet-progression.legacy-progress` | Nivel 2, 180 XP (requisito 150), 200 monedas | Barra limitada al 100 % | `make dev SCENARIO=pet-progression.legacy-progress` |
| `pet-progression.veteran` | Nivel 10, 300 XP, 2500 monedas | Usuario con avance general | `make dev SCENARIO=pet-progression.veteran` |

---

## Historial de carreras (#38)

Un usuario con su mascota y carreras ya finalizadas. Cada carrera con pausa corre la mitad de su tiempo, pausa y corre el resto.

| Escenario | Estado inicial | Qué permite probar | Comando |
|---|---|---|---|
| `run-history.several-runs` | 5 carreras de las últimas horas hasta hace una semana, 3 con mascota y 2 sin, con pausas y monedas distintas | Lista del historial, orden, detalle y mascota de cada carrera | `make dev SCENARIO=run-history.several-runs` |
| `run-history.latest-today` | Una carrera de 25:00 con mascota de hace 2 h | Línea «Última carrera» de la pestaña «Carrera» | `make dev SCENARIO=run-history.latest-today` |

---

## Agregar un escenario

1. Crearlo en `lib/dev_tools/seeders/scenarios/<módulo>/<feature>/<tema>_scenarios.dart` (p. ej. `scenarios/pet/pet_core/pet_progression_scenarios.dart`), con ID `<tema>.<escenario>`, su `ticket` y su `description`. Para insertar datos usa las primitivas de `lib/dev_tools/seeders/primitives/<módulo>/` (`profile/seed_user.dart`, `pet/seed_pet.dart`, `activity/seed_run_session.dart`); si falta una, agrégala ahí. Pueden importar mappers internos del módulo (excepción de la regla 6).
2. Registrarlo en `lib/dev_tools/seeders/dev_scenarios_registry.dart`.
3. Agregar su launcher en `.vscode/launch.json` y su fila en este archivo.
