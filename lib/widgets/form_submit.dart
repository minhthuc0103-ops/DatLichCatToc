import 'package:material_ui/material_ui.dart';

void showMessage(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

/// Dùng chung cho các form: kiểm tra ô nhập, khoá nút khi đang xử lý, báo lỗi.
mixin FormSubmit<T extends StatefulWidget> on State<T> {
  final formKey = GlobalKey<FormState>();
  bool busy = false;

  /// [action] trả về câu lỗi hoặc null. [onSuccess] chỉ chạy khi thành công
  /// và màn hình vẫn còn mở.
  Future<void> submit(
    Future<String?> Function() action, {
    VoidCallback? onSuccess,
    bool validate = true,
  }) async {
    if (busy || (validate && !formKey.currentState!.validate())) return;
    setState(() => busy = true);
    String? error;
    try {
      error = await action();
    } catch (_) {
      error = 'Có lỗi xảy ra, thử lại nhé';
    }
    if (!mounted) return;
    setState(() => busy = false);
    if (error != null) {
      showMessage(context, error);
    } else {
      onSuccess?.call();
    }
  }
}

/// Khung cuộn chung cho các form, ô nhập cách đều nhau.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: children,
              ),
            ),
          ),
        ),
      );
}
