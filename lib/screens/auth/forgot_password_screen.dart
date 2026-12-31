import 'package:material_ui/material_ui.dart';

import '../../auth_controller.dart';
import '../../utils/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/form_submit.dart';

/// Quên mật khẩu: nhập số điện thoại, trả lời câu hỏi bảo mật rồi đặt mật
/// khẩu mới. App chưa có máy chủ nên chưa gửi được mã OTP.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with FormSubmit {
  final _phone = TextEditingController();
  final _answer = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  /// null khi còn ở bước nhập số điện thoại.
  String? _question;

  @override
  void dispose() {
    for (final c in [_phone, _answer, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<String?> _findAccount() async {
    final question = AuthScope.of(context).securityQuestionOf(_phone.text);
    if (question == null) return 'Không tìm thấy tài khoản với số này';
    setState(() => _question = question);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final question = _question;

    return FormPage(
      title: 'Quên mật khẩu',
      formKey: formKey,
      children: [
        AppTextField(
          label: 'Số điện thoại',
          controller: _phone,
          enabled: question == null,
          keyboardType: TextInputType.phone,
          validator: validatePhone,
        ),
        if (question == null)
          FilledButton(
            onPressed: busy ? null : () => submit(_findAccount),
            child: const Text('Tiếp tục'),
          )
        else ...[
          Text(question, style: Theme.of(context).textTheme.titleMedium),
          AppTextField(
            label: 'Câu trả lời',
            controller: _answer,
            validator: validateRequired,
          ),
          AppTextField(
            label: 'Mật khẩu mới',
            controller: _password,
            password: true,
            validator: validatePassword,
          ),
          AppTextField(
            label: 'Nhập lại mật khẩu mới',
            controller: _confirm,
            password: true,
            validator: (v) =>
                v == _password.text ? null : 'Mật khẩu nhập lại chưa khớp',
          ),
          FilledButton(
            onPressed: busy
                ? null
                : () => submit(
                      () => auth.resetPassword(
                        phone: _phone.text,
                        answer: _answer.text,
                        newPassword: _password.text,
                      ),
                      onSuccess: () {
                        showMessage(context, 'Đã đổi mật khẩu, đăng nhập lại nhé');
                        Navigator.pop(context);
                      },
                    ),
            child: Text(busy ? 'Đang xử lý...' : 'Đổi mật khẩu'),
          ),
        ],
      ],
    );
  }
}
