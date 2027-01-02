# Escenario de desarrollo para make dev (lib/dev_tools/seeders/). Vacío: la app
# conserva sus datos. Con valor: borra la base de dev y carga el escenario.
# Ejemplo: make dev SCENARIO=pet-progression.near-level-up
SCENARIO ?=

# Dispositivo para test-e2e. Vacío: primer móvil conectado (Android/iOS) y,
# si no hay ninguno, el escritorio de la PC (Windows, Linux o macOS).
# Ejemplo: make test-e2e DEVICE=emulator-5554
DEVICE ?=

# Argumentos extra para flutter test (el CI los usa para el reporte JSON).
# No aplican a test-e2e en Android, que corre con Gradle y deja un reporte JUnit XML.
# Ejemplo: make test-unit TEST_ARGS="--file-reporter json:build/reports/unit.json"
TEST_ARGS ?=

ifeq ($(OS),Windows_NT)
FALLBACK_DEVICE := windows
else ifeq ($(shell uname -s),Darwin)
FALLBACK_DEVICE := macos
else
FALLBACK_DEVICE := linux
endif

# Build de producción: .env.prod y android/key.properties son locales (ver
# .docs/release/production-build.md). El código Dart se ofusca; los símbolos y
# el mapa de ofuscación quedan en build/symbols para leer los errores.
PROD_BUILD_ARGS := --release --dart-define-from-file=.env.prod --obfuscate \
	--split-debug-info=build/symbols \
	--extra-gen-snapshot-options=--save-obfuscation-map=build/symbols/obfuscation-map.json

.PHONY: dev test test-unit test-e2e coverage build-prod build-prod-apk check-prod-files

dev:
	flutter run --dart-define-from-file=.env.dev $(if $(SCENARIO),--dart-define=SEED_SCENARIO=$(SCENARIO))

test: test-unit test-e2e

test-unit:
	flutter test $(TEST_ARGS)

# Android corre por Gradle (FlutterTestRunner) y no con flutter test: en algunos
# dispositivos Android relanza MainActivity tras instalar el APK y flutter test se
# queda esperando a un isolate en pausa (#30). Reporte JUnit XML en
# build/app/outputs/androidTest-results/. El resto de plataformas usa flutter test.
# Antes de Gradle se regenera la configuración de debug: un build de release deja
# GeneratedPluginRegistrant sin integration_test, y entonces los resultados no
# llegan a Gradle y el e2e se queda colgado aunque los tests pasen.
test-e2e:
	@if [ ! -f .env.test ]; then \
		echo '❌ No se encontró .env.test (copia .env.template y usa ENVIRONMENT=test).'; \
		exit 1; \
	fi; \
	devices_json=$$(flutter devices --machine 2>/dev/null); \
	device="$(DEVICE)"; \
	if [ -z "$$device" ]; then \
		device=$$(printf '%s\n' "$$devices_json" \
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
	target_platform=$$(printf '%s\n' "$$devices_json" \
		| grep -E '"(id|targetPlatform)"' \
		| grep -A1 "\"id\": \"$$device\"" \
		| grep '"targetPlatform"' | head -n1 | cut -d'"' -f4); \
	if [ -z "$$target_platform" ] && command -v adb >/dev/null 2>&1 \
		&& [ "$$(adb -s "$$device" get-state 2>/dev/null)" = "device" ]; then \
		target_platform="android-adb"; \
	fi; \
	echo "▶ Dispositivo: $$device ($${target_platform:-desconocido})"; \
	case "$$target_platform" in \
		android*) \
			flutter build apk --debug --config-only || exit 1; \
			dart_defines=$$(grep -v '^[[:space:]]*#' .env.test \
				| tr -d '\r' \
				| awk 'NF' \
				| while IFS= read -r line; do \
					printf '%s' "$$line" | base64 | tr -d '\n'; \
					printf ','; \
				done \
				| sed 's/,$$//'); \
			cd android && ANDROID_SERIAL="$$device" ./gradlew app:connectedDebugAndroidTest \
				-Ptarget="$(CURDIR)/integration_test/app_test.dart" \
				-Pdart-defines="$$dart_defines" ;; \
		*) \
			flutter test integration_test/app_test.dart --dart-define-from-file=.env.test -d "$$device" $(TEST_ARGS) ;; \
	esac

coverage:
	flutter test --coverage --dart-define-from-file=.env.test
	genhtml coverage/lcov.info -o coverage/html

check-prod-files:
	@if [ ! -f .env.prod ]; then \
		echo '❌ No se encontró .env.prod (copia .env.template y usa ENVIRONMENT=prod).'; \
		exit 1; \
	fi; \
	if [ ! -f android/key.properties ]; then \
		echo '❌ No se encontró android/key.properties (copia android/key.properties.example).'; \
		exit 1; \
	fi; \
	mkdir -p build/symbols

# App Bundle firmado para subir a Google Play.
build-prod: check-prod-files
	flutter build appbundle $(PROD_BUILD_ARGS)

# APK firmado para probar la versión de producción en el teléfono. Lo instalas
# por cable, así que la protección ignora solo «instalación fuera de Play» y
# «depuración USB activa»; el App Bundle de Play nunca lleva este valor.
build-prod-apk: check-prod-files
	flutter build apk $(PROD_BUILD_ARGS) --dart-define=SECURITY_ALLOW_SIDELOAD=true
