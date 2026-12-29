import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/scheme.dart';
import '../state/savevia_store.dart';
import '../widgets/scheme_card.dart';
import 'scheme_detail_sheet.dart';

class DirectoryScreen extends StatelessWidget {
  final SaveviaStore store;
  final AppStrings strings;

  const DirectoryScreen({
    super.key,
    required this.store,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final schemes = store.filteredSchemes;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          onChanged: store.setSearchQuery,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: strings.text('searchHint'),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(strings.text('allCategories')),
                  selected: store.selectedCategory == null,
                  onSelected: (_) => store.setCategory(null),
                ),
              ),
              for (final cat in SchemeCategory.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(strings.categoryLabel(cat)),
                    selected: store.selectedCategory == cat,
                    onSelected: (_) => store.setCategory(
                      store.selectedCategory == cat ? null : cat,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (schemes.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text(strings.text('emptySearch'))),
            ),
          )
        else
          for (final scheme in schemes) ...[
            SchemeCard(
              scheme: scheme,
              store: store,
              strings: strings,
              onOpenGuide: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SchemeDetailScreen(
                      scheme: scheme,
                      store: store,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}
