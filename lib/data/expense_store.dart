import 'dart:convert';

import 'package:flutter/foundation.dart' hide Category;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense.dart';

/// Holds all expenses, tells the UI when they change, and saves them on the
/// device as JSON.
class ExpenseStore extends ChangeNotifier {
  ExpenseStore(this._prefs) {
    _load();
  }

  static const _expensesKey = 'expenses';
  static const _budgetKey = 'monthly_budget';

  final SharedPreferences _prefs;
  List<Expense> _expenses = [];
  int _budget = 50000;

  int get budget => _budget;

  void _load() {
    _budget = _prefs.getInt(_budgetKey) ?? _budget;
    final saved = _prefs.getString(_expensesKey);
    if (saved == null) return;
    _expenses = (jsonDecode(saved) as List)
        .map((e) => Expense.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Expenses in the given month, newest first.
  List<Expense> forMonth(DateTime month) => _expenses
      .where((e) => e.date.year == month.year && e.date.month == month.month)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  int totalFor(DateTime month) =>
      forMonth(month).fold(0, (sum, e) => sum + e.amount);

  /// Spending per category for the month, largest first.
  Map<Category, int> byCategory(DateTime month) {
    final totals = <Category, int>{};
    for (final e in forMonth(month)) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  Future<void> add(Expense expense) => addAll([expense]);

  Future<void> addAll(List<Expense> expenses) {
    _expenses.addAll(expenses);
    return _save();
  }

  Future<void> remove(String id) {
    _expenses.removeWhere((e) => e.id == id);
    return _save();
  }

  Future<void> setBudget(int value) async {
    _budget = value;
    notifyListeners();
    await _prefs.setInt(_budgetKey, value);
  }

  Future<void> _save() async {
    notifyListeners();
    await _prefs.setString(
      _expensesKey,
      jsonEncode(_expenses.map((e) => e.toJson()).toList()),
    );
  }
}

/// Example entries for trying the app without typing.
List<Expense> sampleExpenses(DateTime month) {
  Expense item(int day, String title, int amount, Category category) => Expense(
        id: 'sample-${month.year}-${month.month}-$day-$title',
        title: title,
        amount: amount,
        category: category,
        date: DateTime(month.year, month.month, day),
      );
  return [
    item(1, 'Electricity bill', 8400, Category.bills),
    item(1, 'Groceries', 6250, Category.food),
    item(2, 'Ride to Saddar', 650, Category.transport),
    item(3, 'Pharmacy', 1800, Category.health),
    item(4, 'Lunch with friends', 2100, Category.food),
    item(5, 'Shoes', 4500, Category.shopping),
    item(6, 'Mobile package', 1200, Category.bills),
  ];
}
