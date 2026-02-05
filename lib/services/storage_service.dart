import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../data/models/project_model.dart';
import '../data/models/boq_analysis_model.dart'; 
import '../data/models/field_details_model.dart'; // Add this
import '../data/models/transaction_model.dart';
import '../data/models/asset_model.dart';
import '../data/models/labor_model.dart';
import '../data/models/labor_attendance_model.dart';
import '../data/models/labor_bonus_model.dart';
import '../data/models/boq_analysis_model.dart';
import '../data/models/company_profile_model.dart';

class StorageService {
  static const String _projectsKey = 'projects';
  static const String _transactionsKey = 'transactions';
  static const String _laborKey = 'labor_records';
  static const String _attendanceKey = 'labor_attendance';
  static const String _bonusesKey = 'labor_bonuses';
  static const String _boqEstimatesKey = 'boq_estimates';
  static const String _companyProfileKey = 'company_profile';
  static const String _countersKey = 'document_counters'; // { "INV_FY24-25": 10, "REP_FY24-25": 5 }

  // Get Next Document Number
  static Future<int> getNextDocumentId(String prefix, String financialYear) async {
    print('🔢 Getting next ID for $prefix in $financialYear...');
    final prefs = await SharedPreferences.getInstance();
    final countersString = prefs.getString(_countersKey);
    Map<String, dynamic> counters = {};
    if (countersString != null) {
      counters = jsonDecode(countersString);
    }
    
    final key = "${prefix}_$financialYear";
    final currentCount = counters[key] ?? 0;
    final nextCount = currentCount + 1;
    
    // Auto-increment and save
    counters[key] = nextCount;
    await prefs.setString(_countersKey, jsonEncode(counters));
    print('✅ New ID for $key is $nextCount');
    
    return nextCount;
  }

