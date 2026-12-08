// Signing in: email and password, a new account, Google (in the phone's browser), and the demo.
plugins {
    alias(libs.plugins.apptemplate.android.feature)
}

android { namespace = "com.rudnam.apptemplate.feature.signin" }

dependencies {
    implementation(libs.androidx.browser)
    testImplementation(libs.robolectric)
    testImplementation(libs.androidx.navigation.testing)
}
