// File: android/settings.gradle.kts

pluginManagement {
    val flutterSdkPath = run {
        val properties = java.util.Properties()
        val localPropertiesFile = file("local.properties")
        if (localPropertiesFile.exists()) {
            localPropertiesFile.inputStream().use { properties.load(it) }
        }
        val flutterSdkPath = properties.getProperty("flutter.sdk")
        require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
        flutterSdkPath
    }

    includeBuild(flutterSdkPath + "/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

// NOTE: The regenerated project may use Groovy (.gradle) instead of .kts.
// We will assume .kts for now. The plugins block below will be automatically
// populated by `flutter create`. The important part is dependencyResolutionManagement.
plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.4.1" apply false
    id("org.jetbrains.kotlin.android") version "1.9.23" apply false
}


include(":app")

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.PREFER_SETTINGS)
    repositories {
        google()
        mavenCentral()

        // <<<--- THIS IS THE CRITICAL FIX ---
        // This explicitly adds the local repository where the Flutter engine artifacts
        // (like io.flutter:arm64_v8a_release) are stored. This forces Gradle to find them.
        maven {
            url = uri(System.getProperty("user.home") + "/.m2/repository")
        }
        maven {
            url = uri(System.getenv("FLUTTER_ROOT") + "/bin/cache/artifacts/engine/android-arm64-release/")
        }
        maven {
            url = uri(System.getenv("FLUTTER_ROOT") + "/bin/cache/artifacts/engine/android-x64-release/")
        }
        maven {
            url = uri(System.getenv("FLUTTER_ROOT") + "/bin/cache/artifacts/engine/android-x86-release/")
        }
    }
}