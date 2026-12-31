import 'package:material_ui/material_ui.dart';

/// Khung chung cho màn danh sách: ô tìm kiếm, hàng nút lọc và kết quả.
class SearchPage extends StatelessWidget {
  const SearchPage({
    super.key,
    required this.title,
    required this.hint,
    required this.onSearch,
    required this.filters,
    required this.results,
  });

  final String title;
  final String hint;
  final ValueChanged<String> onSearch;
  final List<Widget> filters;
  final List<Widget> results;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        // Ô tìm nằm ngoài vùng cuộn, nếu không cuộn xa sẽ mất chữ đã gõ.
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                onChanged: onSearch,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: hint,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(spacing: 8, runSpacing: 4, children: filters),
            ),
            Expanded(
              child: results.isEmpty
                  ? const Center(child: Text('Không tìm thấy kết quả nào'))
                  : ListView(
                      padding: const EdgeInsets.all(16), children: results),
            ),
          ],
        ),
      );
}
