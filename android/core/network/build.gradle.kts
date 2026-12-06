// The server's API (the API table in the repository's README.md): requests, answers, and signing them in as the app.
plugins {
    alias(libs.plugins.apptemplate.android.library)
    alias(libs.plugins.apptemplate.hilt)
    alias(libs.plugins.kotlin.serialization)
}

/**
 * The server the app talks to: apptemplate.server in gradle.properties, or
 * -Papptemplate.server=https://… for another (a local server, say).
 */
val server: String = providers.gradleProperty("apptemplate.server").orNull ?: error("apptemplate.server is missing from gradle.properties")

android {
    namespace = "com.rudnam.apptemplate.core.network"
    buildFeatures.buildConfig = true
    defaultConfig {
        buildConfigField("String", "SERVER", "\"${server.trimEnd('/')}\"")
    }
}

dependencies {
    api(project(":core:model"))
    implementation(project(":core:datastore"))
    implementation(libs.kotlinx.coroutines.android)
    api(libs.kotlinx.serialization.json)
    api(libs.retrofit.core)
    implementation(libs.retrofit.kotlinx.serialization)
    api(libs.okhttp)
    implementation(libs.androidx.core.ktx)
}
