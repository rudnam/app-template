// Small things every layer shares: coroutine dispatchers, the app-wide scope and the clock.
plugins {
    alias(libs.plugins.apptemplate.android.library)
    alias(libs.plugins.apptemplate.hilt)
}

android { namespace = "com.rudnam.apptemplate.core.common" }

dependencies {
    implementation(libs.kotlinx.coroutines.android)
}
