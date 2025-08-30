import 'package:uuid/uuid.dart';

class Expense {
  final String id;
  final String description;
  final double amount;
  final String categoryId;
  final DateTime date;
  final String? notes;

  Expense({
    String? id,
    required this.description,
    required this.amount,
    required this.categoryId,
    DateTime? date,
    this.notes,
  }) : 
    id = id ?? const Uuid().v4(),
    date = date ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'categoryId': categoryId,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      description: json['description'],
      amount: json['amount'].toDouble(),
      categoryId: json['categoryId'],
      date: DateTime.parse(json['date']),
      notes: json['notes'],
    );
  }
}

class ExpenseCategory {
  final String id;
  final String name;
  final String icon;
  final int color;
  final double budget;
  final bool isDefault;

  ExpenseCategory({
    String? id,
    required this.name,
    required this.icon,
    required this.color,
    this.budget = 0.0,
    this.isDefault = false,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color,
      'budget': budget,
      'isDefault': isDefault,
    };
  }

  factory ExpenseCategory.fromJson(Map<String, dynamic> json) {
    return ExpenseCategory(
      id: json['id'],
      name: json['name'],
      icon: json['icon'],
      color: json['color'],
      budget: json['budget']?.toDouble() ?? 0.0,
      isDefault: json['isDefault'] ?? false,
    );
  }
}

class FinanceData {
  final double balance;
  final List<Expense> expenses;
  final List<ExpenseCategory> categories;

  FinanceData({
    required this.balance,
    required this.expenses,
    required this.categories,
  });

  Map<String, dynamic> toJson() {
    return {
      'balance': balance,
      'expenses': expenses.map((e) => e.toJson()).toList(),
      'categories': categories.map((c) => c.toJson()).toList(),
    };
  }

  factory FinanceData.fromJson(Map<String, dynamic> json) {
    return FinanceData(
      balance: json['balance']?.toDouble() ?? 0.0,
      expenses: (json['expenses'] as List?)
          ?.map((e) => Expense.fromJson(e))
          .toList() ?? [],
      categories: (json['categories'] as List?)
          ?.map((c) => ExpenseCategory.fromJson(c))
          .toList() ?? [],
    );
  }
} 