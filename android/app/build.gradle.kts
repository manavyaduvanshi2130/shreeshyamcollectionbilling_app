plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// ============================================================
// FOR PLAY STORE UPLOAD - UPDATE THESE VALUES MANUALLY
// ============================================================
// Replace these placeholder values with your actual keystore credentials:
//
// 1. KEYSTORE_PASSWORD = Your keystore password
// 2. KEY_ALIAS = Your key alias name (check with: keytool -list -keystore upload-keystore.jks)
// 3. KEY_PASSWORD = Your key password (usually same as keystore password)
// 4. APPLICATION_ID = Your unique package name for Play Store
// 5. APP_NAME = Your app name for Play Store
// ============================================================

// NOTE: In local.properties or keystore.properties, add:
// keystore.password=YOUR_PASSWORD
// keystore.key.alias=YOUR_ALIAS
// keystore.key.password=YOUR_PASSWORD

android {
    namespace = "com.shreeshyam.billcollection"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.shreeshyam.billcollection"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Signing configuration for release build
    signingConfigs {
        create("release") {
            // UPDATE THESE WITH YOUR ACTUAL VALUES:
            // keystoreFile = file("../upload-keystore.jks")
            // storePassword = "YOUR_KEYSTORE_PASSWORD"
            // keyAlias = "YOUR_KEY_ALIAS"
            // keyPassword = "YOUR_KEY_PASSWORD"
            
            // Placeholder values - UPDATE MANUALLY BEFORE UPLOAD TO PLAY STORE:
            // TODO: Replace with actual keystore password
            storeFile = file("../upload-keystore.jks")
            storePassword = "Rahul@2130"
            keyAlias = "upload"
            keyPassword = "Rahul@2130"
        }
    }

    buildTypes {
        release {
            // Use the release signing config
            signingConfig = signingConfigs.getByName("release")
            // Enable ProGuard for release builds
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter {
    source = "../.."
}
