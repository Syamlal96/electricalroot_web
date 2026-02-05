enum LaborCategory {
  labor,
  supervisor,
  skilledWorker,
  helper,
}

class LaborModel {
  final String id;
  final String name;
  final String? phone;
  final String? address;
  final LaborCategory category;
  final double dailyRate;
  final double? foodAllowance;
  final double? accommodationAllowance;
  final bool providesFood;
  final bool providesAccommodation;
  final String? currentProjectId;
  final String? currentProjectName;
  final DateTime joinDate;
  final bool isActive;

  LaborModel({
    required this.id,
    required this.name,
    this.phone,
    this.address,
    required this.category,
    required this.dailyRate,
    this.foodAllowance,
    this.accommodationAllowance,
    this.providesFood = false,
    this.providesAccommodation = false,
    this.currentProjectId,
    this.currentProjectName,
    required this.joinDate,
    this.isActive = true,
  });

  LaborModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? address,
    LaborCategory? category,
    double? dailyRate,
    double? foodAllowance,
    double? accommodationAllowance,
    bool? providesFood,
    bool? providesAccommodation,
    String? currentProjectId,
    String? currentProjectName,
    DateTime? joinDate,
    bool? isActive,
  }) {
    return LaborModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      category: category ?? this.category,
      dailyRate: dailyRate ?? this.dailyRate,
      foodAllowance: foodAllowance ?? this.foodAllowance,
      accommodationAllowance: accommodationAllowance ?? this.accommodationAllowance,
      providesFood: providesFood ?? this.providesFood,
      providesAccommodation: providesAccommodation ?? this.providesAccommodation,
      currentProjectId: currentProjectId ?? this.currentProjectId,
      currentProjectName: currentProjectName ?? this.currentProjectName,
      joinDate: joinDate ?? this.joinDate,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'category': category.index,
      'dailyRate': dailyRate,
      'foodAllowance': foodAllowance,
      'accommodationAllowance': accommodationAllowance,
      'providesFood': providesFood,
      'providesAccommodation': providesAccommodation,
      'currentProjectId': currentProjectId,
      'currentProjectName': currentProjectName,
      'joinDate': joinDate.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory LaborModel.fromJson(Map<String, dynamic> json) {
    return LaborModel(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      address: json['address'],
      category: LaborCategory.values[json['category']],
      dailyRate: json['dailyRate'],
      foodAllowance: json['foodAllowance'],
      accommodationAllowance: json['accommodationAllowance'],
      providesFood: json['providesFood'] ?? false,
      providesAccommodation: json['providesAccommodation'] ?? false,
      currentProjectId: json['currentProjectId'],
      currentProjectName: json['currentProjectName'],
      joinDate: DateTime.parse(json['joinDate']),
      isActive: json['isActive'] ?? true,
    );
  }

  String get categoryName {
    switch (category) {
      case LaborCategory.labor:
        return 'Labor';
      case LaborCategory.supervisor:
        return 'Supervisor';
      case LaborCategory.skilledWorker:
        return 'Skilled Worker';
      case LaborCategory.helper:
        return 'Helper';
    }
  }
}
