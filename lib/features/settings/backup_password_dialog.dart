import 'package:flutter/material.dart';

import '../../app/theme/app_text.dart';
import '../../services/backup_crypto.dart';

/// 백업 비밀번호 창 (설계 25 2.2절). [confirm]이면 내보내기용(확인 칸 + 안내), 아니면 복원용 한 칸.
/// 취소하면 null. 비밀번호는 돌려주기만 하고 어디에도 저장하지 않는다.
Future<String?> askBackupPassword(BuildContext context, {required bool confirm}) =>
    showDialog<String>(context: context, builder: (_) => BackupPasswordDialog(confirm: confirm));

class BackupPasswordDialog extends StatefulWidget {
  const BackupPasswordDialog({super.key, required this.confirm});

  final bool confirm;

  @override
  State<BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<BackupPasswordDialog> {
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();

  @override
  void dispose() {
    _pw.dispose();
    _pw2.dispose();
    super.dispose();
  }

  bool get _valid => widget.confirm ? _pw.text.length >= minBackupPasswordLength && _pw.text == _pw2.text : _pw.text.isNotEmpty;

  void _submit() {
    if (_valid) Navigator.of(context).pop(_pw.text);
  }

  @override
  Widget build(BuildContext context) {
    final mismatch = widget.confirm && _pw2.text.isNotEmpty && _pw.text != _pw2.text;
    return AlertDialog(
      title: Text(widget.confirm ? '백업 비밀번호 정하기' : '백업 비밀번호', style: AppText.sheetTitle.copyWith(fontSize: 18)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.confirm) ...[
              Text('비밀번호를 잊으면 이 백업은 복원할 수 없어요. 앱은 비밀번호를 저장하지 않아요.', style: AppText.label),
              const SizedBox(height: 12),
            ],
            TextField(
              key: const ValueKey('backup-pw'),
              controller: _pw,
              autofocus: true,
              obscureText: true,
              enableSuggestions: false,
              autocorrect: false,
              decoration: InputDecoration(hintText: widget.confirm ? '$minBackupPasswordLength자 이상' : '내보낼 때 정한 비밀번호'),
              onChanged: (_) => setState(() {}),
              onSubmitted: widget.confirm ? null : (_) => _submit(),
            ),
            if (widget.confirm)
              TextField(
                key: const ValueKey('backup-pw2'),
                controller: _pw2,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(hintText: '한 번 더', errorText: mismatch ? '비밀번호가 서로 달라요' : null),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('취소')),
        TextButton(
          key: const ValueKey('backup-pw-ok'),
          onPressed: _valid ? _submit : null,
          child: Text(widget.confirm ? '암호화해서 저장' : '확인'),
        ),
      ],
    );
  }
}