  // Save Company Profile
  static Future<void> saveCompanyProfile(CompanyProfileModel profile) async {
    print('💾 Saving Company Profile...');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_companyProfileKey, jsonEncode(profile.toJson()));
    print('✅ Company Profile saved successfully');
  }

  // Load Company Profile
  static Future<CompanyProfileModel> loadCompanyProfile() async {
    print('📂 Loading Company Profile...');
    final prefs = await SharedPreferences.getInstance();
    final profileString = prefs.getString(_companyProfileKey);
    
    if (profileString == null) {
      print('⚠️ No saved profile found, using default');
      return CompanyProfileModel.defaultProfile();
    }

    try {
      final json = jsonDecode(profileString);
      return CompanyProfileModel.fromJson(json);
    } catch (e) {
      print('❌ Error loading profile: $e');
      return CompanyProfileModel.defaultProfile();
    }
  }

  // Save Projects
  static Future<void> saveProjects(List<ProjectModel> projects) async {
    print('💾 Saving ${projects.length} projects...');
    final prefs = await SharedPreferences.getInstance();
    final projectsJson = projects.map((p) => {
      'id': p.id,
      'name': p.name,
      'type': p.type.name,
      'clientName': p.clientName,
      'estimatedAmount': p.estimatedAmount,
      'startDate': p.startDate.toIso8601String(),
      'endDate': p.endDate?.toIso8601String(),
      'status': p.status.name,
      'workCompletedDate': p.workCompletedDate?.toIso8601String(),
      'ksebDetails': p.ksebDetails?.toJson(),
      'subContractDetails': p.subContractDetails?.toJson(),
      'wiringWorkDetails': p.wiringWorkDetails?.toJson(),
      'materialSupplyDetails': p.materialSupplyDetails?.toJson(),
      'otherDetails': p.otherDetails,
      'boqAnalysis': p.boqAnalysis?.toJson(),
      'fieldDetails': p.fieldDetails?.toJson(),
      'selfDeclaration': p.selfDeclaration,
      'isWorkWhileAbroad': p.isWorkWhileAbroad,
      'photoPaths': p.photoPaths,
      'finalBillAmount': p.finalBillAmount,
    }).toList();
    await prefs.setString(_projectsKey, jsonEncode(projectsJson));
    print('✅ Projects saved successfully');
  }

  // Load Projects
  static Future<List<ProjectModel>> loadProjects() async {
    print('📂 Loading projects...');
    final prefs = await SharedPreferences.getInstance();
    final projectsString = prefs.getString(_projectsKey);
    if (projectsString == null) {
      print('⚠️ No saved projects found');
      return [];
    }

    List<dynamic> projectsJson;
    try {
      projectsJson = jsonDecode(projectsString) as List;
    } catch (e) {
      print('❌ Error decoding projects JSON: $e');
      return [];
    }

    final List<ProjectModel> projects = [];
    
    for (var json in projectsJson) {
      try {
        // Handle BOQ Analysis Loading
        BOQAnalysis? boqAnalysis;
        if (json['boqAnalysis'] != null) {
           boqAnalysis = BOQAnalysis.fromJson(json['boqAnalysis']);
        }

        // Handle FieldDetails
        FieldDetails? fieldDetails;
        if (json['fieldDetails'] != null) {
          fieldDetails = FieldDetails.fromJson(json['fieldDetails']);
        }

        // Handle Details Loading using fromJson
        KSEBDetails? ksebDetails;
        if (json['ksebDetails'] != null) {
          ksebDetails = KSEBDetails.fromJson(json['ksebDetails']);
        }

        SubContractDetails? subContractDetails;
        if (json['subContractDetails'] != null) {
          subContractDetails = SubContractDetails.fromJson(json['subContractDetails']);
        }

        WiringWorkDetails? wiringWorkDetails;
        if (json['wiringWorkDetails'] != null) {
          wiringWorkDetails = WiringWorkDetails.fromJson(json['wiringWorkDetails']);
        }

        MaterialSupplyDetails? materialSupplyDetails;
        if (json['materialSupplyDetails'] != null) {
          materialSupplyDetails = MaterialSupplyDetails.fromJson(json['materialSupplyDetails']);
        }

        final project = ProjectModel(
          id: json['id'],
          name: json['name'],
          type: ProjectType.values.firstWhere((e) => e.name == json['type']),
          clientName: json['clientName'],
          estimatedAmount: json['estimatedAmount'],
          startDate: DateTime.parse(json['startDate']),
          endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
          status: ProjectStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => ProjectStatus.ongoing),
          workCompletedDate: json['workCompletedDate'] != null ? DateTime.parse(json['workCompletedDate']) : null,
          ksebDetails: ksebDetails,
          subContractDetails: subContractDetails,
          wiringWorkDetails: wiringWorkDetails,
          materialSupplyDetails: materialSupplyDetails,
          otherDetails: json['otherDetails'] != null ? Map<String, dynamic>.from(json['otherDetails']) : null,
          boqAnalysis: boqAnalysis,
          fieldDetails: fieldDetails,
          selfDeclaration: json['selfDeclaration'],
          isWorkWhileAbroad: json['isWorkWhileAbroad'] ?? false,
          photoPaths: (json['photoPaths'] as List?)?.map((e) => e.toString()).toList() ?? [],
          finalBillAmount: json['finalBillAmount'],
        );
        projects.add(project);
      } catch (e) {
        print('❌ Error loading project ${json['id'] ?? 'unknown'}: $e');
        // Continue to next item
      }
    }
    
    print('✅ Loaded ${projects.length} projects (${projectsJson.length - projects.length} failed)');
    return projects;
  }

  // Save Transactions
  static Future<void> saveTransactions(List<Transaction> transactions) async {
    print('💾 Saving ${transactions.length} transactions...');
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = transactions.map((t) => {
      'id': t.id,
      'type': t.type.name,
      'amount': t.amount,
      'description': t.description,
      'date': t.date.toIso8601String(),
      'projectId': t.projectId,
      'projectName': t.projectName,
      'category': t.category,
      'paymentMode': t.paymentMode.name,
      'isTaxable': t.isTaxable,
      'taxPercentage': t.taxPercentage,
      'cgst': t.cgst,
      'sgst': t.sgst,
      'igst': t.igst,
    }).toList();
    await prefs.setString(_transactionsKey, jsonEncode(transactionsJson));
    print('✅ Transactions saved successfully');
  }

  // Load Transactions
  static Future<List<Transaction>> loadTransactions() async {
    print('📂 Loading transactions...');
    final prefs = await SharedPreferences.getInstance();
    final transactionsString = prefs.getString(_transactionsKey);
    if (transactionsString == null) {
      print('⚠️ No saved transactions found');
      return [];
    }

    List<dynamic> transactionsJson;
    try {
      transactionsJson = jsonDecode(transactionsString) as List;
    } catch (e) {
      print('❌ Error decoding transactions JSON: $e');
      return [];
    }

    final List<Transaction> transactions = [];
    
    for (var json in transactionsJson) {
      try {
        final transaction = Transaction(
          id: json['id'],
          type: TransactionType.values.firstWhere((e) => e.name == json['type']),
          amount: json['amount'],
          description: json['description'],
          date: DateTime.parse(json['date']),
          projectId: json['projectId'],
          projectName: json['projectName'],
          category: json['category'],
          paymentMode: json['paymentMode'] != null 
              ? PaymentMode.values.firstWhere(
                  (e) => e.name == json['paymentMode'], 
                  orElse: () => PaymentMode.cash
                ) 
              : PaymentMode.cash,
          isTaxable: json['isTaxable'] ?? false,
          taxPercentage: json['taxPercentage'],
          cgst: json['cgst'],
          sgst: json['sgst'],
          igst: json['igst'],
        );
        transactions.add(transaction);
      } catch (e) {
        print('❌ Error loading transaction ${json['id'] ?? 'unknown'}: $e');
        // Continue to next item
      }
    }

    print('✅ Loaded ${transactions.length} transactions (${transactionsJson.length - transactions.length} failed)');
    return transactions;
  }

  static const String _assetsKey = 'assets';

  // Save Assets
  static Future<void> saveAssets(List<AssetModel> assets) async {
    print('💾 Saving ${assets.length} assets...');
    final prefs = await SharedPreferences.getInstance();
    final assetsJson = assets.map((a) => a.toJson()).toList();
    await prefs.setString(_assetsKey, jsonEncode(assetsJson));
    print('✅ Assets saved successfully');
  }

  // Load Assets
  static Future<List<AssetModel>> loadAssets() async {
    print('📂 Loading assets...');
    final prefs = await SharedPreferences.getInstance();
    final assetsString = prefs.getString(_assetsKey);
    if (assetsString == null) {
      print('⚠️ No saved assets found');
      return [];
    }

    List<dynamic> assetsJson;
    try {
      assetsJson = jsonDecode(assetsString) as List;
    } catch (e) {
      print('❌ Error decoding assets JSON: $e');
      return [];
    }

    final List<AssetModel> assets = [];

    for (var json in assetsJson) {
      try {
        assets.add(AssetModel.fromJson(json));
      } catch (e) {
        print('❌ Error loading asset ${json['id'] ?? 'unknown'}: $e');
      }
    }

    print('✅ Loaded ${assets.length} assets (${assetsJson.length - assets.length} failed)');
    return assets;
  }

  // Save Labor Records
  static Future<void> saveLaborRecords(List<LaborModel> laborers) async {
    print('💾 Saving ${laborers.length} labor records...');
    final prefs = await SharedPreferences.getInstance();
    final laborJson = laborers.map((l) => l.toJson()).toList();
    await prefs.setString(_laborKey, jsonEncode(laborJson));
    print('✅ Labor records saved successfully');
  }

  // Load Labor Records
  static Future<List<LaborModel>> loadLaborRecords() async {
    print('📂 Loading labor records...');
    final prefs = await SharedPreferences.getInstance();
    final laborString = prefs.getString(_laborKey);
    if (laborString == null) {
      print('⚠️ No saved labor records found');
      return [];
    }

    List<dynamic> laborJson;
    try {
      laborJson = jsonDecode(laborString) as List;
    } catch (e) {
      print('❌ Error decoding labor JSON: $e');
      return [];
    }

    final List<LaborModel> laborers = [];
    for (var json in laborJson) {
      try {
        laborers.add(LaborModel.fromJson(json));
      } catch (e) {
        print('❌ Error loading labor ${json['id'] ?? 'unknown'}: $e');
      }
    }

    print('✅ Loaded ${laborers.length} labor records (${laborJson.length - laborers.length} failed)');
    return laborers;
  }

  // Save Labor Attendance
  static Future<void> saveLaborAttendance(List<LaborAttendanceModel> attendance) async {
    print('💾 Saving ${attendance.length} attendance records...');
    final prefs = await SharedPreferences.getInstance();
    final attendanceJson = attendance.map((a) => a.toJson()).toList();
    await prefs.setString(_attendanceKey, jsonEncode(attendanceJson));
    print('✅ Attendance records saved successfully');
  }

  // Load Labor Attendance
  static Future<List<LaborAttendanceModel>> loadLaborAttendance() async {
    print('📂 Loading attendance records...');
    final prefs = await SharedPreferences.getInstance();
    final attendanceString = prefs.getString(_attendanceKey);
    if (attendanceString == null) {
      print('⚠️ No saved attendance records found');
      return [];
    }

    List<dynamic> attendanceJson;
    try {
      attendanceJson = jsonDecode(attendanceString) as List;
    } catch (e) {
      print('❌ Error decoding attendance JSON: $e');
      return [];
    }

    final List<LaborAttendanceModel> attendance = [];
    for (var json in attendanceJson) {
      try {
        attendance.add(LaborAttendanceModel.fromJson(json));
      } catch (e) {
        print('❌ Error loading attendance ${json['id'] ?? 'unknown'}: $e');
      }
    }

    print('✅ Loaded ${attendance.length} attendance records (${attendanceJson.length - attendance.length} failed)');
    return attendance;
  }

  // Save Labor Bonuses
  static Future<void> saveLaborBonuses(List<LaborBonusModel> bonuses) async {
    print('💾 Saving ${bonuses.length} bonus records...');
    final prefs = await SharedPreferences.getInstance();
    final bonusesJson = bonuses.map((b) => b.toJson()).toList();
    await prefs.setString(_bonusesKey, jsonEncode(bonusesJson));
    print('✅ Bonus records saved successfully');
  }

  // Load Labor Bonuses
  static Future<List<LaborBonusModel>> loadLaborBonuses() async {
    print('📂 Loading bonus records...');
    final prefs = await SharedPreferences.getInstance();
    final bonusesString = prefs.getString(_bonusesKey);
    if (bonusesString == null) {
      print('⚠️ No saved bonus records found');
      return [];
    }

    List<dynamic> bonusesJson;
    try {
      bonusesJson = jsonDecode(bonusesString) as List;
    } catch (e) {
      print('❌ Error decoding bonuses JSON: $e');
      return [];
    }

    final List<LaborBonusModel> bonuses = [];
    for (var json in bonusesJson) {
      try {
        bonuses.add(LaborBonusModel.fromJson(json));
      } catch (e) {
        print('❌ Error loading bonus ${json['id'] ?? 'unknown'}: $e');
      }
    }

    print('✅ Loaded ${bonuses.length} bonus records (${bonusesJson.length - bonuses.length} failed)');
    return bonuses;
  }

  // Save BOQ Estimates
  static Future<void> saveBOQEstimates(List<BOQAnalysis> estimates) async {
    print('💾 Saving ${estimates.length} BOQ estimates...');
    final prefs = await SharedPreferences.getInstance();
    final estimatesJson = estimates.map((e) => e.toJson()).toList();
    await prefs.setString(_boqEstimatesKey, jsonEncode(estimatesJson));
    print('✅ BOQ estimates saved successfully');
  }

  // Load BOQ Estimates
  static Future<List<BOQAnalysis>> loadBOQEstimates() async {
    print('📂 Loading BOQ estimates...');
    final prefs = await SharedPreferences.getInstance();
    final estimatesString = prefs.getString(_boqEstimatesKey);
    if (estimatesString == null) {
      print('⚠️ No saved BOQ estimates found');
      return [];
    }

    List<dynamic> estimatesJson;
    try {
      estimatesJson = jsonDecode(estimatesString) as List;
    } catch (e) {
      print('❌ Error decoding BOQ estimates JSON: $e');
      return [];
    }

    final List<BOQAnalysis> estimates = [];
    for (var json in estimatesJson) {
      try {
        estimates.add(BOQAnalysis.fromJson(json));
      } catch (e) {
        print('❌ Error loading BOQ estimate ${json['id'] ?? 'unknown'}: $e');
      }
    }

    print('✅ Loaded ${estimates.length} BOQ estimates (${estimatesJson.length - estimates.length} failed)');
    return estimates;
  }

  // Export All Data
  static Future<Map<String, dynamic>> getAllData() async {
    final prefs = await SharedPreferences.getInstance();
    final projects = prefs.getString(_projectsKey);
    final transactions = prefs.getString(_transactionsKey);
    final assets = prefs.getString(_assetsKey);
    final labor = prefs.getString(_laborKey);
    final attendance = prefs.getString(_attendanceKey);
    final bonuses = prefs.getString(_bonusesKey);
    final boqEstimates = prefs.getString(_boqEstimatesKey);

    return {
      'projects': projects != null ? jsonDecode(projects) : [],
      'transactions': transactions != null ? jsonDecode(transactions) : [],
      'assets': assets != null ? jsonDecode(assets) : [],
      'labor': labor != null ? jsonDecode(labor) : [],
      'attendance': attendance != null ? jsonDecode(attendance) : [],
      'bonuses': bonuses != null ? jsonDecode(bonuses) : [],
      'boqEstimates': boqEstimates != null ? jsonDecode(boqEstimates) : [],
      'version': 1, // Schema version
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  // Restore All Data
  static Future<String> restoreAllData(Map<String, dynamic> data) async {
    print('🔄 Restoring data (Overwrite)...');
    final prefs = await SharedPreferences.getInstance();
    
    int projCount = 0;
    int txCount = 0;
    int assetCount = 0;
    int laborCount = 0;
    int attendanceCount = 0;
    int bonusCount = 0;

    if (data.containsKey('projects')) {
      final list = data['projects'] as List;
      projCount = list.length;
      await prefs.setString(_projectsKey, jsonEncode(list));
    }
    if (data.containsKey('transactions')) {
      final list = data['transactions'] as List;
      txCount = list.length;
      await prefs.setString(_transactionsKey, jsonEncode(list));
    }
    if (data.containsKey('assets')) {
      final list = data['assets'] as List;
      assetCount = list.length;
      await prefs.setString(_assetsKey, jsonEncode(list));
    }
    if (data.containsKey('labor')) {
      final list = data['labor'] as List;
      laborCount = list.length;
      await prefs.setString(_laborKey, jsonEncode(list));
    }
    if (data.containsKey('attendance')) {
      final list = data['attendance'] as List;
      attendanceCount = list.length;
      await prefs.setString(_attendanceKey, jsonEncode(list));
    }
    if (data.containsKey('bonuses')) {
      final list = data['bonuses'] as List;
      bonusCount = list.length;
      await prefs.setString(_bonusesKey, jsonEncode(list));
    }
    if (data.containsKey('boqEstimates')) {
      final list = data['boqEstimates'] as List;
      await prefs.setString(_boqEstimatesKey, jsonEncode(list));
    }
    
    final summary = 'Restored: $projCount Projects, $txCount Transactions, $assetCount Assets, $laborCount Labor, $attendanceCount Attendance, $bonusCount Bonuses';
    print('✅ $summary');
    return summary;
  }

  // Merge Data (Combine Restore)
  static Future<String> mergeData(Map<String, dynamic> backupData) async {
    print('🔄 Merging data...');
    
    int addedProjects = 0;
    int addedTx = 0;
    int addedAssets = 0;

    // 1. Merge Projects
    if (backupData.containsKey('projects')) {
      final currentProjects = await loadProjects(); // Defensive load
      // But we need the RAW JSON list to append to
      final prefs = await SharedPreferences.getInstance();
      final currentProjectsString = prefs.getString(_projectsKey);
      
      List<dynamic> currentProjectsJson = [];
       if (currentProjectsString != null) {
        try {
          currentProjectsJson = jsonDecode(currentProjectsString);
        } catch (_) {}
      }
      
      final currentIds = currentProjectsJson.map((e) => e['id']).toSet();
      final backupProjectsJson = backupData['projects'] as List;
      
      for (var item in backupProjectsJson) {
        if (!currentIds.contains(item['id'])) {
          currentProjectsJson.add(item);
          addedProjects++;
        }
      }
      
      await prefs.setString(_projectsKey, jsonEncode(currentProjectsJson));
    }

    // 2. Merge Transactions
    if (backupData.containsKey('transactions')) {
      final prefs = await SharedPreferences.getInstance();
      final currentTxString = prefs.getString(_transactionsKey);
      List<dynamic> currentTxJson = [];
      if (currentTxString != null) {
        try {
          currentTxJson = jsonDecode(currentTxString);
        } catch (_) {}
      }
      
      final currentTxIds = currentTxJson.map((e) => e['id']).toSet();
      final backupTxJson = backupData['transactions'] as List;
      
      for (var item in backupTxJson) {
        if (!currentTxIds.contains(item['id'])) {
          currentTxJson.add(item);
          addedTx++;
        }
      }
      
      await prefs.setString(_transactionsKey, jsonEncode(currentTxJson));
    }

    // 3. Merge Assets
    if (backupData.containsKey('assets')) {
      final prefs = await SharedPreferences.getInstance();
      final currentAssetsString = prefs.getString(_assetsKey);
      List<dynamic> currentAssetsJson = [];
      if (currentAssetsString != null) {
        try {
          currentAssetsJson = jsonDecode(currentAssetsString);
        } catch (_) {}
      }
      
      final currentAssetIds = currentAssetsJson.map((e) => e['id']).toSet();
      final backupAssetsJson = backupData['assets'] as List;
      
      for (var item in backupAssetsJson) {
        if (!currentAssetIds.contains(item['id'])) {
          currentAssetsJson.add(item);
          addedAssets++;
        }
      }
      
      await prefs.setString(_assetsKey, jsonEncode(currentAssetsJson));
    }
    
    // 4. Merge Labor Records
    if (backupData.containsKey('labor')) {
      final prefs = await SharedPreferences.getInstance();
      final currentLaborString = prefs.getString(_laborKey);
      List<dynamic> currentLaborJson = [];
      if (currentLaborString != null) {
        try {
          currentLaborJson = jsonDecode(currentLaborString);
        } catch (_) {}
      }
      
      final currentLaborIds = currentLaborJson.map((e) => e['id']).toSet();
      final backupLaborJson = backupData['labor'] as List;
      int addedLabor = 0;
      
      for (var item in backupLaborJson) {
        if (!currentLaborIds.contains(item['id'])) {
          currentLaborJson.add(item);
          addedLabor++;
        }
      }
      
      await prefs.setString(_laborKey, jsonEncode(currentLaborJson));
    }

    // 5. Merge Attendance Records
    if (backupData.containsKey('attendance')) {
      final prefs = await SharedPreferences.getInstance();
      final currentAttendanceString = prefs.getString(_attendanceKey);
      List<dynamic> currentAttendanceJson = [];
      if (currentAttendanceString != null) {
        try {
          currentAttendanceJson = jsonDecode(currentAttendanceString);
        } catch (_) {}
      }
      
      final currentAttendanceIds = currentAttendanceJson.map((e) => e['id']).toSet();
      final backupAttendanceJson = backupData['attendance'] as List;
      int addedAttendance = 0;
      
      for (var item in backupAttendanceJson) {
        if (!currentAttendanceIds.contains(item['id'])) {
          currentAttendanceJson.add(item);
          addedAttendance++;
        }
      }
      
      await prefs.setString(_attendanceKey, jsonEncode(currentAttendanceJson));
    }

    // 6. Merge Bonuses
    if (backupData.containsKey('bonuses')) {
      final prefs = await SharedPreferences.getInstance();
      final currentBonusesString = prefs.getString(_bonusesKey);
      List<dynamic> currentBonusesJson = [];
      if (currentBonusesString != null) {
        try {
          currentBonusesJson = jsonDecode(currentBonusesString);
        } catch (_) {}
      }
      
      final currentBonusIds = currentBonusesJson.map((e) => e['id']).toSet();
      final backupBonusesJson = backupData['bonuses'] as List;
      int addedBonuses = 0;
      
      for (var item in backupBonusesJson) {
        if (!currentBonusIds.contains(item['id'])) {
          currentBonusesJson.add(item);
          addedBonuses++;
        }
      }
      
      await prefs.setString(_bonusesKey, jsonEncode(currentBonusesJson));
    }
    
    final summary = 'Merged: +$addedProjects Projects, +$addedTx Transactions, +$addedAssets Assets + Labor Data';
    print('✅ $summary');
    return summary;
  }

  // Save to Local File
  static Future<String> saveLocalBackup() async {
    if (kIsWeb) {
      print('⚠️ Local backup saving is not supported on Web directly in this mode.');
      return "Not supported on Web";
    }
    try {
      final data = await getAllData();
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/electrical_root_backup_${DateTime.now().millisecondsSinceEpoch}.json');
      await file.writeAsString(jsonEncode(data));
      print('✅ Local backup saved to: ${file.path}');
      return file.path;
    } catch (e) {
      print('❌ Local backup failed: $e');
      throw e;
    }
  }
}
