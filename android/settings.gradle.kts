pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        // Google's Maven Central mirror first: repo.maven.apache.org
        // intermittently 429s shared CI IPs and kills the build before
        // Kotlin compiles (measured twice, Dec 2026). Same artifacts.
        maven { url = uri("https://maven-central.storage-download.googleapis.com/maven2") }
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.11.1" apply false
    // 2.4.x is required by LiteRT 2.4.1, whose published Kotlin metadata is
    // 2.4.0. On 2.2.20 the compiler rejects it outright ("actual metadata
    // version is 2.4.0, but the compiler version 2.2.0 can read versions up
    // to 2.2.0"), so the LiteRT dependency and this version move together.
    id("org.jetbrains.kotlin.android") version "2.4.21" apply false
}

include(":app")
