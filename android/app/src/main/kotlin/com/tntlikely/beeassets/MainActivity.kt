package com.tntlikely.beeassets

// local_auth 在 Android 上必须用 FlutterFragmentActivity（而非 FlutterActivity），
// 否则 BiometricPrompt 弹不起来 → 指纹识别看似"没反应"。
// 见 https://pub.dev/packages/local_auth#android-integration
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity: FlutterFragmentActivity()
