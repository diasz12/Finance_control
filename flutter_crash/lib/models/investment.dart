import 'package:uuid/uuid.dart';

class Investment {
  final String id;
  final String description;
  final double amount;
  final String categoryId;
  final DateTime date;

  Investment({
    String? id,
    required this.description,
    required this.amount,
    required this.categoryId,
    DateTime? date,
  })  : id = id ?? const Uuid().v4(),
        date = date ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'categoryId': categoryId,
      'date': date.toIso8601String(),
    };
  }

  factory Investment.fromJson(Map<String, dynamic> json) {
    return Investment(
      id: json['id'],
      description: json['description'],
      amount: (json['amount'] as num).toDouble(),
      categoryId: json['categoryId'],
      date: DateTime.parse(json['date']),
    );
  }
}

class InvestmentCategory {
  final String id;
  final String name;
  final String icon;
  final int color;

  InvestmentCategory({
    String? id,
    required this.name,
    required this.icon,
    required this.color,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color,
    };
  }

  factory InvestmentCategory.fromJson(Map<String, dynamic> json) {
    return InvestmentCategory(
      id: json['id'],
      name: json['name'],
      icon: json['icon'],
      color: json['color'],
    );
  }
}


