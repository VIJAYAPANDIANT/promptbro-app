# Flutter specific rules
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Hive
-keep class com.promptbro.app.** { *; }
-keepattributes *Annotation*
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# Keep Hive adapters
-keep class * extends io.hive.** { *; }

# share_plus
-keep class dev.fluttercommunity.plus.share.** { *; }
