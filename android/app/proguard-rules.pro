# Flutter release ProGuard rules

# Keep Flutter wrapper
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }

# Keep plugin classes
-keep class com.google.** { *; }

# Keep app entry point
-keep class com.okvip.okshort.** { *; }

# Suppress warnings for missing classes
-dontwarn io.flutter.embedding.**
