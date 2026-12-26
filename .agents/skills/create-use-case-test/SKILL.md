---
name: create-use-case-test
description: Procedimiento paso a paso para crear tests en Tracknner. Decide si un caso de uso se prueba en `test/` (caso de uso real vía `sl` con SQLite en memoria, sin UI) o en `integration_test/` (evento de la UI → caso de uso → resultado en un dispositivo) y guía la creación con plantillas, helpers y comandos. Las reglas de calidad que debe cumplir cada test están en `.docs/quality/quality-presentation-criteria-tests.md`.
---

# 🧪 Skill: Crear un Test de Caso de Uso o de Integración (Tracknner)

Esta skill es el **procedimiento**. Las **reglas** (qué se prueba, estructura, keys, esperas, verificación, estilo y checklist) están en:

👉 [`.docs/quality/quality-presentation-criteria-tests.md`](../../../.docs/quality/quality-presentation-criteria-tests.md)

> [!IMPORTANT]
> Lee ese documento antes de escribir el test y cumple su checklist (sección 9) antes de terminar.

---

## 🧭 Paso 0: Investigar y elegir el nivel

1. Lee el caso de uso, su DTO, su schema de `LucidValidator` y su datasource: el test debe cubrir el camino feliz y cada error que el código realmente lanza (criterios §5.3).
2. Elige la carpeta (criterios §2):

```
¿El caso de uso se dispara desde una pantalla y quieres comprobar ese evento?
        │
        ├── No ──► test/                → Paso 1
        │
        └── Sí ──► test/ (lógica)       → Paso 1
                   + integration_test/  → Paso 2
```

3. Ubica el archivo en la ruta espejo de `lib/`, dentro de `flows/`, con nombre `<flujo>_flow_test.dart` (criterios §3).

---

## 🧱 Paso 1: Test en `test/` (sin UI)

1. Crea `test/modules/<módulo>/[<submódulo>/]flows/<flujo>_flow_test.dart`.
2. Llama a `useTestDependencies()` al inicio de `main()`.
3. Obtén el caso de uso de `sl` con una función local.
4. Por cada escenario: **Arrange** con seeders → **Act** con el caso de uso → **Assert** con el valor devuelto y `database_reader.dart`.
5. Si falta un seeder o un lector para la entidad, agrégalo (Paso 3).

### Plantilla

```dart
// test/modules/profile/wallet/flows/wallet_coins_flow_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:running/core/di/injection_container.dart';
import 'package:running/core/domain/errors/codes_error.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../../helpers/custom_error_matchers.dart';
import '../../../../helpers/database_reader.dart';
import '../../../../helpers/seeders.dart';
import '../../../../helpers/test_dependencies.dart';

void main() {
  useTestDependencies();

  ExecuteDeductCoinsUseCase deductCoins() =>
      sl<ExecuteDeductCoinsUseCase>(instanceName: deductCoinsActionName);

  group('DeductCoins', () {
    test('deducts the amount and persists the new balance', () async {
      final user = await seedUser(virtualCoins: 30);

      final balance = await deductCoins()({
        'userId': user.id.value,
        'amount': 30,
      });

      expect(balance, 0);
      expect((await readUserById(user.id))?.virtualCoins, 0);
    });

    test('rejects a deduction greater than the balance', () async {
      final user = await seedUser(virtualCoins: 30);

      await expectLater(
        deductCoins()({'userId': user.id.value, 'amount': 31}),
        throwsCustomError(kErrorCodes.conflict),
      );

      expect((await readUserById(user.id))?.virtualCoins, 30);
    });
  });
}
```

Para una función pura de dominio, crea el test unitario en la misma ruta que en `lib/` (ej. `test/modules/activity/tracking/domain/services/run_session_rules_test.dart`), sin `useTestDependencies()`.

---

## 📱 Paso 2: Test en `integration_test/` (con UI)

