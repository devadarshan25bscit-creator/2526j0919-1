# Keep Flutter engine and plugin entry points intact under R8 minification.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class com.formly.formly.** { *; }

# Suppress optional Play Core deferred-components warnings not used by Formly.
-dontwarn com.google.android.play.core.**
