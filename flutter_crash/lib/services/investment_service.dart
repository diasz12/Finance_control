import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/investment.dart';

class InvestmentService {
  static const String _balanceKey = 'investment_balance';
  static const String _investmentsKey = 'investments';
  static const String _categoriesKey = 'investment_categories';

  static final InvestmentService _instance = InvestmentService._internal();
  factory InvestmentService() => _instance;
  InvestmentService._internal();

  double _balance = 0.0;
  List<Investment> _investments = [];
  List<InvestmentCategory> _categories = [];

  double get balance => _balance;
  List<Investment> get investments => List.unmodifiable(_investments);
  List<InvestmentCategory> get categories => List.unmodifiable(_categories);

  Future<void> initialize() async {
    await _loadData();
    if (_categories.isEmpty) {
      await _createDefaultCategories();
    }
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _balance = prefs.getDouble(_balanceKey) ?? 0.0;

    final invJson = prefs.getStringList(_investmentsKey) ?? [];
    _investments = invJson.map((j) => Investment.fromJson(jsonDecode(j))).toList();

    final catJson = prefs.getStringList(_categoriesKey) ?? [];
    _categories = catJson.map((j) => InvestmentCategory.fromJson(jsonDecode(j))).toList();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_balanceKey, _balance);
    await prefs.setStringList(
      _investmentsKey,
      _investments.map((i) => jsonEncode(i.toJson())).toList(),
    );
    await prefs.setStringList(
      _categoriesKey,
      _categories.map((c) => jsonEncode(c.toJson())).toList(),
    );
  }

  Future<void> _createDefaultCategories() async {
    _categories = [
      InvestmentCategory(name: 'Renda Fixa', icon: 'savings', color: 0xFF4CAF50),
      InvestmentCategory(name: 'Ações', icon: 'stacked_line_chart', color: 0xFF2196F3),
      InvestmentCategory(name: 'Fundos', icon: 'pie_chart', color: 0xFF9C27B0),
      InvestmentCategory(name: 'Cripto', icon: 'currency_bitcoin', color: 0xFFFF9800),
      InvestmentCategory(name: 'Investimentos', icon: 'work', color: 0xFF000000),
    ];
    await _saveData();
  }

  Future<void> updateBalance(double newBalance) async {
    _balance = newBalance;
    await _saveData();
  }

  Future<void> addInvestment(Investment investment) async {
    _investments.add(investment);
    _investments.sort((a, b) => b.date.compareTo(a.date));
    await _saveData();
  }

  Future<void> removeInvestment(String investmentId) async {
    _investments.removeWhere((i) => i.id == investmentId);
    await _saveData();
  }

  InvestmentCategory? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addCategory(InvestmentCategory category) async {
    _categories.add(category);
    await _saveData();
  }
}


