import 'package:material_ui/material_ui.dart';

import '../../app_controller.dart';
import '../../models/service.dart';
import '../../utils/formatters.dart';
import '../../utils/new_id.dart';
import '../../utils/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/form_submit.dart';

class ManageServicesScreen extends StatelessWidget {
  const ManageServicesScreen({super.key});

  void _edit(BuildContext context, [Service? service]) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => _ServiceForm(service: service)));

  Future<void> _delete(BuildContext context, Service service) async {
    final app = AppScope.of(context);
    if (!await confirmDelete(context, service.name)) return;
    try {
      await app.deleteService(service);
    } catch (_) {
      if (context.mounted) showMessage(context, 'Không xoá được, thử lại nhé');
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context).services;

    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý dịch vụ')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: const Text('Thêm dịch vụ'),
      ),
      body: services.isEmpty
          ? const Center(child: Text('Chưa có dịch vụ nào'))
          : ListView(
              // Chừa chỗ để nút thêm không che dòng cuối.
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                for (final s in services)
                  ListTile(
                    title: Text(s.name),
                    subtitle:
                        Text('${formatPrice(s.price)}, ${s.minutes} phút'),
                    onTap: () => _edit(context, s),
                    trailing: IconButton(
                      tooltip: 'Xoá ${s.name}',
                      icon: const Icon(Icons.delete),
                      onPressed: () => _delete(context, s),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _ServiceForm extends StatefulWidget {
  const _ServiceForm({this.service});

  /// null là thêm mới.
  final Service? service;

  @override
  State<_ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<_ServiceForm> with FormSubmit {
  late final _name = TextEditingController(text: widget.service?.name);
  late final _price =
      TextEditingController(text: widget.service?.price.toString());
  late final _minutes =
      TextEditingController(text: widget.service?.minutes.toString());
  late final _description =
      TextEditingController(text: widget.service?.description);

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _minutes.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return FormPage(
      title: widget.service == null ? 'Thêm dịch vụ' : 'Sửa dịch vụ',
      formKey: formKey,
      children: [
        AppTextField(
          label: 'Tên dịch vụ',
          controller: _name,
          validator: validateRequired,
        ),
        AppTextField(
          label: 'Giá (đồng)',
          controller: _price,
          keyboardType: TextInputType.number,
          validator: (v) => validatePositiveInt(v, max: 100000000),
        ),
        AppTextField(
          label: 'Thời lượng (phút)',
          controller: _minutes,
          keyboardType: TextInputType.number,
          // Không dài hơn một ngày mở cửa, nếu không sẽ chẳng có giờ nào đặt được.
          validator: (v) => validatePositiveInt(v,
              max: (AppController.closeHour - AppController.openHour) * 60),
        ),
        AppTextField(
          label: 'Mô tả (không bắt buộc)',
          controller: _description,
        ),
        FilledButton(
          onPressed: busy
              ? null
              : () => submit(
                    () async {
                      await app.saveService(Service(
                        id: widget.service?.id ?? newId(),
                        name: _name.text.trim(),
                        price: int.parse(_price.text.trim()),
                        minutes: int.parse(_minutes.text.trim()),
                        description: _description.text.trim(),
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
