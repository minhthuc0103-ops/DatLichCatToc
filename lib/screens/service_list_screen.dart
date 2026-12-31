import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../models/service.dart';
import '../utils/search.dart';
import '../widgets/catalog_tiles.dart';
import '../widgets/search_page.dart';

/// Khoảng giá để lọc: từ [min] tới dưới [max].
enum _PriceRange {
  all('Mọi giá', 0, null),
  low('Dưới 100k', 0, 100000),
  mid('100k đến 300k', 100000, 300001),
  high('Trên 300k', 300001, null);

  const _PriceRange(this.label, this.min, this.max);
  final String label;
  final int min;
  final int? max;

  bool contains(int price) => price >= min && (max == null || price < max!);
}

class ServiceListScreen extends StatefulWidget {
  const ServiceListScreen({super.key});

  @override
  State<ServiceListScreen> createState() => _ServiceListScreenState();
}

class _ServiceListScreenState extends State<ServiceListScreen> {
  String _query = '';
  _PriceRange _range = _PriceRange.all;
  bool _cheapFirst = false;

  bool _matches(Service s) =>
      _range.contains(s.price) &&
      matchesSearch('${s.name} ${s.description}', _query);

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context).services.where(_matches).toList();
    if (_cheapFirst) services.sort((a, b) => a.price.compareTo(b.price));

    return SearchPage(
      title: 'Dịch vụ',
      hint: 'Tìm dịch vụ',
      onSearch: (text) => setState(() => _query = text),
      filters: [
        for (final r in _PriceRange.values)
          ChoiceChip(
            label: Text(r.label),
            selected: r == _range,
            onSelected: (_) => setState(() => _range = r),
          ),
        FilterChip(
          label: const Text('Giá thấp trước'),
          selected: _cheapFirst,
          onSelected: (on) => setState(() => _cheapFirst = on),
        ),
      ],
      results: [for (final s in services) ServiceTile(s)],
    );
  }
}
