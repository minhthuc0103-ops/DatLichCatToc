import 'package:material_ui/material_ui.dart';

Future<bool> confirmDelete(BuildContext context, String name) =>
    confirmAction(context, title: 'Xoá "$name"?', action: 'Xoá');

Future<bool> confirmAction(BuildContext context,
        {required String title, required String action}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Giữ lại'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
