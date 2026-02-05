import 'boq_analysis_model.dart';
import 'field_details_model.dart'; // Add import

enum ProjectType {
  ksebContract,
  subContractTaken,
  autoCad,
  wiringWork,
  materialSupply,
}

class TimeExtension {
  final String orderNumber;
  final DateTime date;
  final DateTime extendedDate;

  TimeExtension({required this.orderNumber, required this.date, required this.extendedDate});

  Map<String, dynamic> toJson() => {
    'orderNumber': orderNumber,
    'date': date.toIso8601String(),
    'extendedDate': extendedDate.toIso8601String(),
  };

  factory TimeExtension.fromJson(Map<String, dynamic> json) => TimeExtension(
    orderNumber: json['orderNumber'],
    date: DateTime.parse(json['date']),
    extendedDate: DateTime.parse(json['extendedDate']),
  );
}

class BOQItem {
  final String id;
  final String description;
  final double quantity;
  final double rate;
  double completedQuantity; // Mutable for progress updates

  BOQItem({
    required this.id,
    required this.description,
    required this.quantity,
    required this.rate,
    this.completedQuantity = 0.0,
  });

  double get totalAmount => quantity * rate;
  double get completionPercentage => (quantity > 0) ? (completedQuantity / quantity) * 100 : 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'description': description,
    'quantity': quantity,
    'rate': rate,
    'completedQuantity': completedQuantity,
  };

  factory BOQItem.fromJson(Map<String, dynamic> json) => BOQItem(
    id: json['id'],
    description: json['description'],
    quantity: json['quantity'],
    rate: json['rate'],
    completedQuantity: json['completedQuantity'],
  );
}

enum WiringWorkType {
  newInstallation,
  maintenance,
}

class WiringWorkDetails {
  final String uniqueWorkId;
  final WiringWorkType workType;
  final bool workCompleted;
  final DateTime? workCompletedDate;
  final bool ksebNotificationApplied; // For new installations only
  final DateTime? ksebNotificationDate;

  WiringWorkDetails({
    required this.uniqueWorkId,
    required this.workType,
    this.workCompleted = false,
    this.workCompletedDate,
    this.ksebNotificationApplied = false,
    this.ksebNotificationDate,
  });

  int get daysPendingNotification {
    if (workType == WiringWorkType.newInstallation && 
        workCompleted && 
        !ksebNotificationApplied && 
        workCompletedDate != null) {
      return DateTime.now().difference(workCompletedDate!).inDays;
    }
    return 0;
  }

  bool get needsKsebNotification => 
      workType == WiringWorkType.newInstallation && 
      workCompleted && 
      !ksebNotificationApplied;

  Map<String, dynamic> toJson() => {
    'uniqueWorkId': uniqueWorkId,
    'workType': workType.index,
    'workCompleted': workCompleted,
    'workCompletedDate': workCompletedDate?.toIso8601String(),
    'ksebNotificationApplied': ksebNotificationApplied,
    'ksebNotificationDate': ksebNotificationDate?.toIso8601String(),
  };

  factory WiringWorkDetails.fromJson(Map<String, dynamic> json) => WiringWorkDetails(
    uniqueWorkId: json['uniqueWorkId'],
    workType: WiringWorkType.values[json['workType']],
    workCompleted: json['workCompleted'],
    workCompletedDate: json['workCompletedDate'] != null ? DateTime.parse(json['workCompletedDate']) : null,
    ksebNotificationApplied: json['ksebNotificationApplied'],
    ksebNotificationDate: json['ksebNotificationDate'] != null ? DateTime.parse(json['ksebNotificationDate']) : null,
  );
}

class SubContractWorkItem {
  final String id;
  final String description;
  final double quantity;
  final double rate;
  double completedQuantity;

  SubContractWorkItem({
    required this.id,
    required this.description,
    required this.quantity,
    required this.rate,
    this.completedQuantity = 0.0,
  });

  double get totalAmount => quantity * rate;
  double get completionPercentage => (quantity > 0) ? (completedQuantity / quantity) * 100 : 0;
  double get balanceQuantity => quantity - completedQuantity;

  Map<String, dynamic> toJson() => {
    'id': id,
    'description': description,
    'quantity': quantity,
    'rate': rate,
    'completedQuantity': completedQuantity,
  };

  factory SubContractWorkItem.fromJson(Map<String, dynamic> json) => SubContractWorkItem(
    id: json['id'],
    description: json['description'],
    quantity: json['quantity'],
    rate: json['rate'],
    completedQuantity: json['completedQuantity'],
  );
}

class SubContractDetails {
  final String uniqueWorkId; // Auto-generated
  final String mainContractorName;
  final double originalAmount; // Full contract value
  final double ourAmount; // Amount we're getting
  final List<SubContractWorkItem> workItems;

  SubContractDetails({
    required this.uniqueWorkId,
    required this.mainContractorName,
    required this.originalAmount,
    required this.ourAmount,
    this.workItems = const [],
  });

  double get discountPercentage => originalAmount > 0 
      ? ((originalAmount - ourAmount) / originalAmount) * 100 
      : 0;

