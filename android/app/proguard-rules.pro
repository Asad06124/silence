# Flutter engine and plugins
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# Firebase core and messaging
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
-keep class com.google.firebase.messaging.FirebaseMessagingService
-keep class com.google.firebase.iid.FirebaseInstanceIdService

# Kotlin coroutines and AndroidX
-keep class kotlinx.coroutines.** { *; }
-dontwarn kotlinx.coroutines.**
-keep class androidx.lifecycle.** { *; }
-dontwarn androidx.lifecycle.**

# Desugar JDK backports
-keep class j$.util.** { *; }
-dontwarn j$.util.**

# Your app's main activity
-keep class com.jexusdeveloper.silence.MainActivity { *; }

# Optional: keep your Application class if customized
# -keep class com.jexusdeveloper.silence.YourApplicationClass { *; }

# Prevent obfuscation of model classes (if using JSON mapping)
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

