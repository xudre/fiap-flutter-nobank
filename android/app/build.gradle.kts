import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val signingProperties = Properties()
val signingFile = rootProject.file("key.properties")
if (signingFile.exists()) {
    signingFile.inputStream().use { signingProperties.load(it) }
}
val distributionId = providers.gradleProperty("nobankApplicationId")
    .getOrElse("com.example.nobank_app")

android {
    namespace = "com.example.nobank_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    defaultConfig {
        applicationId = distributionId
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
    flavorDimensions += "environment"
    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
        }
        create("homolog") {
            dimension = "environment"
            applicationIdSuffix = ".homolog"
        }
        create("prod") { dimension = "environment" }
    }
    signingConfigs {
        create("upload") {
            if (signingFile.exists()) {
                keyAlias = signingProperties.getProperty("keyAlias")
                keyPassword = signingProperties.getProperty("keyPassword")
                signingProperties.getProperty("storeFile")
                    ?.takeIf { it.isNotBlank() }
                    ?.let { storeFile = file(it) }
                storePassword = signingProperties.getProperty("storePassword")
            }
        }
    }
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("upload")
        }
    }
}

// O bloqueio é aplicado às tarefas da variante, sem impedir debug ou IDE sync.
tasks.configureEach {
    if (name.startsWith("validateSigning") && name.endsWith("Release")) {
        doFirst {
            check(signingFile.exists()) {
                "Configure android/key.properties antes do release."
            }
            check(listOf("keyAlias", "keyPassword", "storeFile", "storePassword")
                .all { !signingProperties.getProperty(it).isNullOrBlank() }) {
                "A configuração de assinatura está incompleta."
            }
            if (name.contains("Prod")) {
                check(!distributionId.startsWith("com.example.")) {
                    "Defina nobankApplicationId com um identificador sob seu controle."
                }
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}
flutter { source = "../.." }
