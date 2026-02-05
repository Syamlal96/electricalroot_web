class LaborAttendanceModel {
  final String id;
  final String laborId;
  final DateTime date;
  final double attendanceValue; // 1.0 = Full Day, 0.5 = Half Day, 0.0 = Absent
  final String? projectId;
  final String? projectName;
  final String? notes;

  LaborAttendanceModel({
    required this.id,
    required this.laborId,
    required this.date,
    required this.attendanceValue,
    this.projectId,
    this.projectName,
    this.notes,
  });

  // Backward compatibility header
  bool get isPresent => attendanceValue > 0;

  LaborAttendanceModel copyWith({
    String? id,
    String? laborId,
    DateTime? date,
    double? attendanceValue,
    String? projectId,
    String? projectName,
    String? notes,
  }) {
    return LaborAttendanceModel(
      id: id ?? this.id,
      laborId: laborId ?? this.laborId,
      date: date ?? this.date,
      attendanceValue: attendanceValue ?? this.attendanceValue,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'laborId': laborId,
      'date': date.toIso8601String(),
      'attendanceValue': attendanceValue,
      'projectId': projectId,
      'projectName': projectName,
      'notes': notes,
    };
  }

  factory LaborAttendanceModel.fromJson(Map<String, dynamic> json) {
    // Handle migration from bool isPresent to double attendanceValue
    double val;
    if (json.containsKey('attendanceValue')) {
      val = (json['attendanceValue'] as num).toDouble();
    } else {
      // Fallback for old data
      val = (json['isPresent'] == true) ? 1.0 : 0.0;
    }

    return LaborAttendanceModel(
      id: json['id'],
      laborId: json['laborId'],
      date: DateTime.parse(json['date']),
      attendanceValue: val,
      projectId: json['projectId'],
      projectName: json['projectName'],
      notes: json['notes'],
    );
  }
}
