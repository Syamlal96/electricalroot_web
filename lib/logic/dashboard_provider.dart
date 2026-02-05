import 'package:flutter/foundation.dart';
import 'project_provider.dart';
import 'transaction_provider.dart';
import '../services/google_drive_service.dart';
import '../services/storage_service.dart';

class DashboardProvider with ChangeNotifier {
  final ProjectProvider projectProvider;
  final TransactionProvider transactionProvider;


  DashboardProvider(this.projectProvider, this.transactionProvider) {
    // Listen to changes in both providers
    projectProvider.addListener(_onDataChanged);
    transactionProvider.addListener(_onDataChanged);
    _checkAndPerformAutoBackup();
  }

  Future<void> _checkAndPerformAutoBackup() async {
    print("🔄 Checking Auto Backup...");
    
    // 1. Local Backup (Always try)
    try {
      await StorageService.saveLocalBackup();
    } catch (e) {
      print("❌ Auto Local Backup Failed: $e");
    }

    // 2. Cloud Backup (If connected)
    try {
      final driveService = GoogleDriveService();
      final user = await driveService.signInSilently();
      if (user != null) {
        final data = await StorageService.getAllData();
        await driveService.uploadBackup(data);
        print("✅ Auto Cloud Backup Complete for ${user.email}");
      } else {
        print("ℹ️ specific user not signed in for Auto Cloud Backup");
      }
    } catch (e) {
      print("❌ Auto Cloud Backup Failed: $e");
    }
  }

  void _onDataChanged() {
    notifyListeners();
  }


  @override
  void dispose() {
    projectProvider.removeListener(_onDataChanged);
    transactionProvider.removeListener(_onDataChanged);
    super.dispose();
  }

  int get ongoingProjectsCount => projectProvider.ongoingProjects.length;
  int get completedProjectsCount => projectProvider.completedProjects.length;

  // Financial data from TransactionProvider
  double get monthIncome => transactionProvider.totalIncome;
  double get monthExpense => transactionProvider.totalExpense;
  double get yearIncome => transactionProvider.totalIncome;
  double get yearExpense => transactionProvider.totalExpense;
  double get yearProfitLoss => yearIncome - yearExpense;

  // Placeholder for future data fetching
  Future<void> loadDashboardData() async {
    // Simulate API/DB delay
    await Future.delayed(const Duration(seconds: 1));
    notifyListeners();
  }
}
