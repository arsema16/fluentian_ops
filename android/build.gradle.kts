allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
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
subprojects {
    // Intercepts the android extension instantly as it registers
    extensions.findByName("android")?.let { androidObject ->
        try {
            val method = androidObject.javaClass.getMethod("setCompileSdk", Int::class.javaPrimitiveType)
            method.invoke(androidObject, 36)
        } catch (_: Exception) {
            // Safe fallback if a subproject isn't an Android module
        }
    }
}