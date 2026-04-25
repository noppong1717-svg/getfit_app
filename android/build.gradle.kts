// android/build.gradle.kts

// ✅ 1. เพิ่ม Plugins ตรงนี้ครับ
plugins {
    // อันเดิมที่มีอยู่แล้ว (ถ้ามี)
    // id("com.android.application") version "8.1.0" apply false
    // id("com.android.library") version "8.1.0" apply false
    // id("org.jetbrains.kotlin.android") version "1.8.22" apply false
    
    // 🔥 เพิ่มบรรทัดนี้ เพื่อให้รู้จัก google-services
    id("com.google.gms.google-services") version "4.4.0" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}