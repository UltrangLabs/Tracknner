# 🚀 Build de producción (Android)

Cómo generar la versión de Tracknner que se sube a Google Play y cómo probarla en el teléfono antes de subirla.

```bash
make build-prod       # App Bundle (.aab) firmado para Google Play
make build-prod-apk   # APK firmado para probar en el teléfono por cable
```

| | Producción | Desarrollo |
|---|---|---|
| Id de la app | `com.ultrang.tracknner` | `com.ultrang.tracknner.dev` |
| Nombre visible | Tracknner | Tracknner Dev |
| Entorno | `.env.prod` (`ENVIRONMENT=prod`) | `.env.dev` / `.env.test` |
| Firma | Keystore de subida (`android/key.properties`) | Clave de debug |
| Seeders | Nunca: el arranque falla si viene `SEED_SCENARIO` | `make dev SCENARIO=<id>` |
| Protección freeRASP | Activa | Apagada |

Las dos apps conviven en el mismo teléfono.

> [!WARNING]
> La keystore, `android/key.properties` y `.env.prod` **nunca** se suben al repositorio. Si se pierde la keystore de subida, hay que pedir a Google que la reemplace desde Play Console; guarda una copia fuera del equipo (gestor de contraseñas o disco cifrado).

---

## 1. Requisitos

- Flutter y el Android SDK con **Android SDK Command-line Tools** (Android Studio → Settings → Languages & Frameworks → Android SDK → SDK Tools). Sin ellas `make build-prod` genera el `.aab` pero termina con «failed to strip debug symbols», porque Flutter usa `apkanalyzer` para revisarlo.
- `flutter doctor` con el toolchain de Android en verde.

## 2. Keystore de subida

La keystore actual es `certificates/tracknner-upload.jks` (PKCS12, alias `tracknner-upload`). Para crear una nueva:

```bash
keytool -genkeypair -v -storetype PKCS12 -keystore certificates/tracknner-upload.jks \
  -alias tracknner-upload -keyalg RSA -keysize 2048 -validity 10000
```

La carpeta `certificates/` debe estar en el `.gitignore`.

## 3. `android/key.properties`

Copia `android/key.properties.example` como `android/key.properties` y completa las contraseñas. `storeFile` es relativo a `android/app`.

```properties
storeFile=../../certificates/tracknner-upload.jks
storePassword=<contraseña de la keystore>
keyAlias=tracknner-upload
keyPassword=<contraseña de la clave>
```

Sin el archivo, o con alguna clave vacía, el build de debug y los e2e siguen funcionando; solo el empaquetado de release se detiene con «Firma de release: …» diciendo qué falta.

## 4. `.env.prod`

Copia `.env.template` como `.env.prod`:

| Variable | Valor |
|---|---|
| `ENVIRONMENT` | `prod` |
| `databaseName` | Nombre de la base de producción, distinto del de dev y test |
| `SECURITY_CERT_HASHES` | Hashes Base64 del SHA-256 de los certificados de firma esperados, separados por comas (ver abajo) |
| `SECURITY_WATCHER_MAIL` | Correo que recibe los reportes de seguridad de Talsec |
| `SEED_SCENARIO` | Vacío (en `prod` el arranque falla si trae un valor) |

Si falta alguna obligatoria, la app no arranca y el log dice cuál.

### Hashes de los certificados

Se necesitan dos:

1. **Keystore de subida**, para el APK que instalas por cable. Desde un APK ya firmado con `make build-prod-apk`:

   ```bash
   apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk \
     | grep "SHA-256 digest" | head -1 | awk '{print $NF}' | xxd -r -p | base64
   ```

   (`apksigner` está en `~/Android/Sdk/build-tools/<versión>/`.)
2. **Play App Signing**, para la app que instalan los usuarios: Google vuelve a firmar el `.aab` con su propia clave. En Play Console → *Prueba y lanzamiento* → *Integridad de la app* → *Firma de apps*, copia el «Certificado SHA-256» de la **clave de firma de apps** (no la de subida) y conviértelo:

   ```bash
   echo "<SHA-256 con dos puntos>" | tr -d ':' | xxd -r -p | base64
   ```

Sin el hash de Play App Signing, la app de Play se bloquea como «app modificada».

## 5. Generar el build

```bash
make build-prod       # build/app/outputs/bundle/release/app-release.aab
make build-prod-apk   # build/app/outputs/flutter-apk/app-release.apk
```

Los dos:

- usan `.env.prod` y se detienen si falta `.env.prod` o `android/key.properties`;
- reducen y ofuscan el código Java/Kotlin con R8 (`android/app/proguard-rules.pro`, hoy sin reglas propias);
- ofuscan el código Dart y dejan en `build/symbols/` los símbolos de depuración y `obfuscation-map.json`.

