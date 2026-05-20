# Flutter default rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Keep SQLDelight
-keep class org.junit.** { *; }
-keepclassmembers class * extends java.lang.Exception {
    $jacocoData *;
}

# Keep model classes (add your model classes here)
-keep class lib.models.** { *; }
-keep class lib.data.models.** { *; }

# If you use SQLite, keep sqflite
-keep class com.tekartik.sqflite.** { *; }

# Keep url_launcher
-keep class io.flutter.plugins.urllauncher.** { *; }

# Proguard will remove unused code, but may break some runtime reflections
# Add rules here as needed for your specific dependencies

# Google Play Core (required for Flutter embedding)
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**