1. **Keys:** verifica que las entradas, el disparo y los resultados del caso de uso tengan key en `<módulo>_keys.dart`; si falta alguna, agrégala al `enum` y al widget (criterios §4).
2. Crea `integration_test/modules/<módulo>/flows/<flujo>_flow_test.dart` (o `integration_test/app/flows/` si el flujo cruza módulos, como el alta o el inicio).
3. Llama a `useIntegrationTestApp()` al inicio de `main()` y declara los finders.
4. Por cada escenario: `pumpTestApp(tester, seed: ...)` → esperar la pantalla → interactuar → esperar el resultado → verificar base y luego pantalla (criterios §6).
5. **Registra el flujo en `integration_test/app_test.dart`.**

### Plantilla

```dart
// integration_test/app/flows/onboarding_flow_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:running/app/home/constants/home_keys.dart';
import 'package:running/app/onboarding/constants/onboarding_keys.dart';
import 'package:running/modules/profile/profile_module.dart';

import '../../../test/helpers/database_reader.dart';
import '../../helpers/pump_helpers.dart';
import '../../helpers/test_app.dart';

void main() {
  useIntegrationTestApp();

  final nameField = find.byKey(AccountKeys.userNameField);
  final submitButton = find.byKey(OnboardingKeys.submitButton);
  final profileContent = find.byKey(HomeKeys.content);

  group('Onboarding (sin cuenta)', () {
    testWidgets('crea el usuario y muestra el perfil', (tester) async {
      await pumpTestApp(tester);
      await pumpUntilFound(tester, nameField);
      await tester.pumpAndSettle(); // fin de la animación de entrada del modal

      await tester.enterText(nameField, 'Jonnathan');
      await tester.pump();
      expect(tester.widget<TextField>(nameField).controller?.text, 'Jonnathan');

      await tapVisible(tester, submitButton);
      await pumpUntilFound(tester, profileContent);

      final users = await readUsers();
      expect(users.single.name, 'Jonnathan');
      await pumpUntilGone(tester, nameField);
    });
  });
}
```

Con datos previos:

```dart
await pumpTestApp(
  tester,
  seed: () async {
    final user = await seedUser();
    await seedPet(owner: user);
  },
);
```

### Registro en `app_test.dart`

```dart
import 'modules/profile/flows/onboarding_flow_test.dart' as onboarding_flow;
// import 'modules/<módulo>/flows/<flujo>_flow_test.dart' as <flujo>_flow;

void main() {
  useIntegrationTestApp();

  group('profile', () {
    onboarding_flow.main();
  });
  // group('<módulo>', () { <flujo>_flow.main(); });
}
```

---

## 🧰 Paso 3: Ampliar los helpers (si hace falta)

Para una entidad nueva, agrega `seed<Entidad>()` en `test/helpers/seeders.dart` y `read<Entidad>...()` en `test/helpers/database_reader.dart`, usando el mapper de infraestructura del módulo (criterios §7).

```dart
// test/helpers/seeders.dart
Future<Pet> seedPet({required User owner, int level = 1, int experience = 0}) async {
  final pet = Pet(/* ... */);
  await sl<LocalDbClient>().insert('Pet', PetMapperImpl().fromEntityToDb(pet));
  return pet;
}
```

---

## ▶️ Paso 4: Ejecutar y verificar

```bash
flutter test test/modules/<ruta>/<archivo>_test.dart   # un archivo de test/
make test-unit                                         # todo test/ (sin dispositivo)
make test-e2e                                          # integration_test/ en el primer móvil; escritorio si no hay
make test-e2e DEVICE=<id>                              # dispositivo concreto (ver flutter devices)
make test                                              # ambos
make test-unit TEST_ARGS="..."                         # argumentos extra para flutter test
```

Antes de terminar:

```bash
dart format .
flutter analyze --fatal-infos --fatal-warnings
flutter test
```

Y recorre el **checklist de la sección 9** de [`quality-presentation-criteria-tests.md`](../../../.docs/quality/quality-presentation-criteria-tests.md).
