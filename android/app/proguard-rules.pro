-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# Google Play billing (in_app_purchase)
-keep class com.google.android.play.** { *; }
-keep class com.android.billingclient.** { *; }
-dontwarn com.android.billingclient.**

# sqflite
-keep class io.flutter.plugins.sqflite.** { *; }

# file_picker / share_plus
-keep class com.mr.flutter.plugin.filepicker.** { *; }
-keep class dev.fluttercommunity.plus.share.** { *; }

# flutter_local_notifications
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# in_app_review
-keep class com.google.android.play.core.review.** { *; }
-keep class com.google.android.play.core.tasks.** { *; }

# image_picker
-keep class io.flutter.plugins.imagepicker.** { *; }

# pdf / printing
-keep class com.github.didier_durand.** { *; }

# permission_handler
-keep class com.baseflow.permissionhandler.** { *; }

# Keep serializable data classes intact
-keepclassmembers class * implements java.io.Serializable { *; }

# R8 / Kotlin
-dontwarn kotlin.**
-keep class kotlin.** { *; }

# Google GMS annotations (in_app_review Play Core KTX)
-dontwarn com.google.android.gms.common.annotation.NoNullnessRewrite

# Reduce R8 memory: keep ads SDK classes to avoid deep analysis
-keep class com.google.ads.** { *; }
-keep class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.gms.ads.**
-dontwarn com.google.ads.**