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
        isCoreLibraryDesugaringEnabled = true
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

// A validação própria também alcança variantes sem assinatura pronta.
for (variant in listOf("Dev", "Homolog", "Prod")) {
    val releaseGuard = tasks.register(
        "validate${variant}ReleaseConfiguration"
    ) {
        doLast {
            check(signingFile.exists()) {
                "Configure android/key.properties."
            }
            val keys = listOf("keyAlias", "keyPassword",
                "storeFile", "storePassword")
            check(keys.all {
                !signingProperties.getProperty(it).isNullOrBlank()
            }) { "Complete as propriedades de assinatura." }
            val path = signingProperties.getProperty("storeFile")
            check(file(path).isFile) { "Keystore não encontrado." }
            if (variant == "Prod") {
                check(!distributionId.startsWith("com.example.")) {
                    "Defina nobankApplicationId para prod."
                }
            }
        }
    }
    tasks.configureEach {
        val artifactTask = listOf(
            "assemble", "bundle", "package", "validateSigning"
        ).any { name.startsWith(it) }
        if (artifactTask && name.contains("${variant}Release")) {
            dependsOn(releaseGuard)
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}
flutter { source = "../.." }