  double get totalCompleted {
    return workItems.fold(0.0, (sum, item) => sum + (item.completedQuantity * item.rate));
  }

  double get balanceAmount => ourAmount - totalCompleted;

  double get overallProgress => ourAmount > 0 ? (totalCompleted / ourAmount) * 100 : 0;

  Map<String, dynamic> toJson() => {
    'uniqueWorkId': uniqueWorkId,
    'mainContractorName': mainContractorName,
    'originalAmount': originalAmount,
    'ourAmount': ourAmount,
    'workItems': workItems.map((i) => i.toJson()).toList(),
  };

  factory SubContractDetails.fromJson(Map<String, dynamic> json) => SubContractDetails(
    uniqueWorkId: json['uniqueWorkId'],
    mainContractorName: json['mainContractorName'],
    originalAmount: json['originalAmount'],
    ourAmount: json['ourAmount'],
    workItems: (json['workItems'] as List).map((i) => SubContractWorkItem.fromJson(i)).toList(),
  );
}

class MaterialSupplyDetails {
  final String uniqueWorkId;
  final List<BOQItem> supplyItems;
  final String? vehicleNumber;
  final String? deliveryLocation;
  final double paymentReceived;

  MaterialSupplyDetails({
    required this.uniqueWorkId,
    this.supplyItems = const [],
    this.vehicleNumber,
    this.deliveryLocation,
    this.paymentReceived = 0.0,
  });

  double get totalSupplyValue => supplyItems.fold(0.0, (sum, item) => sum + item.totalAmount);
  double get balanceAmount => totalSupplyValue - paymentReceived;

  Map<String, dynamic> toJson() => {
    'uniqueWorkId': uniqueWorkId,
    'supplyItems': supplyItems.map((e) => e.toJson()).toList(),
    'vehicleNumber': vehicleNumber,
    'deliveryLocation': deliveryLocation,
    'paymentReceived': paymentReceived,
  };

  factory MaterialSupplyDetails.fromJson(Map<String, dynamic> json) => MaterialSupplyDetails(
    uniqueWorkId: json['uniqueWorkId'] ?? '', // Handle potential null for existing (though generic migration strategy preferred if applicable)
    supplyItems: (json['supplyItems'] as List?)?.map((e) => BOQItem.fromJson(e)).toList() ?? [],
    vehicleNumber: json['vehicleNumber'],
    deliveryLocation: json['deliveryLocation'],
    paymentReceived: (json['paymentReceived'] as num?)?.toDouble() ?? 0.0,
  );
}

class KSEBDetails {
  final String uniqueId; // Internal Unique ID
  final String workCode;
  
  // Type: Tender or Quotation
  final bool isTender; 
  
  // Tender/Quote Details
  final String? number; // Tender No or Quote No
  final DateTime? date;
  
  // Tender Specifics
  final double? tenderFormCash;
  final String? tenderFormReceipt;
  final double? emdAmount;
  final String? emdReceipt;

  // Work Order
  final String? workOrderNumber;
  // final DateTime? workOrderDate; // Using default startDate?

  // Agreement
  final String? agreementNumber;
  final DateTime? agreementDate;
  final double? sdAmount;
  final String? sdReceipt;
  final DateTime? completionDate;

  // Time Extensions
  final List<TimeExtension> timeExtensions;

  // Sub-Contracting
  final bool isSubContracted;
  final String? subContractorName;
  final double? subContractAmount; // Amount given to them
  final String? subOrderNumber;

  // BOQ
  final List<BOQItem> boqItems;

  KSEBDetails({
    required this.uniqueId,
    required this.workCode,
    this.isTender = true,
    this.number,
    this.date,
    this.tenderFormCash,
    this.tenderFormReceipt,
    this.emdAmount,
    this.emdReceipt,
    this.workOrderNumber,
    this.agreementNumber,
    this.agreementDate,
    this.sdAmount,
    this.sdReceipt,
    this.completionDate,
    this.timeExtensions = const [],
    this.isSubContracted = false,
    this.subContractorName,
    this.subContractAmount,
    this.subOrderNumber,
    this.boqItems = const [],
  });

  Map<String, dynamic> toJson() => {
    'uniqueId': uniqueId,
    'workCode': workCode,
    'isTender': isTender,
    'number': number,
    'date': date?.toIso8601String(),
    'tenderFormCash': tenderFormCash,
    'tenderFormReceipt': tenderFormReceipt,
    'emdAmount': emdAmount,
    'emdReceipt': emdReceipt,
    'workOrderNumber': workOrderNumber,
    'agreementNumber': agreementNumber,
    'agreementDate': agreementDate?.toIso8601String(),
    'sdAmount': sdAmount,
    'sdReceipt': sdReceipt,
    'completionDate': completionDate?.toIso8601String(),
    'timeExtensions': timeExtensions.map((e) => e.toJson()).toList(),
    'isSubContracted': isSubContracted,
    'subContractorName': subContractorName,
    'subContractAmount': subContractAmount,
    'subOrderNumber': subOrderNumber,
    'boqItems': boqItems.map((e) => e.toJson()).toList(),
  };

