import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';

class FinanceService {
  static const String _balanceKey = 'balance';
  static const String _expensesKey = 'expenses';
  static const String _categoriesKey = 'categories';

  // Singleton pattern
  static final FinanceService _instance = FinanceService._internal();
  factory FinanceService() => _instance;
  FinanceService._internal();

  // Cache local
  double _balance = 0.0;
  List<Expense> _expenses = [];
  List<ExpenseCategory> _categories = [];

  // Getters
  double get balance => _balance;
  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<ExpenseCategory> get categories => List.unmodifiable(_categories);

  // Inicializar dados padrão
  Future<void> initialize() async {
    await _loadData();
    if (_categories.isEmpty) {
      await _createDefaultCategories();
    }
  }

  // Carregar dados do SharedPreferences
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    _balance = prefs.getDouble(_balanceKey) ?? 0.0;
    
    final expensesJson = prefs.getStringList(_expensesKey) ?? [];
    _expenses = expensesJson
        .map((json) => Expense.fromJson(jsonDecode(json)))
        .toList();
    
    final categoriesJson = prefs.getStringList(_categoriesKey) ?? [];
    _categories = categoriesJson
        .map((json) => ExpenseCategory.fromJson(jsonDecode(json)))
        .toList();
  }

  // Salvar dados no SharedPreferences
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setDouble(_balanceKey, _balance);
    
    final expensesJson = _expenses
        .map((expense) => jsonEncode(expense.toJson()))
        .toList();
    await prefs.setStringList(_expensesKey, expensesJson);
    
    final categoriesJson = _categories
        .map((category) => jsonEncode(category.toJson()))
        .toList();
    await prefs.setStringList(_categoriesKey, categoriesJson);
  }

  // Criar categorias padrão
  Future<void> _createDefaultCategories() async {
    _categories = [
      ExpenseCategory(
        name: 'Alimentação',
        icon: 'restaurant',
        color: 0xFFFF9800,
        budget: 500.0,
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Transporte',
        icon: 'directions_car',
        color: 0xFF2196F3,
        budget: 300.0,
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Lazer',
        icon: 'movie',
        color: 0xFF9C27B0,
        budget: 200.0,
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Saúde',
        icon: 'local_hospital',
        color: 0xFF4CAF50,
        budget: 150.0,
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Educação',
        icon: 'school',
        color: 0xFF607D8B,
        budget: 100.0,
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Investimentos',
        icon: 'work',
        color: 0xFF000000,
        budget: 0.0,
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Outros',
        icon: 'more_horiz',
        color: 0xFF795548,
        budget: 0.0,
        isDefault: true,
      ),
    ];
    await _saveData();
  }

  // Atualizar saldo
  Future<void> updateBalance(double newBalance) async {
    _balance = newBalance;
    await _saveData();
  }

  // Adicionar despesa
  Future<void> addExpense(Expense expense) async {
    _expenses.add(expense);
    _expenses.sort((a, b) => b.date.compareTo(a.date)); // Mais recente primeiro
    await _saveData();
  }

  // Remover despesa
  Future<void> removeExpense(String expenseId) async {
    _expenses.removeWhere((expense) => expense.id == expenseId);
    await _saveData();
  }

  // Editar despesa
  Future<void> updateExpense(Expense updatedExpense) async {
    final index = _expenses.indexWhere((e) => e.id == updatedExpense.id);
    if (index != -1) {
      _expenses[index] = updatedExpense;
      _expenses.sort((a, b) => b.date.compareTo(a.date));
      await _saveData();
    }
  }

  // Adicionar categoria
  Future<void> addCategory(ExpenseCategory category) async {
    _categories.add(category);
    await _saveData();
  }

  // Remover categoria
  Future<void> removeCategory(String categoryId) async {
    // Verificar se há despesas usando esta categoria
    final hasExpenses = _expenses.any((e) => e.categoryId == categoryId);
    if (hasExpenses) {
      throw Exception('Não é possível remover uma categoria que possui despesas');
    }
    
    _categories.removeWhere((category) => category.id == categoryId);
    await _saveData();
  }

  // Obter despesas por categoria
  List<Expense> getExpensesByCategory(String categoryId) {
    return _expenses.where((e) => e.categoryId == categoryId).toList();
  }

  // Obter despesas por período
  List<Expense> getExpensesByPeriod(DateTime start, DateTime end) {
    return _expenses
        .where((e) => e.date.isAfter(start.subtract(const Duration(days: 1))) && 
                     e.date.isBefore(end.add(const Duration(days: 1))))
        .toList();
  }

  // Calcular total de despesas
  double getTotalExpenses() {
    return _expenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  // Calcular saldo restante
  double getRemainingBalance() {
    return _balance - getTotalExpenses();
  }

  // Obter categoria por ID
  ExpenseCategory? getCategoryById(String categoryId) {
    try {
      return _categories.firstWhere((c) => c.id == categoryId);
    } catch (e) {
      return null;
    }
  }

  // Obter estatísticas por categoria
  Map<String, double> getCategoryStatistics() {
    final Map<String, double> stats = {};
    
    for (final category in _categories) {
      final categoryExpenses = getExpensesByCategory(category.id);
      final total = categoryExpenses.fold(0.0, (sum, e) => sum + e.amount);
      stats[category.id] = total;
    }
    
    return stats;
  }

  // Limpar todos os dados (para testes)
  Future<void> clearAllData() async {
    _balance = 0.0;
    _expenses.clear();
    _categories.clear();
    await _saveData();
  }
} 