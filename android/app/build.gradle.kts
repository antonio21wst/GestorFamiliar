plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.proyecto_tc"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // --- CAMBIO 1 (Sintaxis KTS) ---
        isCoreLibraryDesugaringEnabled = true
        // --------------------------------
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.proyecto_tc"
        
        // --- CAMBIO 2 (Sintaxis KTS) ---
        minSdk = flutter.minSdkVersion // Se cambió de flutter.minSdkVersion a 21
        // --------------------------------

        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // --- CAMBIO 3 (Sintaxis KTS) ---
        multiDexEnabled = true
        // --------------------------------
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

// --- CAMBIO 4 (Sintaxis KTS) ---
// Se añade el bloque de dependencias con la sintaxis de función
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
// --------------------------------
