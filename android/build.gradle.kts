allprojects {
    repositories {
        google()
        mavenCentral()
    }
    // Preserved local customization (from the previous Groovy root
    // build): keep the Java 17 compiler quiet about the bootstrap
    // classpath and never let warnings fail plugin builds.
    afterEvaluate {
        tasks.withType<JavaCompile>().configureEach {
            options.compilerArgs.add("-Xlint:-options")
            options.compilerArgs.remove("-Werror")
        }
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

// Template-upgrade alignment: several plugins still default their
// Kotlin target to 1.8 while AGP 9 compiles their Java at 11+, which
// Gradle rejects as inconsistent JVM targets. Pin every subproject
// to Java/Kotlin 17 so the plugin builds agree.
subprojects {
    // No afterEvaluate here: evaluationDependsOn(":app") can evaluate
    // subprojects before this block runs. configureEach is lazy and
    // applies when the compile tasks are realized.
    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = JavaVersion.VERSION_17.toString()
        targetCompatibility = JavaVersion.VERSION_17.toString()
    }
    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
        compilerOptions {
            jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
        }
    }
    // AGP binds the JavaCompile tasks to the android extension, so
    // the task-level setting above is overridden; pin the extension
    // itself on every library subproject instead.
}

// AGP binds the JavaCompile tasks to the android extension, and old
// plugins set their own compileOptions (1.8) during their evaluation.
// Re-pin the extension after each subproject's own evaluation (the
// state guard covers any project the plugin loader evaluated early).
subprojects {
    if (!state.executed) {
        afterEvaluate {
            // Old plugins still pin compileSdk 31, which AGP 9 rejects
            // when their dependencies require API 34+. Align every
            // library with the app's compileSdk.
            val appCompileSdk = rootProject.project(":app").extensions
                .findByType(com.android.build.api.dsl.ApplicationExtension::class.java)
                ?.compileSdk ?: 36
            extensions
                .findByType(com.android.build.api.dsl.LibraryExtension::class.java)
                ?.apply {
                    compileSdk = appCompileSdk
                    compileOptions {
                        sourceCompatibility = JavaVersion.VERSION_17
                        targetCompatibility = JavaVersion.VERSION_17
                    }
                }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
