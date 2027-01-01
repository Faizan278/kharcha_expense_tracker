# Kharcha

An expense tracker for Android and the web, built with Flutter. Kharcha means "expense" in Urdu.

<img src="docs/kharcha-1.png" width="260" alt="Monthly total, category chart and expense list"> <img src="docs/kharcha-2.png" width="260" alt="Form for adding an expense">

## Features

- Add an expense with a name, amount, category and date
- Set a monthly budget and see how much is left
- See spending by category in a donut chart
- Swipe an expense to delete it, with undo
- Move between months
- Data stays on the device

## How it works

| File | Job |
|---|---|
| `lib/models/expense.dart` | Expense data and JSON conversion |
| `lib/data/expense_store.dart` | Totals, saving and loading, with `ChangeNotifier` |
| `lib/widgets/category_chart.dart` | Donut chart drawn with `CustomPainter` |
| `lib/screens/` | Home screen and the add form |

The only added package is `shared_preferences`, which saves the data.

## Run it

```
flutter pub get
flutter run
flutter test
```

Made with Flutter 3.24.3.

## AI disclaimer

This project was made with assistance from Claude, an AI assistant by Anthropic. Claude wrote the code and tests.
