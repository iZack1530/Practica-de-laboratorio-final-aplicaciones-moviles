import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // El plugin de Flutter debe aplicarse después del plugin de Android.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firma de producción: se lee android/key.properties (excluido de Git).
// Si el archivo no existe, el modo Release se firma con la llave de depuración
// para que `flutter build apk --release` funcione en cualquier equipo.
val archivoFirma = rootProject.file("key.properties")
val propiedadesFirma = Properties()
if (archivoFirma.exists()) {
    FileInputStream(archivoFirma).use { propiedadesFirma.load(it) }
}

android {
    namespace = "com.ecotrack.rutasegura"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Requerido por flutter_local_notifications (APIs java.time en Android antiguos).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.ecotrack.rutasegura"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (archivoFirma.exists()) {
                keyAlias = propiedadesFirma.getProperty("keyAlias")
                keyPassword = propiedadesFirma.getProperty("keyPassword")
                storeFile = file(propiedadesFirma.getProperty("storeFile"))
                storePassword = propiedadesFirma.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (archivoFirma.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
