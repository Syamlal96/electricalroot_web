import 'package:flutter/material.dart';
import '../data/models/boq_analysis_model.dart';
import '../services/storage_service.dart';

class BOQEstimateProvider with ChangeNotifier {
  final List<BOQAnalysis> _estimates = [];

  BOQEstimateProvider() {
    print('🚀 BOQEstimateProvider initialized');
    _loadEstimates();
  }

  Future<void> _loadEstimates() async {
    print('📥 BOQEstimateProvider: Loading estimates...');
    try {
      final loaded = await StorageService.loadBOQEstimates();
      _estimates.addAll(loaded);
      print('📥 BOQEstimateProvider: Loaded ${loaded.length} estimates');
    } catch (e) {
      print('❌ BOQEstimateProvider: Load Error: $e');
    }
    notifyListeners();
  }

  Future<void> _saveEstimates() async {
    print('💾 BOQEstimateProvider: Saving ${_estimates.length} estimates...');
    try {
      await StorageService.saveBOQEstimates(_estimates);
    } catch (e) {
      print('❌ BOQEstimateProvider: Save Error: $e');
    }
  }

  List<BOQAnalysis> get allEstimates => _estimates;

  BOQAnalysis? getEstimateById(String id) {
    try {
      return _estimates.firstWhere((e) => e.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> addEstimate(BOQAnalysis estimate) async {
    _estimates.add(estimate);
    await _saveEstimates();
    notifyListeners();
  }

  Future<void> updateEstimate(BOQAnalysis estimate) async {
    final index = _estimates.indexWhere((e) => e.id == estimate.id);
    if (index != -1) {
      _estimates[index] = estimate;
      await _saveEstimates();
      notifyListeners();
    }
  }

  Future<void> deleteEstimate(String id) async {
    _estimates.removeWhere((e) => e.id == id);
    await _saveEstimates();
    notifyListeners();
  }

  // Analysis helpers
  double getTotalPotentialProfit() {
    return _estimates.fold(0.0, (sum, e) => sum + e.projectedProfit);
  }

  List<BOQAnalysis> getRecentEstimates({int limit = 5}) {
    // Since BOQAnalysis doesn't have createdDate, just return first N
    return _estimates.take(limit).toList();
  }
}
