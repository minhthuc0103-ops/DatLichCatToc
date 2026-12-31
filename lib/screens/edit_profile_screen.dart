import 'package:material_ui/material_ui.dart';

import '../auth_controller.dart';
import '../models/account.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_submit.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.account});

  final Account account;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with FormSubmit {
  late final _name = TextEditingController(text: widget.account.name);
  late final _phone = TextEditingController(text: widget.account.phone);
  late final _email = TextEditingController(text: widget.account.email);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);

    return FormPage(
      title: 'Sửa hồ sơ',
      formKey: formKey,
      children: [
        AppTextField(
          label: 'Họ tên',
          controller: _name,
          keyboardType: TextInputType.name,
          validator: validateRequired,
        ),
        AppTextField(
          label: 'Số điện thoại (dùng để đăng nhập)',
          controller: _phone,
          keyboardType: TextInputType.phone,
          validator: validatePhone,
        ),
        AppTextField(
          label: 'Email (không bắt buộc)',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          validator: validateEmail,
        ),
        FilledButton(
          onPressed: busy
              ? null
              : () => submit(
                    () => auth.updateProfile(
                      name: _name.text,
                      phone: _phone.text,
                      email: _email.text,
                    ),
                    onSuccess: () => Navigator.pop(context),
                  ),
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
