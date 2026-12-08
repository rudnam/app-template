// The phone's copy of the server's notes, and the changes made on the phone not sent yet (Room).
plugins {
    alias(libs.plugins.apptemplate.android.library)
    alias(libs.plugins.apptemplate.android.room)
    alias(libs.plugins.apptemplate.hilt)
}

android { namespace = "com.rudnam.apptemplate.core.database" }

dependencies {
    api(project(":core:model"))
    implementation(libs.kotlinx.coroutines.android)
}
