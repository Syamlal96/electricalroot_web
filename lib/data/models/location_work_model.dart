class LocationWork {
  final String id;
  final int serialNumber;
  final String location;
  final String workDescription;
  final DateTime date;

  LocationWork({
    required this.id,
    required this.serialNumber,
    required this.location,
    required this.workDescription,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'serialNumber': serialNumber,
    'location': location,
    'workDescription': workDescription,
    'date': date.toIso8601String(),
  };

  factory LocationWork.fromJson(Map<String, dynamic> json) => LocationWork(
    id: json['id'],
    serialNumber: json['serialNumber'],
    location: json['location'],
    workDescription: json['workDescription'],
    date: DateTime.parse(json['date']),
  );
}
