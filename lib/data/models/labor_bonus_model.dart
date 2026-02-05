enum BonusStatus {
  pending,
  paid,
}

class LaborBonusModel {
  final String id;
  final String laborId;
  final double amount;
  final String reason;
  final DateTime date;
  final String? projectId;
  final String? projectName;
  final BonusStatus status;

  LaborBonusModel({
    required this.id,
    required this.laborId,
    required this.amount,
    required this.reason,
    required this.date,
    this.projectId,
    this.projectName,
    this.status = BonusStatus.pending,
  });

  LaborBonusModel copyWith({
    String? id,
    String? laborId,
    double? amount,
    String? reason,
    DateTime? date,
    String? projectId,
    String? projectName,
    BonusStatus? status,
  }) {
    return LaborBonusModel(
      id: id ?? this.id,
      laborId: laborId ?? this.laborId,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      date: date ?? this.date,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'laborId': laborId,
      'amount': amount,
      'reason': reason,
      'date': date.toIso8601String(),
      'projectId': projectId,
      'projectName': projectName,
      'status': status.index,
    };
  }

  factory LaborBonusModel.fromJson(Map<String, dynamic> json) {
    return LaborBonusModel(
      id: json['id'],
      laborId: json['laborId'],
      amount: json['amount'],
      reason: json['reason'],
      date: DateTime.parse(json['date']),
      projectId: json['projectId'],
      projectName: json['projectName'],
      status: BonusStatus.values[json['status'] ?? 0],
    );
  }
}
