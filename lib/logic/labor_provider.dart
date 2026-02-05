import 'package:flutter/material.dart';
import '../data/models/labor_model.dart';
import '../data/models/labor_attendance_model.dart';
import '../data/models/labor_bonus_model.dart';
import '../services/storage_service.dart';

class LaborProvider with ChangeNotifier {
  final List<LaborModel> _laborers = [];
  final List<LaborAttendanceModel> _attendance = [];
  final List<LaborBonusModel> _bonuses = [];

  LaborProvider() {
    print('🚀 LaborProvider initialized');
    _loadData();
  }

  Future<void> _loadData() async {
    print('📥 LaborProvider: Loading labor data...');
    try {
      final loadedLaborers = await StorageService.loadLaborRecords();
      final loadedAttendance = await StorageService.loadLaborAttendance();
      final loadedBonuses = await StorageService.loadLaborBonuses();
      
      _laborers.addAll(loadedLaborers);
      _attendance.addAll(loadedAttendance);
      _bonuses.addAll(loadedBonuses);
      
      print('📥 LaborProvider: Loaded ${loadedLaborers.length} laborers, ${loadedAttendance.length} attendance records, ${loadedBonuses.length} bonuses');
    } catch (e) {
      print('❌ LaborProvider: Load Error: $e');
    }
    notifyListeners();
  }

  Future<void> _saveLaborers() async {
    print('💾 LaborProvider: Saving ${_laborers.length} laborers...');
    try {
      await StorageService.saveLaborRecords(_laborers);
    } catch (e) {
      print('❌ LaborProvider: Save Error: $e');
    }
  }

  Future<void> _saveAttendance() async {
    print('💾 LaborProvider: Saving ${_attendance.length} attendance records...');
    try {
      await StorageService.saveLaborAttendance(_attendance);
    } catch (e) {
      print('❌ LaborProvider: Save Error: $e');
    }
  }

  Future<void> _saveBonuses() async {
    print('💾 LaborProvider: Saving ${_bonuses.length} bonuses...');
    try {
      await StorageService.saveLaborBonuses(_bonuses);
    } catch (e) {
      print('❌ LaborProvider: Save Error: $e');
    }
  }

  // Getters
  List<LaborModel> get allLaborers => _laborers;
  List<LaborModel> get activeLaborers => _laborers.where((l) => l.isActive).toList();
  
  List<LaborModel> getLaborsByCategory(LaborCategory category) {
    return _laborers.where((l) => l.category == category && l.isActive).toList();
  }

  List<LaborModel> getLaborsByProject(String projectId) {
    return _laborers.where((l) => l.currentProjectId == projectId && l.isActive).toList();
  }

  LaborModel? getLaborById(String id) {
    try {
      return _laborers.firstWhere((l) => l.id == id);
    } catch (e) {
      return null;
    }
  }

  // Labor CRUD
  Future<void> addLabor(LaborModel labor) async {
    _laborers.add(labor);
    await _saveLaborers();
    notifyListeners();
  }

  Future<void> updateLabor(LaborModel updatedLabor) async {
    final index = _laborers.indexWhere((l) => l.id == updatedLabor.id);
    if (index != -1) {
      _laborers[index] = updatedLabor;
      await _saveLaborers();
      notifyListeners();
    }
  }

  Future<void> deleteLabor(String id) async {
    final index = _laborers.indexWhere((l) => l.id == id);
    if (index != -1) {
      _laborers[index] = _laborers[index].copyWith(isActive: false);
      await _saveLaborers();
      notifyListeners();
    }
  }

  // Project Assignment
  Future<void> assignToProject(String laborId, String projectId, String projectName) async {
    final index = _laborers.indexWhere((l) => l.id == laborId);
    if (index != -1) {
      _laborers[index] = _laborers[index].copyWith(
        currentProjectId: projectId,
        currentProjectName: projectName,
      );
      await _saveLaborers();
      notifyListeners();
    }
  }

  Future<void> unassignFromProject(String laborId) async {
    final index = _laborers.indexWhere((l) => l.id == laborId);
    if (index != -1) {
      _laborers[index] = _laborers[index].copyWith(
        currentProjectId: null,
        currentProjectName: null,
      );
      await _saveLaborers();
      notifyListeners();
    }
  }

