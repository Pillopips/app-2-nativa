import org.jetbrains.compose.desktop.application.dsl.TargetFormat
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    kotlin("multiplatform")
    id("com.android.application")
    id("org.jetbrains.compose")
    id("org.jetbrains.kotlin.plugin.compose")
}

// cada uno lleva su número: `ver` es la del PC
val ver = "0.10.0"
val verAndroid = "0.9.0"

kotlin {
    androidTarget { compilerOptions { jvmTarget.set(JvmTarget.JVM_17) } }
    jvm("desktop") { compilerOptions { jvmTarget.set(JvmTarget.JVM_17) } }
    sourceSets {
        commonMain.dependencies {
            implementation(compose.runtime); implementation(compose.foundation); implementation(compose.ui)
            implementation("org.jetbrains.kotlinx:kotlinx-coroutines-core:1.10.2")
        }
        // Las dos apps corren sobre Java y llaman al mismo motor: el código común va en src/shared y se compila en las dos
        androidMain { kotlin.srcDir("src/shared/kotlin"); dependencies { implementation("androidx.activity:activity-compose:1.10.1"); implementation("androidx.core:core-ktx:1.15.0") } }
        val desktopMain by getting { kotlin.srcDir("src/shared/kotlin"); dependencies { implementation(compose.desktop.currentOs); implementation("org.json:json:20240303"); implementation("org.jetbrains.kotlinx:kotlinx-coroutines-swing:1.10.2") } }
    }
}

android {
    namespace = "com.pillopips.editor2"
    compileSdk = 35
    defaultConfig { applicationId = "com.pillopips.editor2"; minSdk = 29; targetSdk = 35; versionCode = (System.getenv("GITHUB_RUN_NUMBER") ?: "1").toInt(); versionName = verAndroid }
    compileOptions { sourceCompatibility = JavaVersion.VERSION_17; targetCompatibility = JavaVersion.VERSION_17 }
    sourceSets["main"].jniLibs.srcDir("src/androidMain/jniLibs")
    // siempre la misma firma (guardada en el repo): así una versión nueva se instala encima de la anterior sin perder nada
    signingConfigs { create("fija") { storeFile = file("firma.jks"); storePassword = "editor2"; keyAlias = "editor2"; keyPassword = "editor2" } }
    buildTypes { getByName("release") { isMinifyEnabled = false; signingConfig = signingConfigs["fija"] }; getByName("debug") { signingConfig = signingConfigs["fija"] } }
    lint { checkReleaseBuilds = false }
}

compose.desktop {
    application {
        mainClass = "com.pillopips.editor2.MainKt"
        jvmArgs += listOf("-Xmx3g")
        nativeDistributions {
            targetFormats(TargetFormat.Exe)
            modules("jdk.crypto.ec")   // para conectar con GitHub (https)
            packageName = "Editor 2"; packageVersion = ver; vendor = "Pillopips"
            appResourcesRootDir.set(project.layout.projectDirectory.dir("recursos"))
            windows { menu = true; shortcut = true; perUserInstall = true; dirChooser = false; upgradeUuid = "5b0f6c0e-9a53-4a3e-8f0c-2d6e2c7f1e42"; iconFile.set(project.file("icono.ico")) }
        }
    }
}
