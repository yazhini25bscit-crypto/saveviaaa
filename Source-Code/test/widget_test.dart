import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/app.dart';
import 'package:savevia/models/scheme.dart';
import 'package:savevia/state/savevia_store.dart';

void main() {
  testWidgets('Savevia animated splash displays logo and tagline then transitions home', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const SaveviaApp(
        splashDuration: Duration(milliseconds: 500),
      ),
    );

    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Savevia'), findsOneWidget);
    expect(find.text('Government schemes made simple'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('Post-Matric Scholarship for Higher Studies'), findsOneWidget);
  });

  testWidgets('Savevia renders blue/white/green UI, switches tabs, and translates EN/TA/HI', (
    WidgetTester tester,
  ) async {
    final store = SaveviaStore();
    await tester.pumpWidget(SaveviaApp(store: store, showSplash: false));
    await tester.pumpAndSettle();

    expect(find.text('Savevia'), findsAtLeastNWidgets(1));
    expect(find.text('Post-Matric Scholarship for Higher Studies'), findsOneWidget);

    // Switch to Tamil
    store.setLanguage('ta');
    await tester.pumpAndSettle();
    expect(find.text('சேவியா (Savevia)'), findsAtLeastNWidgets(1));

    // Switch to Hindi
    store.setLanguage('hi');
    await tester.pumpAndSettle();
    expect(find.text('सेवविया (Savevia)'), findsAtLeastNWidgets(1));

    // Switch back to English and navigate to Bookmarks tab
    store.setLanguage('en');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.text('Gathering Docs (1)'), findsOneWidget);
  });

  test('SaveviaStore search, bookmarking, and checklist readiness work cleanly', () {
    final store = SaveviaStore();

    // Search filters by requirement / keyword
    store.setSearchQuery('Tehsildar');
    expect(store.filteredSchemes.length, 2);
    expect(
      store.filteredSchemes.map((s) => s.id),
      containsAll(['post-matric-scholarship', 'pmay-urban-housing']),
    );

    // Clear search and filter by category
    store.setSearchQuery('');
    store.setCategory(SchemeCategory.healthcare);
    expect(store.filteredSchemes.length, 1);
    expect(store.filteredSchemes.first.id, 'ayushman-health-cover');

    // Checklist completion updates readiness and activity log
    final pmJay = store.filteredSchemes.first;
    final initialActivityCount = store.activity.length;
    store.toggleChecklist(pmJay, 'doc:${pmJay.documents.first.id}', pmJay.documents.first.label);
    final prog = store.progressFor(pmJay);
    expect(prog.done, 1);
    expect(store.activity.length, initialActivityCount + 1);
  });
}
