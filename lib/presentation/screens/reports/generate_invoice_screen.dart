import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../logic/company_provider.dart';
import '../../../logic/project_provider.dart';
import '../../../services/pdf_service.dart';

class GenerateInvoiceScreen extends StatefulWidget {
  const GenerateInvoiceScreen({super.key});

  @override
  State<GenerateInvoiceScreen> createState() => _GenerateInvoiceScreenState();
}

class _GenerateInvoiceScreenState extends State<GenerateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _toAddressController = TextEditingController();
  DateTime _invoiceDate = DateTime.now();
  
  // Items List
  final List<InvoiceItem> _items = [];

  // Item Controllers
  final _descController = TextEditingController();
  final _qtyController = TextEditingController();
  final _rateController = TextEditingController();

  // No local bank controllers needed
    
  void _addItem() {
    if (_descController.text.isNotEmpty && _qtyController.text.isNotEmpty && _rateController.text.isNotEmpty) {
      setState(() {
        _items.add(InvoiceItem(
          description: _descController.text,
          quantity: double.tryParse(_qtyController.text) ?? 0,
          rate: double.tryParse(_rateController.text) ?? 0,
        ));
        
        // Clear inputs
        _descController.clear();
        _qtyController.clear();
        _rateController.clear();
      });
    }
  }

  void _generatePdf() async {
    if (_formKey.currentState!.validate()) {
      if (_items.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please add at least one item")));
        return;
      }

      // Fetch Company Profile
      final profile = context.read<CompanyProvider>().profile;

      await PdfService.generateMaterialSupplyInvoice(
        toAddress: _toAddressController.text,
        date: _invoiceDate,
        items: _items.map((e) => {
          'description': e.description,
          'quantity': e.quantity,
          'rate': e.rate,
        }).toList(),
        companyProfile: profile, // Pass the whole profile
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Generate Invoice")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quick Select Section (Autofill)
                Consumer<ProjectProvider>(
                  builder: (context, provider, child) {
                    final sections = provider.allProjects
                        .map((p) => p.clientName)
                        .where((n) => n.isNotEmpty)
                        .toSet()
                        .toList()
                      ..sort();
                    
                    if (sections.isEmpty) return const SizedBox.shrink();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: "Quick Select Section (Autofill Address)",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.flash_on),
                        ),
                        items: sections.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _toAddressController.text = "The Assistant Engineer,\nElectrical Section $val,\nKerala State Electricity Board Ltd.";
                            });
                          }
                        },
                      ),
                    );
                  }
                ),

                TextFormField(
                  controller: _toAddressController,
                  decoration: const InputDecoration(
                    labelText: "To Address",
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text("Date: ${DateFormat('dd-MM-yyyy').format(_invoiceDate)}"),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await showDatePicker(context: context, initialDate: _invoiceDate, firstDate: DateTime(2020), lastDate: DateTime.now());
                    if (d != null) setState(() => _invoiceDate = d);
                  },
                ),
                const Divider(),
                const Text("Items", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                
                // Add Item Row
                Row(
                  children: [
                    Expanded(flex: 3, child: TextField(controller: _descController, decoration: const InputDecoration(labelText: "Description", isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(flex: 1, child: TextField(controller: _qtyController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Qty", isDense: true))),
                    const SizedBox(width: 8),
                    Expanded(flex: 1, child: TextField(controller: _rateController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Rate", isDense: true))),
                    IconButton(icon: const Icon(Icons.add_circle, color: Colors.blue), onPressed: _addItem),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Items List
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return ListTile(
                        title: Text(item.description),
                        subtitle: Text("${item.quantity} x ₹${item.rate}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("₹${item.total.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => setState(() => _items.removeAt(index)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 16), // Divider removed

                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text("GENERATE INVOICE PDF"),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                    onPressed: _generatePdf,
                  ),
                ),
                const SizedBox(height: 30), // Bottom padding
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class InvoiceItem {
  final String description;
  final double quantity;
  final double rate;

  InvoiceItem({required this.description, required this.quantity, required this.rate});

  double get total => quantity * rate;
}
