import 'package:flutter/material.dart';
import '../data/models/project_model.dart';
import '../services/storage_service.dart';

class ProjectProvider with ChangeNotifier {
  final List<ProjectModel> _projects = [];

  ProjectProvider() {
    print('🚀 ProjectProvider initialized');
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    print('📥 ProjectProvider: Loading projects...');
    try {
      final loadedProjects = await StorageService.loadProjects();
      _projects.addAll(loadedProjects);
      print('📥 ProjectProvider: Added ${loadedProjects.length} projects to list');
    } catch (e) {
      print('❌ ProjectProvider: Load Error: $e');
    }
    notifyListeners();
  }

  Future<void> _saveProjects() async {
    print('💾 ProjectProvider: Saving ${_projects.length} projects...');
    try {
      await StorageService.saveProjects(_projects);
    } catch (e) {
      print('❌ ProjectProvider: Save Error: $e');
    }
  }

  List<ProjectModel> get allProjects => _projects; // Renamed from 'projects'

  List<ProjectModel> get ksebProjects => 
      _projects.where((p) => p.type == ProjectType.ksebContract).toList();
      
  List<ProjectModel> get subContractProjects => 
      _projects.where((p) => p.type == ProjectType.subContractTaken).toList();
      
  List<ProjectModel> get autoCadProjects => 
      _projects.where((p) => p.type == ProjectType.autoCad).toList();

  List<ProjectModel> get wiringProjects => 
      _projects.where((p) => p.type == ProjectType.wiringWork).toList();

  List<ProjectModel> get ongoingProjects =>
      _projects.where((p) => p.status == ProjectStatus.ongoing || p.status == ProjectStatus.workCompleted).toList();

  List<ProjectModel> get completedProjects =>
      _projects.where((p) => p.status == ProjectStatus.completed).toList();
      
  List<ProjectModel> get pendingCertificateProjects =>
      _projects.where((p) => p.status == ProjectStatus.workCompleted).toList();

  List<ProjectModel> get pendingKsebNotificationProjects => _projects
      .where((p) => p.wiringWorkDetails?.needsKsebNotification == true)
      .toList();

  void addProject(ProjectModel project) async {
    _projects.add(project);
    await _saveProjects();
    notifyListeners();
  }
  
  void updateStatus(String id, ProjectStatus newStatus) async {
    print('🔄 Updating project $id status to ${newStatus.name}');
    final index = _projects.indexWhere((p) => p.id == id);
    if (index != -1) {
      final old = _projects[index];
      print('   Old status: ${old.status.name}');
      _projects[index] = old.copyWith(
        status: newStatus,
        endDate: newStatus == ProjectStatus.completed ? DateTime.now() : old.endDate,
        workCompletedDate: newStatus == ProjectStatus.workCompleted ? DateTime.now() : old.workCompletedDate,
      );
      print('   New status: ${_projects[index].status.name}');
      print('   Total projects: ${_projects.length}');
      print('   Ongoing: ${ongoingProjects.length}, Completed: ${completedProjects.length}');
      await _saveProjects();
      notifyListeners();
      print('✅ Status update complete');
    } else {
      print('❌ Project not found: $id');
    }
  }

  void updateKsebDetails(String projectId, KSEBDetails details) async {
    final index = _projects.indexWhere((p) => p.id == projectId);
    if (index != -1) {
      final old = _projects[index];
      _projects[index] = old.copyWith(
        ksebDetails: details,
      );
      await _saveProjects();
      notifyListeners();
    }
  }

  void updateProject(ProjectModel updatedProject) async {
    final index = _projects.indexWhere((p) => p.id == updatedProject.id);
    if (index != -1) {
      _projects[index] = updatedProject;
      await _saveProjects();
      notifyListeners();
    }
  }

  void addBoqItem(String projectId, BOQItem item) {
    final index = _projects.indexWhere((p) => p.id == projectId);
    if (index != -1) {
      final old = _projects[index];
      
      // If ksebDetails is null, initialize it to support BOQ items for general projects
      final currentKseb = old.ksebDetails ?? KSEBDetails(
        uniqueId: DateTime.now().millisecondsSinceEpoch.toString(),
        workCode: "GEN-BOQ",
        isTender: false,
        number: "N/A",
      );
      
      final newItems = List<BOQItem>.from(currentKseb.boqItems)..add(item);
      
      final newKseb = KSEBDetails(
        uniqueId: currentKseb.uniqueId,
        workCode: currentKseb.workCode,
        isTender: currentKseb.isTender,
        number: currentKseb.number,
        date: currentKseb.date,
        tenderFormCash: currentKseb.tenderFormCash,
        tenderFormReceipt: currentKseb.tenderFormReceipt,
        emdAmount: currentKseb.emdAmount,
        emdReceipt: currentKseb.emdReceipt,
        workOrderNumber: currentKseb.workOrderNumber,
        agreementNumber: currentKseb.agreementNumber,
        agreementDate: currentKseb.agreementDate,
        sdAmount: currentKseb.sdAmount,
        sdReceipt: currentKseb.sdReceipt,
        completionDate: currentKseb.completionDate,
        timeExtensions: currentKseb.timeExtensions,
        isSubContracted: currentKseb.isSubContracted,
        subContractorName: currentKseb.subContractorName,
        subContractAmount: currentKseb.subContractAmount,
        boqItems: newItems,
      );

      updateKsebDetails(projectId, newKseb);
    }
  }

  void updateBoqProgress(String projectId, String itemId, double addedQty) {
    final index = _projects.indexWhere((p) => p.id == projectId);
    if (index != -1) {
      final old = _projects[index];
      if (old.ksebDetails == null) return;
      
      final boqItems = old.ksebDetails!.boqItems;
      final itemIndex = boqItems.indexWhere((i) => i.id == itemId);
      
      if (itemIndex != -1) {
        final oldItem = boqItems[itemIndex];
        final newQty = oldItem.completedQuantity + addedQty;
        
        final newItem = BOQItem(
          id: oldItem.id,
          description: oldItem.description,
          quantity: oldItem.quantity,
          rate: oldItem.rate,
          completedQuantity: newQty,
        );
        
        final newItems = List<BOQItem>.from(boqItems);
        newItems[itemIndex] = newItem;
        
        final newKseb = KSEBDetails(
          uniqueId: old.ksebDetails!.uniqueId,
          workCode: old.ksebDetails!.workCode,
          isTender: old.ksebDetails!.isTender,
          number: old.ksebDetails!.number,
          date: old.ksebDetails!.date,
          tenderFormCash: old.ksebDetails!.tenderFormCash,
          tenderFormReceipt: old.ksebDetails!.tenderFormReceipt,
          emdAmount: old.ksebDetails!.emdAmount,
          emdReceipt: old.ksebDetails!.emdReceipt,
          workOrderNumber: old.ksebDetails!.workOrderNumber,
          agreementNumber: old.ksebDetails!.agreementNumber,
          agreementDate: old.ksebDetails!.agreementDate,
          sdAmount: old.ksebDetails!.sdAmount,
          sdReceipt: old.ksebDetails!.sdReceipt,
          completionDate: old.ksebDetails!.completionDate,
          timeExtensions: old.ksebDetails!.timeExtensions,
          isSubContracted: old.ksebDetails!.isSubContracted,
          subContractorName: old.ksebDetails!.subContractorName,
          subContractAmount: old.ksebDetails!.subContractAmount,
          boqItems: newItems,
        );
        
        updateKsebDetails(projectId, newKseb);
      }
    }
  }
}
