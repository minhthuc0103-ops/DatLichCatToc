import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../auth_controller.dart';
import '../../models/account.dart';
import '../../widgets/form_submit.dart';

/// Chủ tiệm xem tài khoản và đổi quyền khách / thợ / chủ tiệm.
class ManageAccountsScreen extends StatelessWidget {
  const ManageAccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final barbers = AppScope.of(context).barbers;

    String describe(Account a) {
      final barber = barbers.where((b) => b.id == a.barberId).firstOrNull;
      return '${a.phone}, ${a.role.label}'
          '${barber == null ? '' : ' (${barber.name})'}';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Phân quyền tài khoản')),
      body: ListView(
        children: [
          for (final a in auth.accounts)
            ListTile(
              title: Text(a.name),
              subtitle: Text(describe(a)),
              trailing: a.id == auth.currentUser?.id
                  ? const Text('Bạn')
                  : const Icon(Icons.edit),
              onTap: a.id == auth.currentUser?.id
                  ? null
                  : () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => _RoleForm(account: a))),
            ),
        ],
      ),
    );
  }
}

class _RoleForm extends StatefulWidget {
  const _RoleForm({required this.account});

  final Account account;

  @override
  State<_RoleForm> createState() => _RoleFormState();
}

class _RoleFormState extends State<_RoleForm> with FormSubmit {
  late Role _role = widget.account.role;
  late String? _barberId = widget.account.barberId;

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final barbers = AppScope.of(context).barbers;

    return FormPage(
      title: 'Đổi quyền',
      formKey: formKey,
      children: [
        Text(widget.account.name,
            style: Theme.of(context).textTheme.titleLarge),
        Wrap(
          spacing: 8,
          children: [
            for (final r in Role.values)
              ChoiceChip(
                label: Text(r.label),
                selected: r == _role,
                onSelected: (_) => setState(() => _role = r),
              ),
          ],
        ),
        if (_role == Role.barber)
          DropdownButtonFormField<String>(
            initialValue: _barberId,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Hồ sơ thợ của tài khoản này',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final b in barbers)
                DropdownMenuItem(value: b.id, child: Text(b.name)),
            ],
            validator: (v) => v == null ? 'Hãy chọn hồ sơ thợ' : null,
            onChanged: (id) => _barberId = id,
          ),
        FilledButton(
          onPressed: busy
              ? null
              : () => submit(
                    () => auth.setRole(widget.account, _role,
                        barberId: _barberId),
                    onSuccess: () => Navigator.pop(context),
                  ),
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
