import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../models/barber.dart';
import '../../utils/new_id.dart';
import '../../utils/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/form_submit.dart';

class ManageBarbersScreen extends StatelessWidget {
  const ManageBarbersScreen({super.key});

  void _edit(BuildContext context, [Barber? barber]) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => _BarberForm(barber: barber)));

  Future<void> _delete(BuildContext context, Barber barber) async {
    final app = AppScope.of(context);
    if (!await confirmDelete(context, barber.name)) return;
    String? error;
    try {
      error = await app.deleteBarber(barber);
    } catch (_) {
      error = 'Không xoá được, thử lại nhé';
    }
    if (error != null && context.mounted) showMessage(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final barbers = AppScope.of(context).barbers;

    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý thợ')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: const Text('Thêm thợ'),
      ),
      body: barbers.isEmpty
          ? const Center(child: Text('Chưa có thợ nào'))
          : ListView(
              // Chừa chỗ để nút thêm không che dòng cuối.
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                for (final b in barbers)
                  ListTile(
                    title: Text(b.name),
                    subtitle: Text(b.specialty),
                    onTap: () => _edit(context, b),
                    trailing: IconButton(
                      tooltip: 'Xoá ${b.name}',
                      icon: const Icon(Icons.delete),
                      onPressed: () => _delete(context, b),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _BarberForm extends StatefulWidget {
  const _BarberForm({this.barber});

  /// null là thêm mới.
  final Barber? barber;

  @override
  State<_BarberForm> createState() => _BarberFormState();
}

class _BarberFormState extends State<_BarberForm> with FormSubmit {
  late final _name = TextEditingController(text: widget.barber?.name);
  late final _specialty = TextEditingController(text: widget.barber?.specialty);

  @override
  void dispose() {
    _name.dispose();
    _specialty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return FormPage(
      title: widget.barber == null ? 'Thêm thợ' : 'Sửa thợ',
      formKey: formKey,
      children: [
        AppTextField(
          label: 'Tên thợ',
          controller: _name,
          keyboardType: TextInputType.name,
          validator: validateRequired,
        ),
        AppTextField(
          label: 'Sở trường',
          controller: _specialty,
          validator: validateRequired,
        ),
        FilledButton(
          onPressed: busy
              ? null
              : () => submit(
                    () async {
                      await app.saveBarber(Barber(
                        id: widget.barber?.id ?? newId(),
                        name: _name.text.trim(),
                        specialty: _specialty.text.trim(),
                      ));
                      return null;
                    },
                    onSuccess: () => Navigator.pop(context),
                  ),
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
