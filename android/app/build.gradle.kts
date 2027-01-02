import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firma de release: android/key.properties (fuera del repo, ver key.properties.example).
val releaseKeystoreFile = rootProject.file("key.properties")
val releaseKeystore = Properties().apply {
    if (releaseKeystoreFile.exists()) {
        FileInputStream(releaseKeystoreFile).use { load(it) }
    }
}
val releaseKeystoreKeys = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
val missingReleaseKeys = if (releaseKeystoreFile.exists()) {
    releaseKeystoreKeys.filter { releaseKeystore.getProperty(it).isNullOrBlank() }
} else {
    releaseKeystoreKeys
}
val hasReleaseKeystore = missingReleaseKeys.isEmpty()

android {
    namespace = "com.ultrang.tracknner"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        // Para el nombre visible por tipo de build (`app_name`).
        resValues = true
    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.ultrang.tracknner"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
        // Nombre visible; debug lo cambia para distinguirla en el teléfono.
        resValue("string", "app_name", "Tracknner")
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = file(releaseKeystore.getProperty("storeFile"))
                storePassword = releaseKeystore.getProperty("storePassword")
                keyAlias = releaseKeystore.getProperty("keyAlias")
                keyPassword = releaseKeystore.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        debug {
            // Convive con la versión de producción en el mismo teléfono.
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "Tracknner Dev")
        }
        release {
            if (hasReleaseKeystore) {
                signingConfig = signingConfigs.getByName("release")
            }
            // R8: reduce y ofusca el código Java/Kotlin y quita recursos sin uso.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // flutter_local_notifications usa APIs de java.time en Android viejos.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")

    // integration_test pulls androidx.test with open ranges into the app runtime;
    // align it with the androidTest versions so consistent resolution passes.
    constraints {
        implementation("androidx.test:runner:1.7.0")
        implementation("androidx.test:rules:1.7.0")
    }

    androidTestImplementation("androidx.test:runner:1.7.0")
    androidTestImplementation("androidx.test:rules:1.7.0")
}

// Sin key.properties completo, debug y e2e funcionan igual; solo el empaquetado
// de release (APK o App Bundle) se detiene y explica qué falta.
val releaseSigningProblem = if (hasReleaseKeystore) {
    null
} else if (!releaseKeystoreFile.exists()) {
    "No se encontró android/key.properties. Cópialo de android/key.properties.example " +
        "y complétalo (ver .docs/release/production-build.md)."
} else {
    "A android/key.properties le faltan: ${missingReleaseKeys.joinToString(", ")}."
}

tasks.matching { it.name == "packageRelease" || it.name == "signReleaseBundle" }
    .configureEach {
        doFirst {
            releaseSigningProblem?.let { throw GradleException("Firma de release: $it") }
        }
    }
