// 备份导入页：选文件 + 输入密码 → 解密 + 覆盖导入。

import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../services/backup/backup_providers.dart';
import '../../../../services/backup/backup_service.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';

class BackupImportPage extends ConsumerStatefulWidget {
  const BackupImportPage({super.key});

  @override
  ConsumerState<BackupImportPage> createState() => _BackupImportPageState();
}

class _BackupImportPageState extends ConsumerState<BackupImportPage> {
  final _pw = TextEditingController();
  Uint8List? _bytes;
  String? _fileName;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _pw.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final l10n = AppLocalizations.of(context);
    // FileType.any：避免 iOS/Android 对自定义 .bee 后缀过滤不一致导致导不
    // 进来。备份文件解密时会自己校验 magic bytes / 格式，选错文件会报错
    // BackupFormatException，比让 FilePicker 灰掉好。
    final res = await FilePicker.platform.pickFiles(
      dialogTitle: l10n.backupImportSelect,
      type: FileType.any,
      withData: true,
    );
    if (res == null || res.files.isEmpty) return;
    final f = res.files.single;
    final bytes =
        f.bytes ?? (f.path != null ? await File(f.path!).readAsBytes() : null);
    if (bytes == null) return;
    setState(() {
      _bytes = bytes;
      _fileName = f.name;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_bytes == null) {
      setState(() => _error = l10n.backupImportSelect);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(backupServiceProvider).importEncrypted(_bytes!, _pw.text);
      if (!mounted) return;
      BeeToast.success(context, l10n.backupImportSuccess);
      Navigator.of(context).pop();
    } on BackupDecryptException {
      // 密码错或文件被篡改 — 通常是密码,提示用户重试。
      if (mounted) {
        setState(() => _error = l10n.backupImportFailedPassword);
      }
    } on BackupFormatException {
      // JSON 外壳 / base64 / 内层 schema 不对 — 通常是选错了非备份文件。
      if (mounted) {
        setState(() => _error = l10n.backupImportFailedFormat);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = l10n.backupImportFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    return BeeScaffold(
      appBar: AppBar(
        title: Text(
          l10n.backupImportTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(BeeSpacing.lg),
        children: [
          Text(
            l10n.backupImportHint,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: colors.ink3, height: 1.5),
          ),
          const SizedBox(height: BeeSpacing.lg),

          // 选文件
          InkWell(
            onTap: _pickFile,
            borderRadius: BorderRadius.circular(BeeRadius.r2),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: BeeSpacing.lg,
                vertical: BeeSpacing.md,
              ),
              decoration: BoxDecoration(
                color: colors.surface2,
                borderRadius: BorderRadius.circular(BeeRadius.r2),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.folder_open_outlined,
                    size: BeeIconSize.md,
                    color: colors.ink3,
                  ),
                  const SizedBox(width: BeeSpacing.sm),
                  Expanded(
                    child: Text(
                      _fileName ?? l10n.backupImportSelect,
                      style: TextStyle(color: colors.ink2),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: BeeIconSize.sm,
                    color: colors.ink4,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: BeeSpacing.md),
          TextField(
            controller: _pw,
            obscureText: true,
            decoration: InputDecoration(
              labelText: l10n.backupImportPasswordLabel,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: BeeSpacing.md),
            Text(
              _error!,
              style: TextStyle(color: colors.red),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: BeeSpacing.xl),
          // 解密阶段(后台 isolate 跑 KDF + AES-GCM)在按钮上同时显示 spinner
          // + "正在解密…" 文案,user 直接看到操作仍在进行。
          BeeButton(
            label: _busy ? l10n.backupImportLoading : l10n.backupImportConfirm,
            fullWidth: true,
            loading: _busy,
            onPressed: _busy ? null : _submit,
          ),
        ],
      ),
    );
  }
}
