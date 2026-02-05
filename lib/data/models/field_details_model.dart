class FieldDetails {
  final String id;
  final String summary; // Work done summary
  final bool isCompleted;
  final DateTime? completedDate;
  final List<PoleItem> poles;

  FieldDetails({
    required this.id,
    this.summary = '',
    this.isCompleted = false,
    this.completedDate,
    this.poles = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'summary': summary,
    'isCompleted': isCompleted,
    'completedDate': completedDate?.toIso8601String(),
    'poles': poles.map((e) => e.toJson()).toList(),
  };

  factory FieldDetails.fromJson(Map<String, dynamic> json) => FieldDetails(
    id: json['id'],
    summary: json['summary'] ?? '',
    isCompleted: json['isCompleted'] ?? false,
    completedDate: json['completedDate'] != null ? DateTime.parse(json['completedDate']) : null,
    poles: (json['poles'] as List?)?.where((e) => e != null).map((e) => PoleItem.fromJson(e)).toList() ?? [],
  );
}

class PoleItem {
  final String poleNumber;
  final String location;
  final String description;

  PoleItem({
    required this.poleNumber,
    required this.location,
    required this.description,
  });

  Map<String, dynamic> toJson() => {
    'poleNumber': poleNumber,
    'location': location,
    'description': description,
  };

  factory PoleItem.fromJson(Map<String, dynamic> json) => PoleItem(
    poleNumber: json['poleNumber'] ?? '',
    location: json['location'] ?? '',
    description: json['description'] ?? '',
  );
}
