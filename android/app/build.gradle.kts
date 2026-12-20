import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val keyProps = Properties()
val keyFile  = rootProject.file("key.properties")
if (keyFile.exists()) keyProps.load(FileInputStream(keyFile))

android {
    namespace  = "com.forgelinelabs.signforge"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    signingConfigs {
        create("release") {
            keyAlias    = keyProps["keyAlias"]    as String? ?: ""
            keyPassword = keyProps["keyPassword"] as String? ?: ""
            storeFile   = keyProps["storeFile"]?.let { file(it as String) }
            storePassword = keyProps["storePassword"] as String? ?: ""
        }
    }

    defaultConfig {
        applicationId = "com.forgelinelabs.signforge"
        minSdk    = 26
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            isMinifyEnabled   = true
            isShrinkResources = true
            signingConfig     = signingConfigs.getByName("release")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }

    lint {
        checkReleaseBuilds = false
        abortOnError = false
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