  // Attendance Management
  Future<void> markAttendance(String laborId, DateTime date, double attendanceValue, String? projectId, String? projectName, {String? notes}) async {
    // Check if attendance already exists for this date
    final existingIndex = _attendance.indexWhere(
      (a) => a.laborId == laborId && 
             a.date.year == date.year && 
             a.date.month == date.month && 
             a.date.day == date.day
    );

    final attendanceRecord = LaborAttendanceModel(
      id: existingIndex != -1 ? _attendance[existingIndex].id : DateTime.now().millisecondsSinceEpoch.toString(),
      laborId: laborId,
      date: date,
      attendanceValue: attendanceValue,
      projectId: projectId,
      projectName: projectName,
      notes: notes,
    );

    if (existingIndex != -1) {
      _attendance[existingIndex] = attendanceRecord;
    } else {
      _attendance.add(attendanceRecord);
    }

    await _saveAttendance();
    notifyListeners();
  }

  List<LaborAttendanceModel> getAttendanceForLabor(String laborId, DateTime startDate, DateTime endDate) {
    return _attendance.where((a) => 
      a.laborId == laborId &&
      a.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
      a.date.isBefore(endDate.add(const Duration(days: 1)))
    ).toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  double getTotalAttendanceDays(String laborId, DateTime startDate, DateTime endDate) {
    return _attendance.where((a) => 
      a.laborId == laborId &&
      a.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
      a.date.isBefore(endDate.add(const Duration(days: 1)))
    ).fold(0.0, (sum, item) => sum + item.attendanceValue);
  }
  
  // Deprecated helper for backward compatibility
  int getDaysPresent(String laborId, DateTime startDate, DateTime endDate) {
     return getTotalAttendanceDays(laborId, startDate, endDate).ceil(); 
  }

  // Salary Calculation
  double calculateSalary(String laborId, DateTime startDate, DateTime endDate) {
    final labor = getLaborById(laborId);
    if (labor == null) return 0.0;

    final daysWorked = getTotalAttendanceDays(laborId, startDate, endDate);
    return labor.dailyRate * daysWorked;
  }

  Map<String, double> calculateAllowances(String laborId, DateTime startDate, DateTime endDate) {
    final labor = getLaborById(laborId);
    if (labor == null) return {'food': 0.0, 'accommodation': 0.0};

    final daysWorked = getTotalAttendanceDays(laborId, startDate, endDate);
    
    return {
      'food': (labor.foodAllowance ?? 0.0) * daysWorked,
      'accommodation': (labor.accommodationAllowance ?? 0.0) * daysWorked,
    };
  }

  double getTotalCompensation(String laborId, DateTime startDate, DateTime endDate) {
    final salary = calculateSalary(laborId, startDate, endDate);
    final allowances = calculateAllowances(laborId, startDate, endDate);
    final bonuses = getTotalBonuses(laborId, startDate, endDate);
    
    return salary + (allowances['food'] ?? 0.0) + (allowances['accommodation'] ?? 0.0) + bonuses;
  }

  double getLifetimeEarnings(String laborId) {
    final labor = getLaborById(laborId);
    if (labor == null) return 0.0;

    // Attendance-based earnings
    // Note: This uses current rate for past attendance. Ideally, rate history should be tracked.
    final totalDays = _attendance.where((a) => a.laborId == laborId)
        .fold(0.0, (sum, item) => sum + item.attendanceValue);
        
    final salary = totalDays * labor.dailyRate;
    final food = totalDays * (labor.foodAllowance ?? 0.0);
    final acc = totalDays * (labor.accommodationAllowance ?? 0.0);
    
    // Bonuses
    final totalBonuses = _bonuses.where((b) => b.laborId == laborId)
        .fold(0.0, (sum, b) => sum + b.amount);

    return salary + food + acc + totalBonuses;
  }

  // Bonus Management
  Future<void> addBonus(LaborBonusModel bonus) async {
    _bonuses.add(bonus);
    await _saveBonuses();
    notifyListeners();
  }

  List<LaborBonusModel> getBonusesForLabor(String laborId) {
    return _bonuses.where((b) => b.laborId == laborId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> markBonusPaid(String bonusId) async {
    final index = _bonuses.indexWhere((b) => b.id == bonusId);
    if (index != -1) {
      _bonuses[index] = _bonuses[index].copyWith(status: BonusStatus.paid);
      await _saveBonuses();
      notifyListeners();
    }
  }

  double getTotalBonuses(String laborId, DateTime startDate, DateTime endDate) {
    return _bonuses.where((b) => 
      b.laborId == laborId &&
      b.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
      b.date.isBefore(endDate.add(const Duration(days: 1)))
    ).fold(0.0, (sum, bonus) => sum + bonus.amount);
  }

  List<LaborBonusModel> getPendingBonuses(String laborId) {
    return _bonuses.where((b) => b.laborId == laborId && b.status == BonusStatus.pending).toList();
  }
}
