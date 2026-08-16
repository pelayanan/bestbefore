import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bestbefore/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('onboarding advances and opens the dashboard', (tester) async {
    await tester.pumpWidget(const BestBeforeApp());
    await tester.pumpAndSettle();

    expect(find.text('Track what you have'), findsOneWidget);
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Get reminded before it is too late'), findsOneWidget);
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Get started'));
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Good morning, home cook.'), findsOneWidget);
    expect(find.text('Expiring today'), findsOneWidget);
    expect(find.text('Fresh'), findsOneWidget);
  });

  testWidgets('navigation, add form, detail action, stats, and settings render', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{'onboarding_complete': true});
    await tester.pumpWidget(const BestBeforeApp());
    await tester.pumpAndSettle();

    expect(find.text('Good morning, home cook.'), findsOneWidget);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Add a new item'), findsOneWidget);
    expect(find.text('Save item'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Test tomatoes');
    await tester.ensureVisible(find.text('Save item'));
    await tester.tap(find.text('Save item'));
    await tester.pumpAndSettle();
    expect(find.text('Test tomatoes'), findsOneWidget);

    await tester.ensureVisible(find.text('Test tomatoes'));
    await tester.tap(find.text('Test tomatoes'));
    await tester.pumpAndSettle();
    expect(find.text('Item details'), findsOneWidget);
    expect(find.text('Mark used'), findsOneWidget);
    await tester.tap(find.text('Mark used'));
    await tester.pumpAndSettle();
    expect(find.text('This item was marked as used.'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Stats & insights'), findsOneWidget);
    expect(find.text('Estimated saved'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Notification lead time'), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    expect(find.text('7 days'), findsOneWidget);
    await tester.tap(find.text('7 days'));
    await tester.pumpAndSettle();
    expect(find.text('7 days before expiry'), findsOneWidget);

    await tester.tap(find.byType(PopupMenuButton<ThemeMode>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(find.text('Dark'), findsOneWidget);

    await tester.tap(find.text('Manage categories'));
    await tester.pumpAndSettle();
    expect(find.text('Categories'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('About BestBefore'));
    await tester.tap(find.text('About BestBefore'));
    await tester.pumpAndSettle();
    expect(find.text('1.0.0'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Clear all data'));
    await tester.tap(find.text('Clear all data'));
    await tester.pumpAndSettle();
    expect(find.text('Clear all data?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  });
}
