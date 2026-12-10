allprojects {
    repositories {
        google()
        mavenCentral()
    }
    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = "17"
        targetCompatibility = "17"
        options.compilerArgs.add("-Xlint:-options")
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

rootProject.extra["compileSdkVersion"] = 36
rootProject.extra["targetSdkVersion"] = 36

fun resolveFlutterTargetAbis(root: Project): List<String> {
    val abiMap = mapOf(
        "android-arm" to "armeabi-v7a",
        "android-arm64" to "arm64-v8a",
        "android-x64" to "x86_64",
        "android-x86" to "x86",
    )
    val rawPlatforms = root.findProperty("target-platform")?.toString().orEmpty()
    val mapped = rawPlatforms
        .split(",")
        .mapNotNull { abiMap[it.trim()] }
        .distinct()
    return if (mapped.isNotEmpty()) mapped else listOf("armeabi-v7a", "arm64-v8a", "x86_64")
}

fun configureLibraryAbis(p: Project, targetAbis: List<String>) {
    val ext = p.extensions.findByName("android") ?: return
    try {
        val defaultConfig = ext.javaClass.getMethod("getDefaultConfig").invoke(ext)
        val ndk = defaultConfig.javaClass.getMethod("getNdk").invoke(defaultConfig)
        @Suppress("UNCHECKED_CAST")
        val abiFilters = ndk.javaClass.getMethod("getAbiFilters").invoke(ndk) as? MutableSet<String>
            ?: return
        if (abiFilters.isEmpty()) {
            abiFilters.addAll(targetAbis)
        }
    } catch (_: Exception) {
    }
}

subprojects {
    if (project.name != "app") {
        val targetAbis = resolveFlutterTargetAbis(rootProject)
        val configureCompileSdk: (Project) -> Unit = { p ->
            p.extensions.findByName("android")?.let { ext ->
                val method = ext.javaClass.methods.firstOrNull { 
                    (it.name == "compileSdkVersion" || it.name == "setCompileSdk") && 
                    it.parameterCount == 1 && 
                    (it.parameterTypes[0] == Int::class.javaPrimitiveType || it.parameterTypes[0] == java.lang.Integer::class.java)
                }
                method?.invoke(ext, 36)
            }
        }
        pluginManager.withPlugin("com.android.library") {
            configureLibraryAbis(project, targetAbis)
        }
        if (state.executed) {
            configureCompileSdk(project)
            configureLibraryAbis(project, targetAbis)
        } else {
            afterEvaluate {
                configureCompileSdk(project)
                configureLibraryAbis(project, targetAbis)
            }
        }
    }
}

subprojects {
    tasks.configureEach {
        if (name.contains("verify") && name.contains("Resources")) {
            enabled = false
        }
        if (name.contains("AarMetadata") || name.lowercase().contains("aarmetadata")) {
            enabled = false
        }
    }
}

tasks.configureEach {
    if (name.contains("AarMetadata") || name.lowercase().contains("aarmetadata")) {
        enabled = false
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
