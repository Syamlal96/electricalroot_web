
enum AssetType {
  tool,
  equipment,
  vehicle,
  furniture,
  other
}

class AssetModel {
  final String id;
  String name;
  AssetType type;
  DateTime purchaseDate;
  double purchaseValue;
  double currentValue;
  String description;

  AssetModel({
    required this.id,
    required this.name,
    required this.type,
    required this.purchaseDate,
    required this.purchaseValue,
    required this.currentValue,
    this.description = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.index,
      'purchaseDate': purchaseDate.toIso8601String(),
      'purchaseValue': purchaseValue,
      'currentValue': currentValue,
      'description': description,
    };
  }

  factory AssetModel.fromJson(Map<String, dynamic> json) {
    return AssetModel(
      id: json['id'],
      name: json['name'],
      type: AssetType.values[json['type'] ?? 4],
      purchaseDate: DateTime.parse(json['purchaseDate']),
      purchaseValue: json['purchaseValue'] ?? 0.0,
      currentValue: json['currentValue'] ?? 0.0,
      description: json['description'] ?? '',
    );
  }
}
