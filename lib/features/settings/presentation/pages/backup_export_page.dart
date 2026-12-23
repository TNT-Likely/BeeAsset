// 备份导出页：密码 + 确认密码 → 创建加密备份 → 让用户选保存位置。
//
// 备份导出 / 导入对所有人免费开放。导出与恢复自己的数据是本地优先应用的
// 底线能力，不应该绑定订阅（曾为 Pro 专属，随项目转为免费开源解除）。

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../services/backup/backup_providers.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';

class BackupExportPage extends ConsumerStatefulWidget {
  const BackupExportPage({super.key});

  @override
  ConsumerState<BackupExportPage> createState() => _BackupExportPageState();
}

class _BackupExportPageState extends ConsumerState<BackupExportPage> {
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _pw.dispose();
    _pw2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_pw.text.length < 6) {
      setState(() => _error = l10n.backupPasswordTooShort);
      return;
    }
    if (_pw.text != _pw2.text) {
      setState(() => _error = l10n.backupPasswordMismatch);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final bytes =
          await ref.read(backupServiceProvider).exportEncrypted(_pw.text);
      // 默认存 app documents 目录，让用户再用 file_picker 分享
      final dir = await getApplicationDocumentsDirectory();
      final n = DateTime.now();
      // 简短文件名:bee-YYYYMMDD-HHmm.json (22 chars)。后缀 .json 让 iOS/
      // Android 文件 picker 正常识别 public.json UTI,而非未注册的 .bee。
      // 内容仍是加密 envelope(JSON 外壳 + base64 binary,加密强度不变)。
      String two(int v) => v.toString().padLeft(2, '0');
      final stamp =
          '${n.year}${two(n.month)}${two(n.day)}-${two(n.hour)}${two(n.minute)}';
      final fileName = 'bee-$stamp.json';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);
      if (!mounted) return;
      BeeToast.success(context, l10n.backupExportSuccess);
      // 分享 / 另存
      await FilePicker.platform.saveFile(
        dialogTitle: l10n.backupExportCreate,
        fileName: fileName,
        bytes: bytes,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = l10n.backupExportFailed);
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
          l10n.backupExportTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: _buildExportForm(context, l10n, colors),
    );
  }

  Widget _buildExportForm(
    BuildContext context,
    AppLocalizations l10n,
    BeeColors colors,
  ) {
    return ListView(
      padding: const EdgeInsets.all(BeeSpacing.lg),
      children: [
        Text(
          l10n.backupExportHint,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: colors.ink3, height: 1.5),
        ),
        const SizedBox(height: BeeSpacing.xl),
        TextField(
          controller: _pw,
          obscureText: true,
          decoration: InputDecoration(
            labelText: l10n.backupExportPasswordLabel,
          ),
        ),
        const SizedBox(height: BeeSpacing.md),
        TextField(
          controller: _pw2,
          obscureText: true,
          decoration: InputDecoration(
            labelText: l10n.backupExportPasswordConfirm,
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
        BeeButton(
          label: _busy ? '...' : l10n.backupExportCreate,
          fullWidth: true,
          onPressed: _busy ? null : _submit,
        ),
      ],
    );
  }
}
