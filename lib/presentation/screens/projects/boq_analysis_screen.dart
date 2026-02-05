import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../data/models/boq_analysis_model.dart';
import '../../../data/models/project_model.dart'; // Import ProjectModel
import '../../../logic/project_provider.dart'; // Import ProjectProvider
import '../../../config/app_theme.dart';
import '../../../services/pdf_service.dart';

class BOQAnalysisScreen extends StatefulWidget {
  final ProjectModel project; // Add project parameter
  const BOQAnalysisScreen({super.key, required this.project});

  @override
  State<BOQAnalysisScreen> createState() => _BOQAnalysisScreenState();
}

class _BOQAnalysisScreenState extends State<BOQAnalysisScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _workNameController;
  late TextEditingController _additionalExpensesController;
  late TextEditingController _minimumProfitController;
  
  final List<BOQAnalysisItem> _items = [];
  
  // Form controllers for adding items
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  final _rateController = TextEditingController();
  String _selectedCategory = 'Material';

  final currencyFormat = NumberFormat.currency(symbol: '₹', locale: 'en_IN');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    
    // Initialize from existing analysis if available
    final existing = widget.project.boqAnalysis;
    _workNameController = TextEditingController(text: existing?.workName ?? widget.project.name);
    _additionalExpensesController = TextEditingController(text: existing?.additionalExpensesPercent.toString() ?? '10');
    _minimumProfitController = TextEditingController(text: existing?.minimumProfitPercent.toString() ?? '15');
    
    if (existing != null) {
      _items.addAll(existing.items);
    }
  }

  @override
  void dispose() {
    _workNameController.dispose();
    _additionalExpensesController.dispose();
    _minimumProfitController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _rateController.dispose();
    _tabController.dispose();
    super.dispose();
  }
  
  void _saveAnalysis() {
    final analysis = _analysis;
    if (analysis == null) return;

    final updatedProject = widget.project.copyWith(boqAnalysis: analysis);
    Provider.of<ProjectProvider>(context, listen: false).updateProject(updatedProject);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('BOQ Analysis Saved Successfully')),
    );
  }

  void _addItem() {
    if (_descriptionController.text.isEmpty ||
        _quantityController.text.isEmpty ||
        _unitController.text.isEmpty ||
        _rateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all item fields')),
      );
      return;
    }

    setState(() {
      _items.add(BOQAnalysisItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        description: _descriptionController.text,
        quantity: double.parse(_quantityController.text),
        unit: _unitController.text,
        rate: double.parse(_rateController.text),
        category: _selectedCategory,
      ));
      
      _descriptionController.clear();
      _quantityController.clear();
      _unitController.clear();
      _rateController.clear();
    });
  }

  BOQAnalysis? get _analysis {
    if (_workNameController.text.isEmpty && _items.isEmpty) return null; // Allow saving emptyish?
    // Better validation:
    if (_items.isEmpty) return null;
    
    return BOQAnalysis(
      id: widget.project.boqAnalysis?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      workName: _workNameController.text,
      items: _items,
      additionalExpensesPercent: double.tryParse(_additionalExpensesController.text) ?? 10.0,
      minimumProfitPercent: double.tryParse(_minimumProfitController.text) ?? 15.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final analysis = _analysis;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('BOQ Analysis'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveAnalysis,
          ),
          if (analysis != null)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: () async {
                _saveAnalysis(); // Auto-save before generating report
                await PdfService.generateBOQAnalysisReport(analysis);
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _workNameController,
              decoration: const InputDecoration(
                labelText: 'Work Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.work),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          
          Container(
            color: Theme.of(context).primaryColor.withOpacity(0.05),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: Theme.of(context).primaryColor,
              unselectedLabelColor: Colors.grey[600],
              indicatorColor: Theme.of(context).primaryColor,
              tabs: const [
                Tab(text: "Original BOQ", icon: Icon(Icons.description_outlined)),
                Tab(text: "Work Material", icon: Icon(Icons.inventory_2_outlined)),
                Tab(text: "Supply Material", icon: Icon(Icons.store_outlined)),
                Tab(text: "Labor", icon: Icon(Icons.engineering_outlined)),
                Tab(text: "Transport & Food", icon: Icon(Icons.directions_bus_outlined)),
                Tab(text: "Tools & Rent", icon: Icon(Icons.handyman_outlined)),
                Tab(text: "Summary", icon: Icon(Icons.analytics_outlined)),
              ],
            ),
          ),
          
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildExpenseTab('Original BOQ'),
                _buildExpenseTab('Material'),
                _buildExpenseTab('Material Supply'),
                _buildExpenseTab('Labor'),
                _buildExpenseTab('Transportation', ['Food & Accommodation']),
                _buildExpenseTab('Equipment', ['Rental', 'Tools']),
                _buildSummaryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseTab(String category, [List<String>? subCategories]) {
    final categoryItems = _items.where((i) => i.category == category || (subCategories?.contains(i.category) ?? false)).toList();
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Add Item Form
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Add $category Item', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 16),
                  
                  if (subCategories != null) ...[
                     DropdownButtonFormField<String>(
                        value: subCategories.contains(_selectedCategory) ? _selectedCategory : subCategories.first,
                        decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder()),
                        items: subCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (v) => setState(() => _selectedCategory = v!),
                     ),
                     const SizedBox(height: 12),
                  ],

                  TextField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _quantityController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _unitController,
                          decoration: const InputDecoration(labelText: 'Unit', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _rateController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Rate (₹)', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('ADD ITEM'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        // If no subcategories, force the main category
                        if (subCategories == null) {
                            _selectedCategory = category;
                        }
                        _addItem();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Items List
          if (categoryItems.isNotEmpty) ...[
            Text('$category Items', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 12),
            Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: categoryItems.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final item = categoryItems[index];
                  return ListTile(
                    title: Text(item.description, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${item.quantity} ${item.unit} x ${currencyFormat.format(item.rate)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(currencyFormat.format(item.totalCost), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                          onPressed: () => setState(() => _items.remove(item)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryTab() {
    final analysis = _analysis;
    if (analysis == null) {
      return const Center(child: Text("Add items to see analysis", style: TextStyle(color: Colors.grey)));
    }

    // Calculate dynamic totals
    final double transportationCost = _items.where((i) => i.category == 'Transportation' || i.category == 'Food & Accommodation').fold(0.0, (sum, i) => sum + i.totalCost);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
           const Text('Analysis Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
           const SizedBox(height: 12),
              
           Card(
             child: Padding(
               padding: const EdgeInsets.all(16),
               child: Column(
                 children: [
                   TextField(
                     controller: _additionalExpensesController,
                     keyboardType: TextInputType.number,
                     decoration: const InputDecoration(
                       labelText: 'Additional Expenses (%)',
                       border: OutlineInputBorder(),
                       helperText: 'Overhead, admin costs, etc.',
                     ),
                     onChanged: (_) => setState(() {}),
                   ),
                   const SizedBox(height: 12),
                   TextField(
                     controller: _minimumProfitController,
                     keyboardType: TextInputType.number,
                     decoration: const InputDecoration(
                       labelText: 'Minimum Profit Margin (%)',
                       border: OutlineInputBorder(),
                     ),
                     onChanged: (_) => setState(() {}),
                   ),
                 ],
               ),
             ),
           ),
           const SizedBox(height: 24),

           const Text('Cost Analysis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
           const SizedBox(height: 12),
              
           Card(
             color: Colors.blue.shade50,
             child: Padding(
               padding: const EdgeInsets.all(16),
               child: Column(
                 children: [
                   _ResultRow('Work Material Costs', analysis.categorizedExpenses['Material']!),
                   _ResultRow('Labor Costs', analysis.categorizedExpenses['Labor']!),
                   _ResultRow('Transportation', transportationCost),
                   _ResultRow('Equipment', analysis.categorizedExpenses['Equipment']!),
                   const Divider(),
                   _ResultRow('Work Execution Subtotal', 
                      analysis.categorizedExpenses['Material']! + 
                      analysis.categorizedExpenses['Labor']! + 
                      transportationCost + 
                      analysis.categorizedExpenses['Equipment']! +
                      (analysis.categorizedExpenses['Other'] ?? 0),
                      isBold: true
                   ),
                   const SizedBox(height: 8),
                   _ResultRow('Material Supply Costs', analysis.categorizedExpenses['Material Supply'] ?? 0, isBold: true),
                   const Divider(),
                   _ResultRow('Total Direct Cost', analysis.totalDirectCosts, isBold: true),
                   _ResultRow('Additional (${analysis.additionalExpensesPercent}%)', analysis.additionalExpensesAmount),
                   const Divider(thickness: 2),
                   _ResultRow('Total Estimated Cost', analysis.totalWithAdditional, isBold: true, isTotal: true),
                 ],
               ),
             ),
           ),
           const SizedBox(height: 24),

           const Text('Profit & Quote', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
           const SizedBox(height: 12),

           Card(
             color: Colors.green.shade50,
             child: Padding(
               padding: const EdgeInsets.all(16),
               child: Column(
                 children: [
                   _ResultRow('Total BOQ Value (Revenue)', analysis.totalBOQValue, isBold: true, color: Colors.blue[800]),
                   _ResultRow('Total Estimated Cost', analysis.totalWithAdditional, color: Colors.red[800]),
                   const Divider(thickness: 2),
                   _ResultRow('Projected Profit', analysis.projectedProfit, 
                     isBold: true, 
                     isTotal: true,
                     color: analysis.projectedProfit >= 0 ? Colors.green[800] : Colors.red[800]
                   ),
                   Text(
                     'Margin: ${analysis.projectedProfitMargin.toStringAsFixed(1)}%',
                     style: TextStyle(
                       fontWeight: FontWeight.bold,
                       color: analysis.projectedProfitMargin >= 0 ? Colors.green[800] : Colors.red[800],
                     ),
                   ),
                   const SizedBox(height: 16),
                   const Divider(),
                   _ResultRow('Min. Selling Price (Cost + Profit%)', analysis.minimumSellingPrice),
                 ],
               ),
             ),
           ),
        ],
      ),
    );
  }

  Widget _ResultRow(String label, double value, {bool isBold = false, bool isTotal = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 18 : 14,
              color: color,
            ),
          ),
          Text(
            currencyFormat.format(value),
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 18 : 14,
              color: isTotal ? AppTheme.primaryColor : color,
            ),
          ),
        ],
      ),
    );
  }
}
