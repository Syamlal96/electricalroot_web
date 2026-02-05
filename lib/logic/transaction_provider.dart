import 'package:flutter/foundation.dart';
import '../data/models/transaction_model.dart';
import '../services/storage_service.dart';

class TransactionProvider with ChangeNotifier {
  List<Transaction> _transactions = [];

  TransactionProvider() {
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    _transactions = await StorageService.loadTransactions();
    notifyListeners();
  }

  Future<void> _saveTransactions() async {
    await StorageService.saveTransactions(_transactions);
  }

  List<Transaction> get transactions => _transactions;

  List<Transaction> get incomeTransactions =>
      _transactions.where((t) => t.type == TransactionType.income).toList();

  List<Transaction> get expenseTransactions =>
      _transactions.where((t) => t.type == TransactionType.expense).toList();

  double get totalIncome =>
      incomeTransactions.fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense =>
      expenseTransactions.fold(0.0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpense;

  void addTransaction(Transaction transaction) async {
    _transactions.add(transaction);
    await _saveTransactions();
    notifyListeners();
  }

  List<Transaction> getTransactionsByProject(String projectId) {
    return _transactions.where((t) => t.projectId == projectId).toList();
  }

  double getProjectIncome(String projectId) {
    return _transactions
        .where((t) => t.projectId == projectId && t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getProjectExpense(String projectId) {
    return _transactions
        .where((t) => t.projectId == projectId && t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getLifetimePayments(String laborName) {
    // Filter transactions related to this labor
    // Categories: Labor, Labor Advance, Labor Bonus, Food Allowance, Accommodation
    // Heuristic: Check category AND description containing name
    final relevantCategories = ['Labor', 'Labor Advance', 'Labor Bonus', 'Food Allowance', 'Accommodation'];
    
    return _transactions.where((t) {
      if (!relevantCategories.contains(t.category ?? '')) return false;
      
      // Check description for name match (case-insensitive)
      return t.description.toLowerCase().contains(laborName.toLowerCase());
    }).fold(0.0, (sum, t) => sum + t.amount);
  }

  // Labor Payment Methods
  Future<void> addLaborPayment({
    required String laborId,
    required String laborName,
    required double amount,
    String? projectId,
    String? projectName,
    DateTime? date,
  }) async {
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: TransactionType.expense,
      amount: amount,
      description: 'Salary payment to $laborName',
      date: date ?? DateTime.now(),
      projectId: projectId,
      projectName: projectName,
      category: 'Labor',
      paymentMode: PaymentMode.cash,
    );
    
    _transactions.add(transaction);
    await _saveTransactions();
    notifyListeners();
  }

  Future<void> addLaborBonus({
    required String laborId,
    required String laborName,
    required double amount,
    required String reason,
    String? projectId,
    String? projectName,
    DateTime? date,
  }) async {
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: TransactionType.expense,
      amount: amount,
      description: 'Bonus to $laborName: $reason',
      date: date ?? DateTime.now(),
      projectId: projectId,
      projectName: projectName,
      category: 'Labor Bonus',
      paymentMode: PaymentMode.cash,
    );
    
    _transactions.add(transaction);
    await _saveTransactions();
    notifyListeners();
  }

  Future<void> addFoodAllowance({
    required String laborId,
    required String laborName,
    required double amount,
    String? projectId,
    String? projectName,
    DateTime? date,
  }) async {
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: TransactionType.expense,
      amount: amount,
      description: 'Food allowance for $laborName',
      date: date ?? DateTime.now(),
      projectId: projectId,
      projectName: projectName,
      category: 'Food Allowance',
      paymentMode: PaymentMode.cash,
    );
    
    _transactions.add(transaction);
    await _saveTransactions();
    notifyListeners();
  }

  Future<void> addAccommodationAllowance({
    required String laborId,
    required String laborName,
    required double amount,
    String? projectId,
    String? projectName,
    DateTime? date,
  }) async {
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: TransactionType.expense,
      amount: amount,
      description: 'Accommodation allowance for $laborName',
      date: date ?? DateTime.now(),
      projectId: projectId,
      projectName: projectName,
      category: 'Accommodation',
      paymentMode: PaymentMode.cash,
    );
    
    _transactions.add(transaction);
    await _saveTransactions();
    notifyListeners();
  }
  Future<void> addLaborAdvance({
    required String laborId,
    required String laborName,
    required double amount,
    String? projectId,
    String? projectName,
    DateTime? date,
  }) async {
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: TransactionType.expense,
      amount: amount,
      description: 'Advance payment to $laborName',
      date: date ?? DateTime.now(),
      projectId: projectId,
      projectName: projectName,
      category: 'Labor Advance',
      paymentMode: PaymentMode.cash,
    );
    
    _transactions.add(transaction);
    await _saveTransactions();
    notifyListeners();
  }

  // Get labor-related expenses for a project
  double getProjectLaborCost(String projectId) {
    return _transactions
        .where((t) => 
          t.projectId == projectId && 
          t.type == TransactionType.expense &&
          (t.category == 'Labor' || 
           t.category == 'Labor Bonus' || 
           t.category == 'Food Allowance' || 
           t.category == 'Accommodation'))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  Map<String, double> getProjectLaborBreakdown(String projectId) {
    final laborTx = _transactions.where((t) => 
      t.projectId == projectId && 
      t.type == TransactionType.expense
    );

    return {
      'salary': laborTx.where((t) => t.category == 'Labor').fold(0.0, (sum, t) => sum + t.amount),
      'bonus': laborTx.where((t) => t.category == 'Labor Bonus').fold(0.0, (sum, t) => sum + t.amount),
      'food': laborTx.where((t) => t.category == 'Food Allowance').fold(0.0, (sum, t) => sum + t.amount),
      'accommodation': laborTx.where((t) => t.category == 'Accommodation').fold(0.0, (sum, t) => sum + t.amount),
    };
  }
}