> [!IMPORTANT]
> Guarda `build/symbols/` de **cada versión subida** (fuera de `build/`, que se borra con `flutter clean`). Sin esos archivos no se pueden leer las trazas ni los nombres de tipo ofuscados de esa versión (`flutter symbolize`).

Para instalar el APK en el teléfono:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## 6. Protección contra ingeniería inversa (freeRASP)

En producción, `main.dart` arranca freeRASP (`lib/core/infrastructure/security/`, el único lugar que importa la librería) después de validar las variables.

| Reacción | Amenazas |
|---|---|
| **Bloquear** (pantalla «Dispositivo no seguro», sin reintentar) | App modificada o re-firmada, hooks (Frida, Xposed), depurador, app sin ofuscar, root, emulador, instalación fuera de Play |
| **Solo registrar** | App clonada, bootloader desbloqueado, automatización, opciones de desarrollador, depuración USB, reloj manipulado, ubicación falsa |
| **Sin activar** | Bloqueo de pantalla, VPN, Wi-Fi insegura, hardware seguro, capturas de pantalla, malware, llamadas |

Si freeRASP no logra arrancar, la app también se bloquea. Cada amenaza queda en el log como `[security] <tipo> <amenaza>`.

**APK local:** `make build-prod-apk` agrega `SECURITY_ALLOW_SIDELOAD=true`, así que la instalación fuera de Play solo se registra. El resto bloquea igual. El `.aab` de Play nunca lleva ese valor.

**Datos que envía a Talsec:** el plan gratuito envía siempre (no se puede desactivar) diagnósticos de seguridad anónimos: estado de la app y del dispositivo, un ID anónimo de instalación y de dispositivo, y la ubicación aproximada y el operador que Talsec deduce de la IP. Hay que declararlo en la **política de privacidad** y en el formulario **Seguridad de los datos** de Play Console. El plan gratuito admite hasta 100.000 dispositivos; si se supera, Talsec exige un plan pago. El correo de `SECURITY_WATCHER_MAIL` recibe un reporte semanal.

Cuando llegue el GPS (#37), la ubicación falsa puede pasar a bloquear o a invalidar la carrera.

## 7. Permisos

El manifest de la app solo pide `POST_NOTIFICATIONS`. El APK final también lleva los que agregan las librerías; ninguno muestra un diálogo al usuario:

| Permiso | Lo agrega |
|---|---|
| `VIBRATE` | flutter_local_notifications |
| `INTERNET`, `ACCESS_NETWORK_STATE` | freeRASP (envío de diagnósticos) |
| `ACCESS_WIFI_STATE`, `RECEIVE_BOOT_COMPLETED` | freeRASP (hora confiable, truetime) |
| `USE_BIOMETRIC`, `USE_FINGERPRINT`, `READ_GSERVICES` | freeRASP (chequeos del dispositivo) |

Para revisarlos en un APK: `aapt2 dump permissions build/app/outputs/flutter-apk/app-release.apk`. De dónde viene cada uno: `build/app/outputs/logs/manifest-merger-release-report.txt`.

## 8. Copias de seguridad (beta)

El manifest apaga `adb backup`, la copia en la nube de Google y la transferencia entre teléfonos (`data_extraction_rules.xml`), para que la base (monedas, XP, mascotas) no se pueda sacar y restaurar editada. Como todavía no hay backend, **un usuario que cambia de teléfono o reinstala empieza de cero**. Se revisa cuando exista sincronización con el servidor.

## 9. Versionado

`version` en `pubspec.yaml` sigue `MAJOR.MINOR.PATCH+build`:

- `MAJOR.MINOR.PATCH` es el nombre que ve el usuario (`versionName`): `PATCH` para correcciones, `MINOR` para funciones nuevas, `MAJOR` para cambios que rompen datos o flujos.
- `build` es el `versionCode` y **sube en cada subida a Play**, aunque el nombre no cambie. Play rechaza un `versionCode` repetido o menor.

Ejemplo: `1.0.0+1` → `1.0.1+2` → `1.1.0+3`.

## 10. Checklist antes de subir

1. Sube la `version` en `pubspec.yaml`.
2. `dart format .`, `flutter analyze --fatal-infos --fatal-warnings`, `flutter test` y `make test-e2e`.
3. `make build-prod-apk`, instálalo y prueba onboarding, carrera, resumen, historial y alimentar.
4. `make build-prod` y sube `app-release.aab` a Play Console (empieza por *Prueba interna*).
5. Copia `build/symbols/` a un lugar seguro con el número de versión.
6. La primera vez: agrega a `SECURITY_CERT_HASHES` el hash de Play App Signing, vuelve a generar el `.aab` y súbelo de nuevo.
