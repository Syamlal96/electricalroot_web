enum TransactionType {
  income,
  expense,
}

enum PaymentMode {
  cash,
  online,
  cheque,
  other
}

class Transaction {
  final String id;
  final TransactionType type;
  final double amount;
  final String description;
  final DateTime date;
  final String? projectId; // Link to project
  final String? projectName; // For display
  final String? category; // e.g., "Material", "Labor", "Payment Received"
  final PaymentMode paymentMode;

  // Tax Details (Optional)
  final bool isTaxable;
  final double? taxPercentage; // e.g., 18.0
  final double? cgst;
  final double? sgst;
  final double? igst;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.date,
    this.projectId,
    this.projectName,
    this.category,
    this.paymentMode = PaymentMode.cash,
    this.isTaxable = false,
    this.taxPercentage,
    this.cgst,
    this.sgst,
    this.igst,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index,
      'amount': amount,
      'description': description,
      'date': date.toIso8601String(),
      'projectId': projectId,
      'projectName': projectName,
      'category': category,
      'paymentMode': paymentMode.index,
      'isTaxable': isTaxable,
      'taxPercentage': taxPercentage,
      'cgst': cgst,
      'sgst': sgst,
      'igst': igst,
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      type: TransactionType.values[json['type']],
      amount: json['amount'],
      description: json['description'],
      date: DateTime.parse(json['date']),
      projectId: json['projectId'],
      projectName: json['projectName'],
      category: json['category'],
      paymentMode: json['paymentMode'] != null ? PaymentMode.values[json['paymentMode']] : PaymentMode.cash,
      isTaxable: json['isTaxable'] ?? false,
      taxPercentage: json['taxPercentage'],
      cgst: json['cgst'],
      sgst: json['sgst'],
      igst: json['igst'],
    );
  }
}
