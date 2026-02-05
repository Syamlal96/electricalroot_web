import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/project_model.dart';
import '../../../logic/transaction_provider.dart';
import '../../../logic/project_provider.dart';
import 'package:intl/intl.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionType? initialType;
  final ProjectModel? initialProject;
  final String? initialCategory;
  final String? initialDescription;

  const AddTransactionScreen({
    super.key,
    this.initialType,
    this.initialProject,
    this.initialCategory,
    this.initialDescription,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late TextEditingController _categoryController;
  
  ProjectModel? _selectedProject;
  DateTime _selectedDate = DateTime.now();
  PaymentMode _selectedPaymentMode = PaymentMode.cash;

  // Tax State
  bool _isTaxable = false;
  double? _selectedTaxPercentage;
  bool _isInterState = false; // true = IGST, false = CGST+SGST

  @override
  void initState() {
    super.initState();
    // Set initial tab index based on passed type
    int initialIndex = widget.initialType == TransactionType.expense ? 1 : 0;
    _tabController = TabController(length: 2, vsync: this, initialIndex: initialIndex);
    
    _amountController = TextEditingController();
    _descriptionController = TextEditingController(text: widget.initialDescription);
    _categoryController = TextEditingController(text: widget.initialCategory);
    _selectedProject = widget.initialProject;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Transaction"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.arrow_downward), text: "Income"),
            Tab(icon: Icon(Icons.arrow_upward), text: "Expense"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTransactionForm(TransactionType.income),
          _buildTransactionForm(TransactionType.expense),
        ],
      ),
    );
  }

  Widget _buildTransactionForm(TransactionType type) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              type == TransactionType.income ? "Add Income" : "Add Expense",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // Project Selection
            Consumer2<ProjectProvider, TransactionProvider>(
              builder: (context, projectProvider, transactionProvider, _) {
                // Filter Logic:
                // 1. Project is Ongoing OR WorkCompleted
                // 2. OR Project is Completed BUT Income < FinalBillAmount
                
                final allProjects = projectProvider.allProjects;
                final eligibleProjects = allProjects.where((p) {
                   if (p.status != ProjectStatus.completed) return true;
                   
                   // For completed projects, check if fully paid
                   final totalIncome = transactionProvider.getProjectIncome(p.id);
                   final billAmount = p.finalBillAmount ?? p.estimatedAmount;
                   
                   // Allow adding income if we haven't received the full amount yet
                   // Use a small epsilon for double comparison
                   return totalIncome < (billAmount - 1.0); 
                }).toList();

                // If _selectedProject is set (passed from param) but not in list (e.g. fully paid but user forced entry via Deep Link?? Unlikely), 
                // we should probably still allow it or let it be null. 
                // However, the user flow is: Check list. If passed param is not in list, it might be confusing.
                // Let's assume if it's passed explicitly, we respect it.
                
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Link to Project (Optional)", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<ProjectModel>(
                          value: _selectedProject,
                          decoration: const InputDecoration(
                            labelText: "Select Project",
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.folder),
                          ),
                          items: [
                            const DropdownMenuItem<ProjectModel>(
                              value: null,
                              child: Text("No Project (General)"),
                            ),
                            ...eligibleProjects.map((project) => DropdownMenuItem(
                              value: project,
                              child: Text(
                                project.name + (project.status == ProjectStatus.completed ? " (Completed)" : ""),
                                style: TextStyle(
                                  color: project.status == ProjectStatus.completed ? Colors.grey : Colors.black
                                ),
                              ),
                            )),
                            // Ensure selected project is in the list to avoid dropdown error
                            if (_selectedProject != null && !eligibleProjects.any((p) => p.id == _selectedProject!.id))
                               DropdownMenuItem(
                                value: _selectedProject,
                                child: Text(_selectedProject!.name),
                              )
                          ],
                          onChanged: (value) => setState(() => _selectedProject = value),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // Amount
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount (₹)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.currency_rupee),
              ),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Payment Mode
            DropdownButtonFormField<PaymentMode>(
              value: _selectedPaymentMode,
              decoration: const InputDecoration(
                labelText: "Payment Mode",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.payment),
              ),
              items: PaymentMode.values.map((mode) {
                return DropdownMenuItem(
                  value: mode,
                  child: Text(mode.name.toUpperCase()),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedPaymentMode = value!),
            ),
            const SizedBox(height: 16),

            // Tax Section (Optional)
            SwitchListTile(
              title: const Text("Taxable Transaction (GST)?"),
              value: _isTaxable,
              onChanged: (val) {
                setState(() {
                  _isTaxable = val;
                  if (!val) {
                    _selectedTaxPercentage = null;
                  }
                });
              },
            ),
            if (_isTaxable) ...[
               Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<double>(
                      value: _selectedTaxPercentage,
                      decoration: const InputDecoration(
                        labelText: "GST %",
                        border: OutlineInputBorder(),
                      ),
                      items: [5, 12, 18, 28].map((e) => DropdownMenuItem(
                        value: e.toDouble(),
                        child: Text("$e%"),
                      )).toList(),
                      onChanged: (val) => setState(() => _selectedTaxPercentage = val),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CheckboxListTile(
                      title: const Text("Inter-state? (IGST)"),
                      value: _isInterState, 
                      onChanged: (val) => setState(() => _isInterState = val ?? false),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    )
                  )
                ],
               ),
               if (_amountController.text.isNotEmpty && _selectedTaxPercentage != null)
                 Padding(
                   padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                   child: Container(
                     padding: const EdgeInsets.all(8),
                     color: Colors.grey.shade100,
                     child: Builder(
                       builder: (context) {
                         double amount = double.tryParse(_amountController.text) ?? 0;
                         // Assuming Tax is INCLUSIVE for simplicity in entry, or EXCLUSIVE? 
                         // Let's do EXCLUSIVE (Amount + Tax) as it's cleaner for "Add Transaction" usually.
                         // Or Inclusive? "Amount" usually means the bill total.
                         // Let's assume the entered Amount is the TOTAL paid.
                         // So Base = Total / (1 + rate/100)
                         
                         // BUT, user might want to enter Base Amount and have Tax added.
                         // Let's stick to: Entered Amount is the FINAL AMOUNT.
                         // We just back-calculate the tax component for reporting.
                         
                         double rate = _selectedTaxPercentage!;
                         double baseAmount = amount / (1 + (rate / 100));
                         double totalTax = amount - baseAmount;
                         
                         return Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text("Base Amount: ₹${baseAmount.toStringAsFixed(2)}"),
                             Text("Tax Amount (${rate.toStringAsFixed(0)}%): ₹${totalTax.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                             if (_isInterState)
                               Text("IGST: ₹${totalTax.toStringAsFixed(2)}")
                             else
                               Text("CGST: ₹${(totalTax/2).toStringAsFixed(2)} | SGST: ₹${(totalTax/2).toStringAsFixed(2)}"),
                           ],
                         );
                       }
                     ),
                   ),
                 ),
            ],
            const SizedBox(height: 16),

            // Category
            TextFormField(
              controller: _categoryController,
              decoration: InputDecoration(
                labelText: type == TransactionType.income ? 'Category (e.g., Payment Received)' : 'Category (e.g., Material, Labor)',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.category),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes),
              ),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Date
            ListTile(
              title: const Text("Date"),
              subtitle: Text(DateFormat('dd-MM-yyyy').format(_selectedDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _selectedDate = date);
              },
            ),
            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: Text(type == TransactionType.income ? "ADD INCOME" : "ADD EXPENSE"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: type == TransactionType.income ? Colors.green : Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _saveTransaction(type),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveTransaction(TransactionType type) {
    if (_formKey.currentState!.validate()) {
      double? cgst, sgst, igst, taxPercentage;
      double amount = double.tryParse(_amountController.text) ?? 0.0;
      
      if (_isTaxable && _selectedTaxPercentage != null && amount > 0) {
        taxPercentage = _selectedTaxPercentage;
        double baseAmount = amount / (1 + (taxPercentage! / 100));
        double totalTax = amount - baseAmount;
        
        if (_isInterState) {
          igst = totalTax;
        } else {
          cgst = totalTax / 2;
          sgst = totalTax / 2;
        }
      }

      final transaction = Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: type,
        amount: amount,
        description: _descriptionController.text,
        date: _selectedDate,
        projectId: _selectedProject?.id,
        projectName: _selectedProject?.name,
        category: _categoryController.text.isEmpty ? null : _categoryController.text,
        paymentMode: _selectedPaymentMode,
        isTaxable: _isTaxable,
        taxPercentage: taxPercentage,
        cgst: cgst,
        sgst: sgst,
        igst: igst,
      );

      Provider.of<TransactionProvider>(context, listen: false).addTransaction(transaction);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${type == TransactionType.income ? "Income" : "Expense"} added successfully!')),
      );

      Navigator.pop(context);
    }
  }
}
