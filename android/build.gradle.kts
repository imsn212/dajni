import com.android.build.gradle.LibraryExtension
import org.gradle.api.tasks.Delete
import org.gradle.api.file.Directory
import org.gradle.api.tasks.compile.JavaCompile

// -----------------------------
// مستودعات المشاريع
// -----------------------------
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// -----------------------------
// تعديل buildDir للمشروع كله
// -----------------------------
val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

// تعديل buildDir لكل subproject
subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

// -----------------------------
// تعديل namespace لمكتبة isar_flutter_libs بطريقة آمنة
// -----------------------------
subprojects {
    afterEvaluate {
        if (plugins.hasPlugin("com.android.library")) {
            extensions.configure<LibraryExtension> {
                compileSdk = 36
            }
        }
    }

    tasks.withType<JavaCompile>().configureEach {
        options.compilerArgs.add("-Xlint:-options")
    }

    if (name == "isar_flutter_libs") {
        plugins.withId("com.android.library") {
            extensions.configure<LibraryExtension> {
                namespace = "dev.isar.isar_flutter_libs"
            }
            println("Successfully injected namespace for $name")
        }
    }
}

// -----------------------------
// مهمة تنظيف المشروع
// -----------------------------
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
