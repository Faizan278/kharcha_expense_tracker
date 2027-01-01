import 'package:flutter/material.dart';

enum Category {
  food('Food', Icons.restaurant, Color(0xFFE4572E)),
  transport('Transport', Icons.directions_bus, Color(0xFF2E86AB)),
  bills('Bills', Icons.receipt_long, Color(0xFFF3A712)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFF8E5BA6)),
  health('Health', Icons.medical_services, Color(0xFF3BA55D)),
  other('Other', Icons.category, Color(0xFF6B7280));

  const Category(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  final String id;
  final String title;
  final int amount;
  final Category category;
  final DateTime date;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'category': category.name,
        'date': date.toIso8601String(),
      };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as String,
        title: json['title'] as String,
        amount: json['amount'] as int,
        category: Category.values.byName(json['category'] as String),
        date: DateTime.parse(json['date'] as String),
      );
}

/// Formats 125000 as "Rs 125,000".
String formatRupees(int amount) {
  final digits = amount.abs().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );
  return '${amount < 0 ? '-' : ''}Rs $grouped';
}
