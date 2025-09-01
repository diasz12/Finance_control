import 'package:uuid/uuid.dart';

enum BillStatus {
  pending,
  paid,
  overdue,
}

class Bill {
  final String id;
  final String name;
  final DateTime dueDate;
  final double amount;
  final bool isPaid;
  final DateTime? paidDate;
  final String? notes;

  Bill({
    String? id,
    required this.name,
    required this.dueDate,
    required this.amount,
    this.isPaid = false,
    this.paidDate,
    this.notes,
  }) : id = id ?? const Uuid().v4();

  BillStatus get status {
    if (isPaid) return BillStatus.paid;
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    
    if (due.isBefore(today)) return BillStatus.overdue;
    return BillStatus.pending;
  }

  bool get isNearDue {
    if (isPaid) return false;
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    
    final difference = due.difference(today).inDays;
    return difference <= 3 && difference >= 0;
  }

  Bill copyWith({
    String? id,
    String? name,
    DateTime? dueDate,
    double? amount,
    bool? isPaid,
    DateTime? paidDate,
    String? notes,
  }) {
    return Bill(
      id: id ?? this.id,
      name: name ?? this.name,
      dueDate: dueDate ?? this.dueDate,
      amount: amount ?? this.amount,
      isPaid: isPaid ?? this.isPaid,
      paidDate: paidDate ?? this.paidDate,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dueDate': dueDate.toIso8601String(),
      'amount': amount,
      'isPaid': isPaid,
      'paidDate': paidDate?.toIso8601String(),
      'notes': notes,
    };
  }

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'],
      name: json['name'],
      dueDate: DateTime.parse(json['dueDate']),
      amount: json['amount'].toDouble(),
      isPaid: json['isPaid'] ?? false,
      paidDate: json['paidDate'] != null ? DateTime.parse(json['paidDate']) : null,
      notes: json['notes'],
    );
  }
}

class BillsData {
  final List<Bill> bills;

  BillsData({required this.bills});

  List<Bill> getBillsForMonth(int year, int month) {
    return bills.where((bill) {
      return bill.dueDate.year == year && bill.dueDate.month == month;
    }).toList();
  }

  int get totalBills => bills.length;
  int get pendingBills => bills.where((bill) => !bill.isPaid).length;
  int get paidBills => bills.where((bill) => bill.isPaid).length;

  Map<String, dynamic> toJson() {
    return {
      'bills': bills.map((b) => b.toJson()).toList(),
    };
  }

  factory BillsData.fromJson(Map<String, dynamic> json) {
    return BillsData(
      bills: (json['bills'] as List?)
          ?.map((b) => Bill.fromJson(b))
          .toList() ?? [],
    );
  }
}
