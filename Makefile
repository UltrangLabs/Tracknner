# Escenario de desarrollo para make dev (lib/dev_tools/seeders/). Vacío: la app
# conserva sus datos. Con valor: borra la base de dev y carga el escenario.
# Ejemplo: make dev SCENARIO=pet-progression.near-level-up
SCENARIO ?=

# Dispositivo para test-e2e. Vacío: primer móvil conectado (Android/iOS) y,
# si no hay ninguno, el escritorio de la PC (Windows, Linux o macOS).
# Ejemplo: make test-e2e DEVICE=emulator-5554
DEVICE ?=

# Argumentos extra para flutter test (el CI los usa para el reporte JSON).
# Ejemplo: make test-unit TEST_ARGS="--file-reporter json:build/reports/unit.json"
TEST_ARGS ?=

ifeq ($(OS),Windows_NT)
FALLBACK_DEVICE := windows
else ifeq ($(shell uname -s),Darwin)
FALLBACK_DEVICE := macos
else
FALLBACK_DEVICE := linux
endif

.PHONY: dev test test-unit test-e2e coverage

dev:
	flutter run --dart-define-from-file=.env.dev $(if $(SCENARIO),--dart-define=SEED_SCENARIO=$(SCENARIO))

test: test-unit test-e2e

test-unit:
	flutter test $(TEST_ARGS)

test-e2e:
	@device="$(DEVICE)"; \
	if [ -z "$$device" ]; then \
		device=$$(flutter devices --machine 2>/dev/null \
			| grep -E '"(id|targetPlatform)"' \
			| grep -B1 -E '"targetPlatform": "(android|ios)' \
			| grep '"id"' | head -n1 | cut -d'"' -f4); \
	fi; \
	if [ -z "$$device" ]; then \
		printf '\033[1;33m%s\n%s\033[0m\n' \
			'⚠️  No se encontró ningún dispositivo móvil. Conecta un dispositivo o inicia un emulador.' \
			'   Ejecutando los tests de integración en el escritorio ($(FALLBACK_DEVICE))...'; \
		device=$(FALLBACK_DEVICE); \
	fi; \
	echo "▶ Dispositivo: $$device"; \
	flutter test integration_test/app_test.dart --dart-define-from-file=.env.test -d "$$device" $(TEST_ARGS)

coverage:
	flutter test --coverage --dart-define-from-file=.env.test
	genhtml coverage/lcov.info -o coverage/html
