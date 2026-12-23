# Suppress missing platform classes for older plugins & Flutter deferred components
-dontwarn android.window.BackEvent
-dontwarn java.lang.invoke.StringConcatFactory
-dontwarn com.google.android.play.core.**

# Flutter core
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep MainActivity
-keep class com.asdevelopments.goalpulse.** { *; }

# AdMob / Google Mobile Ads
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.ads.** { *; }

# Firebase & FCM
-keep class com.google.firebase.** { *; }
-keepattributes Signature
-keepattributes *Annotation*

# Local Notifications & Gson (required for scheduled notification serialization)
-keep class com.dexterous.** { *; }
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken

# WorkManager
-keep class * extends androidx.work.Worker
-keep class * extends androidx.work.ListenableWorker
-keepnames class * extends androidx.work.ListenableWorker
-keep class androidx.work.WorkerParameters
-keep class dev.fluttercommunity.workmanager.** { *; }

# WebView / InAppWebView
-keep class com.pichillilorenzo.flutter_inappwebview.** { *; }
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
