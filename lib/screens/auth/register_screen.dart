import 'package:material_ui/material_ui.dart';

import '../../auth_controller.dart';
import '../../utils/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/form_submit.dart';

const _securityQuestions = [
  'Tên trường tiểu học của bạn?',
  'Tên thú cưng đầu tiên của bạn?',
  'Món ăn bạn thích nhất?',
  'Người bạn thân nhất hồi nhỏ tên gì?',
];

/// Đăng ký. Khi máy chưa có tài khoản nào, đây là màn tạo tài khoản chủ tiệm.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with FormSubmit {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _answer = TextEditingController();
  String _question = _securityQuestions.first;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _password, _confirm, _answer]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);

    return FormPage(
      title: auth.needsSetup ? 'Tạo tài khoản chủ tiệm' : 'Đăng ký',
      formKey: formKey,
      children: [
        if (auth.needsSetup)
          const Text('Tài khoản đầu tiên trên máy này có quyền quản lý '
              'dịch vụ, thợ và tài khoản.'),
        AppTextField(
          label: 'Họ tên',
          controller: _name,
          keyboardType: TextInputType.name,
          validator: validateRequired,
        ),
        AppTextField(
          label: 'Số điện thoại',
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
        AppTextField(
          label: 'Mật khẩu',
          controller: _password,
          password: true,
          validator: validatePassword,
        ),
        AppTextField(
          label: 'Nhập lại mật khẩu',
          controller: _confirm,
          password: true,
          validator: (v) =>
              v == _password.text ? null : 'Mật khẩu nhập lại chưa khớp',
        ),
        DropdownButtonFormField<String>(
          initialValue: _question,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Câu hỏi để lấy lại mật khẩu',
            border: OutlineInputBorder(),
          ),
          items: [
            for (final q in _securityQuestions)
              DropdownMenuItem(value: q, child: Text(q)),
          ],
          onChanged: (q) => _question = q!,
        ),
        AppTextField(
          label: 'Câu trả lời',
          controller: _answer,
          validator: validateRequired,
        ),
        FilledButton(
          onPressed: busy
              ? null
              : () => submit(
                    () => auth.register(
                      name: _name.text,
                      phone: _phone.text,
                      email: _email.text,
                      password: _password.text,
                      securityQuestion: _question,
                      answer: _answer.text,
                    ),
                    onSuccess: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                  ),
          child: Text(busy ? 'Đang xử lý...' : 'Tạo tài khoản'),
        ),
      ],
    );
  }
}
