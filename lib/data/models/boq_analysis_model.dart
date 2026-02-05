class BOQAnalysisItem {
  final String id;
  final String description;
  final double quantity;
  final String unit;
  final double rate;
  final String category; // Material/Labor/Equipment/Other

  BOQAnalysisItem({
    required this.id,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.rate,
    required this.category,
  });

  double get totalCost => quantity * rate;

  Map<String, dynamic> toJson() => {
    'id': id,
    'description': description,
    'quantity': quantity,
    'unit': unit,
    'rate': rate,
    'category': category,
  };

  factory BOQAnalysisItem.fromJson(Map<String, dynamic> json) => BOQAnalysisItem(
    id: json['id'],
    description: json['description'],
    quantity: json['quantity'],
    unit: json['unit'],
    rate: json['rate'],
    category: json['category'],
  );
}

class BOQAnalysis {
  final String id;
  final String workName;
  final List<BOQAnalysisItem> items;
  final double additionalExpensesPercent;
  final double minimumProfitPercent;

  BOQAnalysis({
    required this.id,
    required this.workName,
    required this.items,
    required this.additionalExpensesPercent,
    required this.minimumProfitPercent,
  });

  // Calculate total direct costs by category
  Map<String, double> get categorizedExpenses {
    final Map<String, double> expenses = {
      'Material': 0.0,
      'Labor': 0.0,
      'Equipment': 0.0,
      'Other': 0.0,
      'Transportation': 0.0,
      'Material Supply': 0.0, // Added Material Supply
    };
    
    for (var item in items) {
      if (item.category == 'Original BOQ') continue; // Skip BOQ items in expenses
      expenses[item.category] = (expenses[item.category] ?? 0.0) + item.totalCost;
    }
    
    return expenses;
  }

  double get totalDirectCosts => items
      .where((i) => i.category != 'Original BOQ')
      .fold(0.0, (sum, item) => sum + item.totalCost);

  double get totalBOQValue => items
      .where((i) => i.category == 'Original BOQ')
      .fold(0.0, (sum, item) => sum + item.totalCost);
  
  double get additionalExpensesAmount => totalDirectCosts * (additionalExpensesPercent / 100);
  
  double get totalWithAdditional => totalDirectCosts + additionalExpensesAmount;
  
  double get minimumProfitAmount => totalWithAdditional * (minimumProfitPercent / 100);
  
  double get minimumSellingPrice => totalWithAdditional + minimumProfitAmount;

  // Amount we can discount from the Max Estimate (Original BOQ)
  double get maxPossibleDiscount => totalBOQValue - minimumSellingPrice;
  double get maxDiscountPercent => totalBOQValue > 0 ? (maxPossibleDiscount / totalBOQValue) * 100 : 0.0;
  
  double get recommendedPrice => minimumSellingPrice * 1.05; // 5% buffer
  
  // Projected Profit based on BOQ Value (if we sold at Max Estimate)
  double get projectedProfit => totalBOQValue - totalWithAdditional;
  double get projectedProfitMargin => totalBOQValue > 0 ? (projectedProfit / totalBOQValue) * 100 : 0.0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'workName': workName,
    'items': items.map((i) => i.toJson()).toList(),
    'additionalExpensesPercent': additionalExpensesPercent,
    'minimumProfitPercent': minimumProfitPercent,
  };

  factory BOQAnalysis.fromJson(Map<String, dynamic> json) => BOQAnalysis(
    id: json['id'],
    workName: json['workName'],
    items: (json['items'] as List).map((i) => BOQAnalysisItem.fromJson(i)).toList(),
    additionalExpensesPercent: json['additionalExpensesPercent'],
    minimumProfitPercent: json['minimumProfitPercent'],
  );
}
