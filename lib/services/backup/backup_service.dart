// BackupService 抽象接口：导出 / 导入加密备份。
//
// 文件格式 (JSON 外壳):
//   {
//     "app": "BeeAssets",
//     "format": "encrypted-envelope-v1",
//     "version": 1,
//     "exportedAt": "ISO",
//     "data": "<base64 of (salt(16)|nonce(12)|ciphertext|tag(16))>"
//   }
//   后缀 .json,iOS/Android 文件 picker 都识别 public.json UTI。
//
// 加密内层:
//   plaintext JSON = { "version": 1, "exportedAt", "assets": [...], "transactions": [...] }
//   AES-256-GCM,密钥 = PBKDF2(password, salt, 100k iters, SHA-256)
//   解密校验 GCM tag 失败 → 抛 BackupDecryptException(密码错或文件损坏)

import 'dart:typed_data';

abstract class BackupService {
  /// 导出当前 DB 全部数据，返回加密字节。
  Future<Uint8List> exportEncrypted(String password);

  /// 解密 + 导入（覆盖现有数据，事务内）。
  Future<void> importEncrypted(Uint8List bytes, String password);
}

class BackupDecryptException implements Exception {
  final String message;
  const BackupDecryptException([this.message = 'decrypt_failed']);
  @override
  String toString() => 'BackupDecryptException: $message';
}

class BackupFormatException implements Exception {
  final String message;
  const BackupFormatException([this.message = 'format_invalid']);
  @override
  String toString() => 'BackupFormatException: $message';
}
