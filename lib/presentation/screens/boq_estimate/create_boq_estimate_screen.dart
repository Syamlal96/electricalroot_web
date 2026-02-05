import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/app_theme.dart';
import '../../../logic/boq_estimate_provider.dart';
import '../../../data/models/boq_analysis_model.dart';

class CreateBOQEstimateScreen extends StatefulWidget {
  final BOQAnalysis? estimate;

  const CreateBOQEstimateScreen({super.key, this.estimate});

  @override
  State<CreateBOQEstimateScreen> createState() => _CreateBOQEstimateScreenState();
}

class _CreateBOQEstimateScreenState extends State<CreateBOQEstimateScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _workNameController;
  late TextEditingController _additionalExpensesController;
  late TextEditingController _profitMarginController;

  List<BOQAnalysisItem> _items = [];

  @override
  void initState() {
    super.initState();
    _workNameController = TextEditingController(text: widget.estimate?.workName ?? '');
    _additionalExpensesController = TextEditingController(
      text: widget.estimate?.additionalExpensesPercent.toString() ?? '10',
    );
    _profitMarginController = TextEditingController(
      text: widget.estimate?.minimumProfitPercent.toString() ?? '15',
    );

    if (widget.estimate != null) {
      _items = List.from(widget.estimate!.items);
    }
  }

  @override
  void dispose() {
    _workNameController.dispose();
    _additionalExpensesController.dispose();
    _profitMarginController.dispose();
    super.dispose();
  }

  void _addItem(String category) {
    showDialog(
      context: context,
      builder: (context) => _AddItemDialog(
        category: category,
        onAdd: (item) {
          setState(() {
            _items.add(item);
          });
        },
      ),
    );
  }

  void _editItem(int index) {
    showDialog(
      context: context,
      builder: (context) => _AddItemDialog(
        item: _items[index],
        category: _items[index].category,
        onAdd: (item) {
          setState(() {
            _items[index] = item;
          });
        },
      ),
    );
  }

  void _deleteItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  Future<void> _saveEstimate() async {
    if (!_formKey.currentState!.validate()) return;
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item')),
      );
      return;
    }

    final estimate = BOQAnalysis(
      id: widget.estimate?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      workName: _workNameController.text.trim(),
      items: _items,
      additionalExpensesPercent: double.parse(_additionalExpensesController.text),
      minimumProfitPercent: double.parse(_profitMarginController.text),
    );

    final provider = Provider.of<BOQEstimateProvider>(context, listen: false);
    
    if (widget.estimate == null) {
      await provider.addEstimate(estimate);
    } else {
      await provider.updateEstimate(estimate);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Map<String, List<BOQAnalysisItem>> get _groupedItems {
    final Map<String, List<BOQAnalysisItem>> grouped = {
      'Original BOQ': [],
      'Material': [],
      'Labor': [],
      'Equipment': [],
      'Transportation': [],
      'Material Supply': [],
      'Other': [],
    };

    for (var item in _items) {
      grouped[item.category]?.add(item);
    }

    return grouped;
  }

  double _getCategoryTotal(String category) {
    return _items
        .where((item) => item.category == category)
        .fold(0.0, (sum, item) => sum + item.totalCost);
  }

  @override
  Widget build(BuildContext context) {
    final boqValue = _getCategoryTotal('Original BOQ');
    final materialCost = _getCategoryTotal('Material');
    final laborCost = _getCategoryTotal('Labor');
    final equipmentCost = _getCategoryTotal('Equipment');
    final transportCost = _getCategoryTotal('Transportation');
    final materialSupplyCost = _getCategoryTotal('Material Supply');
    final otherCost = _getCategoryTotal('Other');
    
    final totalDirectCosts = materialCost + laborCost + equipmentCost + transportCost + otherCost + materialSupplyCost;
    final additionalExpenses = totalDirectCosts * (double.tryParse(_additionalExpensesController.text) ?? 10) / 100;
    final totalWithAdditional = totalDirectCosts + additionalExpenses;
    final profitAmount = totalWithAdditional * (double.tryParse(_profitMarginController.text) ?? 15) / 100;
    final minimumPrice = totalWithAdditional + profitAmount;
    final maxDiscount = boqValue - minimumPrice;
    final maxDiscountPercent = boqValue > 0 ? (maxDiscount / boqValue) * 100 : 0.0;
    final projectedProfit = boqValue - totalWithAdditional;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.estimate == null ? 'New BOQ Estimate' : 'Edit Estimate'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveEstimate,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _workNameController,
              decoration: const InputDecoration(
                labelText: 'Work Name *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter work name';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // BOQ Items Section
            _CategorySection(
              title: 'Maximum Estimate Amount (Client Limit)',
              category: 'Original BOQ',
              items: _groupedItems['Original BOQ']!,
              onAdd: () => _addItem('Original BOQ'),
              onEdit: _editItem,
              onDelete: _deleteItem,
              allItems: _items,
            ),
            const SizedBox(height: 16),

            const Text(
              'Work Execution Costs',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey),
            ),
            const SizedBox(height: 12),

            _CategorySection(
              title: 'Material (Project Use)',
              category: 'Material',
              items: _groupedItems['Material']!,
              onAdd: () => _addItem('Material'),
              onEdit: _editItem,
              onDelete: _deleteItem,
              allItems: _items,
            ),
            const SizedBox(height: 12),

            _CategorySection(
              title: 'Labor',
              category: 'Labor',
              items: _groupedItems['Labor']!,
              onAdd: () => _addItem('Labor'),
              onEdit: _editItem,
              onDelete: _deleteItem,
              allItems: _items,
            ),
            const SizedBox(height: 12),

            _CategorySection(
              title: 'Equipment',
              category: 'Equipment',
              items: _groupedItems['Equipment']!,
              onAdd: () => _addItem('Equipment'),
              onEdit: _editItem,
              onDelete: _deleteItem,
              allItems: _items,
            ),
            const SizedBox(height: 12),

            _CategorySection(
              title: 'Transportation',
              category: 'Transportation',
              items: _groupedItems['Transportation']!,
              onAdd: () => _addItem('Transportation'),
              onEdit: _editItem,
              onDelete: _deleteItem,
              allItems: _items,
            ),
            const SizedBox(height: 12),

            _CategorySection(
              title: 'Other',
              category: 'Other',
              items: _groupedItems['Other']!,
              onAdd: () => _addItem('Other'),
              onEdit: _editItem,
              onDelete: _deleteItem,
              allItems: _items,
            ),
            const SizedBox(height: 24),

            const Text(
              'Material Supply Costs',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey),
            ),
            const SizedBox(height: 12),

            _CategorySection(
              title: 'Material Supply (Direct Sales)',
              category: 'Material Supply',
              items: _groupedItems['Material Supply'] ?? [],
              onAdd: () => _addItem('Material Supply'),
              onEdit: _editItem,
              onDelete: _deleteItem,
              allItems: _items,
            ),
            const SizedBox(height: 24),

            // Additional Settings
            const Text(
              'Additional Settings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _additionalExpensesController,
              decoration: const InputDecoration(
                labelText: 'Additional Expenses (%)',
                border: OutlineInputBorder(),
                suffixText: '%',
                helperText: 'Overhead, admin, etc.',
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _profitMarginController,
              decoration: const InputDecoration(
                labelText: 'Minimum Profit Margin (%)',
                border: OutlineInputBorder(),
                suffixText: '%',
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),

            // Summary
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Analysis Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const Divider(height: 24),
                    _SummaryRow('BOQ Value', boqValue, isHighlight: true),
                    const SizedBox(height: 8),
                    _SummaryRow('Work Execution Cost', (materialCost + laborCost + equipmentCost + transportCost + otherCost), isBold: true),
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: Column(
                        children: [
                           _SummaryRow('Material', materialCost),
                           _SummaryRow('Labor', laborCost),
                           _SummaryRow('Equipment', equipmentCost),
                           _SummaryRow('Transportation', transportCost),
                           _SummaryRow('Other', otherCost),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                     _SummaryRow('Material Supply Cost', materialSupplyCost, isBold: true),
                    const Divider(),
                    _SummaryRow('Total Direct Costs', totalDirectCosts, isBold: true),
                    _SummaryRow('Additional Expenses', additionalExpenses),
                    const Divider(),
                    _SummaryRow('Total Cost', totalWithAdditional, isBold: true),
                    _SummaryRow('Minimum Profit', profitAmount),
                    const Divider(),
                    _SummaryRow('Minimum Selling Price', minimumPrice, isHighlight: true),
                    if (boqValue > 0) ...[
                      const Divider(),
                      _SummaryRow('Max Possible Discount', maxDiscount, isProfit: true),
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${maxDiscountPercent.toStringAsFixed(1)}% discount from Max Estimate',
                              style: TextStyle(
                                fontSize: 12,
                                color: maxDiscount >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const Divider(height: 24),
                    _SummaryRow('Projected Profit (if sold at Max)', projectedProfit),
                    if (boqValue > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${((projectedProfit / boqValue) * 100).toStringAsFixed(1)}% margin',
                              style: TextStyle(
                                fontSize: 12,
                                color: projectedProfit >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final String title;
  final String category;
  final List<BOQAnalysisItem> items;
  final VoidCallback onAdd;
  final Function(int) onEdit;
  final Function(int) onDelete;
  final List<BOQAnalysisItem> allItems;

  const _CategorySection({
    required this.title,
    required this.category,
    required this.items,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.allItems,
  });

  @override
  Widget build(BuildContext context) {
    final total = items.fold(0.0, (sum, item) => sum + item.totalCost);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    if (total > 0)
                      Text(
                        '₹${total.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      onPressed: onAdd,
                    ),
                  ],
                ),
              ],
            ),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text('No items', style: TextStyle(color: Colors.grey, fontSize: 12)),
              )
            else
              ...items.map((item) {
                final index = allItems.indexOf(item);
                return ListTile(
                  dense: true,
                  title: Text(item.description, style: const TextStyle(fontSize: 14)),
                  subtitle: Text('${item.quantity} ${item.unit} × ₹${item.rate}', style: const TextStyle(fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('₹${item.totalCost.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.edit, size: 16),
                        onPressed: () => onEdit(index),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                        onPressed: () => onDelete(index),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isBold;
  final bool isHighlight;
  final bool isProfit;

  const _SummaryRow(this.label, this.value, {this.isBold = false, this.isHighlight = false, this.isProfit = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold || isHighlight || isProfit ? FontWeight.bold : FontWeight.normal,
              fontSize: isHighlight || isProfit ? 16 : 14,
            ),
          ),
          Text(
            '₹${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isHighlight || isProfit ? 18 : 16,
              color: isProfit 
                  ? (value >= 0 ? Colors.green.shade700 : Colors.red.shade700)
                  : (isHighlight ? Colors.blue.shade700 : Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddItemDialog extends StatefulWidget {
  final BOQAnalysisItem? item;
  final String category;
  final Function(BOQAnalysisItem) onAdd;

  const _AddItemDialog({this.item, required this.category, required this.onAdd});

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descriptionController;
  late TextEditingController _quantityController;
  late TextEditingController _unitController;
  late TextEditingController _rateController;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(text: widget.item?.description ?? '');
    _quantityController = TextEditingController(text: widget.item?.quantity.toString() ?? '');
    _unitController = TextEditingController(text: widget.item?.unit ?? '');
    _rateController = TextEditingController(text: widget.item?.rate.toString() ?? '');
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final item = BOQAnalysisItem(
      id: widget.item?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      description: _descriptionController.text.trim(),
      quantity: double.parse(_quantityController.text),
      unit: _unitController.text.trim(),
      rate: double.parse(_rateController.text),
      category: widget.category,
    );

    widget.onAdd(item);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.item == null ? "Add" : "Edit"} ${widget.category} Item'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description *'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(labelText: 'Quantity *'),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || double.tryParse(v) == null ? 'Invalid number' : null,
              ),
              TextFormField(
                controller: _unitController,
                decoration: const InputDecoration(labelText: 'Unit (e.g., m, kg, nos) *'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _rateController,
                decoration: const InputDecoration(labelText: 'Rate *', prefixText: '₹ '),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || double.tryParse(v) == null ? 'Invalid number' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
