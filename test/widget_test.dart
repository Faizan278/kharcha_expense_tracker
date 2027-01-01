import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha_expense_tracker/data/expense_store.dart';
import 'package:kharcha_expense_tracker/main.dart';
import 'package:kharcha_expense_tracker/models/expense.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ExpenseStore> newStore() async =>
    ExpenseStore(await SharedPreferences.getInstance());

void main() {
  final month = DateTime(2026, 3);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('formatRupees groups thousands', () {
    expect(formatRupees(950), 'Rs 950');
    expect(formatRupees(125000), 'Rs 125,000');
    expect(formatRupees(-1200), '-Rs 1,200');
  });

  test('totals only count the chosen month', () async {
    final store = await newStore();
    await store.addAll(sampleExpenses(month));
    await store.addAll(sampleExpenses(DateTime(2026, 2)));

    expect(store.totalFor(month), 24900);
    expect(store.byCategory(month)[Category.food], 8350);
    expect(store.byCategory(month).keys.first, Category.bills);
  });

  test('expenses and budget survive a restart', () async {
    final store = await newStore();
    await store.addAll(sampleExpenses(month));
    await store.setBudget(70000);

    final reopened = await newStore();
    expect(reopened.totalFor(month), 24900);
    expect(reopened.budget, 70000);
  });

  testWidgets('adding an expense updates the total', (tester) async {
    await tester.pumpWidget(KharchaApp(store: await newStore()));
    // Start from last month: saving should jump back to the current one.
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pump();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save expense'));
    await tester.pump();
    expect(find.text('Enter a name'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Chai');
    await tester.enterText(find.byType(TextFormField).at(1), '1500');
    await tester.tap(find.text('Save expense'));
    await tester.pumpAndSettle();

    expect(find.text('Chai'), findsOneWidget);
    expect(find.text('Rs 1,500'), findsNWidgets(2));
  });

  testWidgets('swipe deletes and undo restores', (tester) async {
    final store = await newStore();
    await store.add(Expense(
        id: '1',
        title: 'Chai',
        amount: 100,
        category: Category.food,
        date: DateTime.now()));
    await tester.pumpWidget(KharchaApp(store: store));

    await tester.drag(find.text('Chai'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Chai'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Chai'), findsOneWidget);
  });
}