  factory KSEBDetails.fromJson(Map<String, dynamic> json) => KSEBDetails(
    uniqueId: json['uniqueId'],
    workCode: json['workCode'],
    isTender: json['isTender'],
    number: json['number'],
    date: json['date'] != null ? DateTime.parse(json['date']) : null,
    tenderFormCash: json['tenderFormCash'],
    tenderFormReceipt: json['tenderFormReceipt'],
    emdAmount: json['emdAmount'],
    emdReceipt: json['emdReceipt'],
    workOrderNumber: json['workOrderNumber'],
    agreementNumber: json['agreementNumber'],
    agreementDate: json['agreementDate'] != null ? DateTime.parse(json['agreementDate']) : null,
    sdAmount: json['sdAmount'],
    sdReceipt: json['sdReceipt'],
    completionDate: json['completionDate'] != null ? DateTime.parse(json['completionDate']) : null,
    timeExtensions: (json['timeExtensions'] as List?)?.map((e) => TimeExtension.fromJson(e)).toList() ?? [],
    isSubContracted: json['isSubContracted'],
    subContractorName: json['subContractorName'],
    subContractAmount: json['subContractAmount'],
    subOrderNumber: json['subOrderNumber'],
    boqItems: (json['boqItems'] as List?)?.map((e) => BOQItem.fromJson(e)).toList() ?? [],
  );
}

enum ProjectStatus {
  ongoing,
  workCompleted, // Waiting for completion certificate
  completed, // Certificate received
}

class ProjectModel {
  final String id;
  final String name;
  final ProjectType type;
  final String clientName; 
  final double estimatedAmount;
  final DateTime startDate;
  final DateTime? endDate;
  
  // Status Tracking
  final ProjectStatus status; 
  final DateTime? workCompletedDate; // To calculate "Pending for X days"
  
  // Specific Details Wrapper
  final KSEBDetails? ksebDetails;
  final SubContractDetails? subContractDetails;
  final WiringWorkDetails? wiringWorkDetails;
  final MaterialSupplyDetails? materialSupplyDetails;
  final Map<String, dynamic>? otherDetails;
  
  // BOQ Analysis Data
  final BOQAnalysis? boqAnalysis;
  
  // Field Details
  final FieldDetails? fieldDetails;
  final String? selfDeclaration; // Custom self declaration text
  final bool isWorkWhileAbroad; // Work done in India while user was abroad
  final List<String> photoPaths; // Local paths to project photos
  final double? finalBillAmount; // Actual Bill Amount received/finalized

  ProjectModel({
    required this.id,
    required this.name,
    required this.type,
    required this.clientName,
    required this.estimatedAmount,
    required this.startDate,
    this.endDate,
    this.status = ProjectStatus.ongoing,
    this.workCompletedDate,
    this.ksebDetails,
    this.subContractDetails,
    this.wiringWorkDetails,
    this.materialSupplyDetails,
    this.otherDetails,
    this.boqAnalysis,
    this.fieldDetails,
    this.selfDeclaration,
    this.isWorkWhileAbroad = false,
    this.photoPaths = const [],
    this.finalBillAmount,
  });
  
  int get daysPending {
    if (status == ProjectStatus.workCompleted && workCompletedDate != null) {
      return DateTime.now().difference(workCompletedDate!).inDays;
    }
    return 0;
  }

  ProjectModel copyWith({
    String? id,
    String? name,
    ProjectType? type,
    String? clientName,
    double? estimatedAmount,
    DateTime? startDate,
    DateTime? endDate,
    ProjectStatus? status,
    DateTime? workCompletedDate,
    KSEBDetails? ksebDetails,
    SubContractDetails? subContractDetails,
    WiringWorkDetails? wiringWorkDetails,
    MaterialSupplyDetails? materialSupplyDetails,
    Map<String, dynamic>? otherDetails,
    BOQAnalysis? boqAnalysis,
    FieldDetails? fieldDetails,
    String? selfDeclaration,
    bool? isWorkWhileAbroad,
    List<String>? photoPaths,
    double? finalBillAmount,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      clientName: clientName ?? this.clientName,
      estimatedAmount: estimatedAmount ?? this.estimatedAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      workCompletedDate: workCompletedDate ?? this.workCompletedDate,
      ksebDetails: ksebDetails ?? this.ksebDetails,
      subContractDetails: subContractDetails ?? this.subContractDetails,
      wiringWorkDetails: wiringWorkDetails ?? this.wiringWorkDetails,
      materialSupplyDetails: materialSupplyDetails ?? this.materialSupplyDetails,
      otherDetails: otherDetails ?? this.otherDetails,
      boqAnalysis: boqAnalysis ?? this.boqAnalysis,
      fieldDetails: fieldDetails ?? this.fieldDetails,
      selfDeclaration: selfDeclaration ?? this.selfDeclaration,
      isWorkWhileAbroad: isWorkWhileAbroad ?? this.isWorkWhileAbroad,
      photoPaths: photoPaths ?? this.photoPaths,
      finalBillAmount: finalBillAmount ?? this.finalBillAmount,
    );
  }
}
