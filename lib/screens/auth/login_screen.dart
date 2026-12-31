import 'package:material_ui/material_ui.dart';

import '../../auth_controller.dart';
import '../../utils/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/form_submit.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with FormSubmit {
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _open(Widget screen) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final biometricAccount = auth.biometricAccount;

    return FormPage(
      title: 'Đăng nhập',
      formKey: formKey,
      children: [
        AppTextField(
          label: 'Số điện thoại',
          controller: _phone,
          keyboardType: TextInputType.phone,
          validator: validatePhone,
        ),
        AppTextField(
          label: 'Mật khẩu',
          controller: _password,
          password: true,
          validator: validateRequired,
        ),
        FilledButton(
          onPressed: busy
              ? null
              : () => submit(() => auth.login(_phone.text, _password.text)),
          child: Text(busy ? 'Đang xử lý...' : 'Đăng nhập'),
        ),
        if (biometricAccount != null)
          OutlinedButton.icon(
            onPressed: busy
                ? null
                : () => submit(auth.loginWithBiometric, validate: false),
            icon: const Icon(Icons.fingerprint),
            label: Text('Đăng nhập bằng vân tay (${biometricAccount.name})'),
          ),
        TextButton(
          onPressed: busy ? null : () => _open(const ForgotPasswordScreen()),
          child: const Text('Quên mật khẩu?'),
        ),
        TextButton(
          onPressed: busy ? null : () => _open(const RegisterScreen()),
          child: const Text('Chưa có tài khoản? Đăng ký'),
        ),
      ],
    );
  }
}
