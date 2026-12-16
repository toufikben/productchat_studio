import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}

val signingPropertiesFile = rootProject.file("key.properties")
val signingProperties = Properties()
if (signingPropertiesFile.exists()) {
    signingProperties.load(FileInputStream(signingPropertiesFile))
}
val requestedReleaseBuild = gradle.startParameter.taskNames.any {
    it.contains("Release", ignoreCase = true)
}
if (requestedReleaseBuild && !signingPropertiesFile.exists()) {
    throw GradleException(
        "Release signing is not configured. Create android/key.properties locally; " +
            "never commit it or the keystore."
    )
}

android {
    namespace = "com.productchat.aiphotostudio"
    compileSdk = 36
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.productchat.aiphotostudio"
        minSdk = 24
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Every on-device model in this app is arm64-only, and so is every
        // Android device that can hold a 114MB graph in memory. Shipping armeabi-v7a
        // and x86 copies of the ONNX Runtime doubled the native payload for no
        // reachable user: a 32-bit device cannot allocate the session anyway.
        ndk {
            abiFilters += listOf("arm64-v8a")

            // The verification emulator in CI is x86_64, and an arm64-only APK
            // cannot install there. This is opt-in through an env var rather
            // than a permanent filter so a shipped artifact is still arm64
            // only: only `emulator-verify.yml` sets it, and only on the debug
            // build that never leaves CI.
            if (System.getenv("WITH_X86_64") == "true") {
                abiFilters += "x86_64"
            }
        }
    }

    signingConfigs {
        create("release") {
            if (signingPropertiesFile.exists()) {
                keyAlias = signingProperties["keyAlias"] as String
                keyPassword = signingProperties["keyPassword"] as String
                storeFile = file(signingProperties["storeFile"] as String)
                storePassword = signingProperties["storePassword"] as String
            }
        }
    }

    // Keep model artifacts uncompressed when bundled in future builds.
    androidResources {
        noCompress += "onnx"
    }

    packaging {
        resources {
            excludes += setOf("META-INF/DEPENDENCIES", "META-INF/LICENSE")
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

dependencies {
    implementation("com.microsoft.onnxruntime:onnxruntime-android:1.19.0")

    // LiteRT `CompiledModel`: the GPU/NPU path for the `.tflite` artifacts
    // (NAFNet, EDSR, M-LSD, UniSal, depth, OCR). 2.4.1 is the current release;
    // the GPU delegate moved into its own artifact at 2.3.0, so it has to be
    // pinned to the exact same version or the native linker rejects the pair.
    implementation("com.google.ai.edge.litert:litert:2.4.1")
    implementation("com.google.ai.edge.litert:litert-gpu:2.4.1")

    implementation("androidx.core:core-ktx:1.13.1")
}

flutter {
    source = "../.."
}

kotlin {
    jvmToolchain(17)
}
