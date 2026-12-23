# BeeAssets ProGuard / R8 rules
#
# release 打包默认开启 minifyEnabled + shrinkResources。所有不能被 R8 静态识
# 别为可达的代码会被裁掉，需要保留的写在这里。

# ─── Flutter 引擎 ───
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# ─── Drift / sqlite3_flutter_libs ───
-keep class com.simolus.** { *; }

# ─── 通用 Kotlin 反射 / 注解 ───
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod
-keepattributes RuntimeVisibleAnnotations
-keepattributes RuntimeInvisibleAnnotations

# ─── 主 Activity 不能被混淆（启动入口）───
-keep class com.tntlikely.beeassets.MainActivity { *; }

# ─── Google Play Core（Flutter 引擎引用了但 BeeAssets 不用 deferred components）
# Flutter 在 io.flutter.app.FlutterPlayStoreSplitApplication 引用了 Play Core，
# R8 minify 时会找不到这些类报 "Missing class"。我们没用动态模块加载，告诉
# R8 别管这些 missing 即可（保留 Flutter 那个壳类，R8 自己看到 dead code 会
# 优化掉，不会真打包进来）。
-keep class io.flutter.app.FlutterPlayStoreSplitApplication { *; }
-keep class io.flutter.embedding.android.FlutterPlayStoreSplitApplication { *; }
-dontwarn com.google.android.play.core.**
-dontwarn com.google.android.play.**

# ─── 关闭 missing class 警告（Flutter / 三方插件常见）───
-dontwarn io.flutter.embedding.**
