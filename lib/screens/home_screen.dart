import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/expense_store.dart';
import '../models/expense.dart';
import '../widgets/category_chart.dart';
import 'add_expense_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  ExpenseStore get _store => widget.store;

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _month.year == now.year && _month.month == now.month;
  }

  void _changeMonth(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  Future<void> _addExpense() async {
    final expense = await showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const AddExpenseSheet(),
    );
    if (expense == null) return;
    // Show the month the expense belongs to, so it is visible right away.
    setState(() => _month = DateTime(expense.date.year, expense.date.month));
    await _store.add(expense);
  }

  void _delete(Expense expense) {
    _store.remove(expense.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${expense.title} deleted'),
        action: SnackBarAction(
            label: 'Undo', onPressed: () => _store.add(expense)),
      ));
  }

  Future<void> _editBudget() async {
    var text = '${_store.budget}';
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Monthly budget'),
        content: TextFormField(
          initialValue: text,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8),
          ],
          decoration: const InputDecoration(prefixText: 'Rs '),
          onChanged: (v) => text = v,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, int.tryParse(text)),
              child: const Text('Save')),
        ],
      ),
    );
    if (value != null && value > 0) await _store.setBudget(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kharcha'),
        actions: [
          IconButton(
              tooltip: 'Set budget',
              onPressed: _editBudget,
              icon: const Icon(Icons.tune)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addExpense,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final expenses = _store.forMonth(_month);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              _monthPicker(context),
              _BudgetCard(
                  spent: _store.totalFor(_month), budget: _store.budget),
              const SizedBox(height: 12),
              if (expenses.isEmpty)
                _emptyState()
              else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: CategoryChart(totals: _store.byCategory(_month)),
                  ),
                ),
                const SizedBox(height: 8),
                for (final e in expenses) _tile(context, e),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _monthPicker(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
              tooltip: 'Previous month',
              onPressed: () => _changeMonth(-1),
              icon: const Icon(Icons.chevron_left)),
          Text(MaterialLocalizations.of(context).formatMonthYear(_month),
              style: Theme.of(context).textTheme.titleMedium),
          IconButton(
              tooltip: 'Next month',
              onPressed: _isCurrentMonth ? null : () => _changeMonth(1),
              icon: const Icon(Icons.chevron_right)),
        ],
      );

  Widget _emptyState() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            const Icon(Icons.savings_outlined, size: 56),
            const SizedBox(height: 12),
            const Text('No expenses this month'),
            TextButton(
              onPressed: () => _store.addAll(sampleExpenses(_month)),
              child: const Text('Load sample data'),
            ),
          ],
        ),
      );

  Widget _tile(BuildContext context, Expense e) => Dismissible(
        key: ValueKey(e.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          color: Theme.of(context).colorScheme.errorContainer,
          child: const Icon(Icons.delete),
        ),
        onDismissed: (_) => _delete(e),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          leading: CircleAvatar(
            backgroundColor: e.category.color.withOpacity(0.15),
            child: Icon(e.category.icon, color: e.category.color, size: 20),
          ),
          title: Text(e.title),
          subtitle: Text(
              '${e.category.label}, ${MaterialLocalizations.of(context).formatShortMonthDay(e.date)}'),
          trailing: Text(formatRupees(e.amount),
              style: Theme.of(context).textTheme.titleSmall),
        ),
      );
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.spent, required this.budget});

  final int spent;
  final int budget;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final left = budget - spent;
    final over = left < 0;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Spent this month'),
            Text(formatRupees(spent),
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (spent / budget).clamp(0, 1).toDouble(),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: over ? scheme.error : scheme.primary,
              backgroundColor: scheme.surface,
            ),
            const SizedBox(height: 8),
            Text(over
                ? '${formatRupees(-left)} over budget'
                : '${formatRupees(left)} left of ${formatRupees(budget)}'),
          ],
        ),
      ),
    );
  }
}
