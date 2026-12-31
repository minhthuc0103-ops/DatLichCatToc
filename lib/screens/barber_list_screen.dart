import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../utils/search.dart';
import '../widgets/catalog_tiles.dart';
import '../widgets/search_page.dart';

class BarberListScreen extends StatefulWidget {
  const BarberListScreen({super.key});

  @override
  State<BarberListScreen> createState() => _BarberListScreenState();
}

class _BarberListScreenState extends State<BarberListScreen> {
  String _query = '';

  /// 0 là không lọc theo sao.
  int _minStars = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return SearchPage(
      title: 'Thợ cắt tóc',
      hint: 'Tìm theo tên hoặc sở trường',
      onSearch: (text) => setState(() => _query = text),
      filters: [
        for (final stars in [0, 3, 4])
          ChoiceChip(
            label: Text(stars == 0 ? 'Tất cả' : 'Từ $stars sao'),
            selected: stars == _minStars,
            onSelected: (_) => setState(() => _minStars = stars),
          ),
      ],
      results: [
        for (final b in app.barbers)
          if (app.ratingOfBarber(b.id).average >= _minStars &&
              matchesSearch('${b.name} ${b.specialty}', _query))
            BarberTile(b),
      ],
    );
  }
}
