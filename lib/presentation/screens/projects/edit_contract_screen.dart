import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/project_model.dart';
import '../../../logic/project_provider.dart';
import '../../../config/app_theme.dart';
import 'package:intl/intl.dart';

class EditContractScreen extends StatefulWidget {
  final ProjectModel project;
  const EditContractScreen({super.key, required this.project});

  @override
  State<EditContractScreen> createState() => _EditContractScreenState();
}

class _EditContractScreenState extends State<EditContractScreen> {
  final _formKey = GlobalKey<FormState>();

  // Basic KSEB
  late TextEditingController _sectionNameCtrl;
  late TextEditingController _workCodeCtrl;
  late TextEditingController _agreementNoCtrl;
  late TextEditingController _workOrderNoCtrl;
  late TextEditingController _sdAmountCtrl;
  late TextEditingController _sdReceiptCtrl;

  // Tender / Quote
  bool _isTender = true;
  late TextEditingController _tenderNoCtrl;
  late TextEditingController _tenderFormFeeCtrl;
  late TextEditingController _tenderReceiptCtrl;
  late TextEditingController _emdAmountCtrl;
  late TextEditingController _emdReceiptCtrl;

  // Sub-Contract
  bool _isSubContract = false;
  late TextEditingController _subContractorNameCtrl;
  late TextEditingController _subContractAmountCtrl;

  // Dates
  DateTime? _agreementDate;
  DateTime? _completionDate;
  DateTime? _tenderDate;

  // Extensions
  List<TimeExtension> _extensions = [];

  @override
  void initState() {
    super.initState();
    final kseb = widget.project.ksebDetails!;
    
    _sectionNameCtrl = TextEditingController(text: widget.project.clientName);
    _workCodeCtrl = TextEditingController(text: kseb.workCode);
    _agreementNoCtrl = TextEditingController(text: kseb.agreementNumber);
    _workOrderNoCtrl = TextEditingController(text: kseb.workOrderNumber);
    _sdAmountCtrl = TextEditingController(text: kseb.sdAmount?.toString());
    _sdReceiptCtrl = TextEditingController(text: kseb.sdReceipt);
    
    _isTender = kseb.isTender;
    _tenderNoCtrl = TextEditingController(text: kseb.number);
    _tenderFormFeeCtrl = TextEditingController(text: kseb.tenderFormCash?.toString());
    _tenderReceiptCtrl = TextEditingController(text: kseb.tenderFormReceipt);
    _emdAmountCtrl = TextEditingController(text: kseb.emdAmount?.toString());
    _emdReceiptCtrl = TextEditingController(text: kseb.emdReceipt);
    _tenderDate = kseb.date;

    _isSubContract = kseb.isSubContracted;
    _subContractorNameCtrl = TextEditingController(text: kseb.subContractorName);
    _subContractAmountCtrl = TextEditingController(text: kseb.subContractAmount?.toString());

    _agreementDate = kseb.agreementDate;
    _completionDate = kseb.completionDate;
    _extensions = List.from(kseb.timeExtensions);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Contract Details")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionHeader("Work Info"),
            TextFormField(controller: _sectionNameCtrl, decoration: const InputDecoration(labelText: "Electrical Section Name")),
            TextFormField(controller: _workCodeCtrl, decoration: const InputDecoration(labelText: "Work Code")),
            TextFormField(controller: _workOrderNoCtrl, decoration: const InputDecoration(labelText: "Work Order No")),
            
            const SizedBox(height: 20),
            _buildSectionHeader("Tender / Quotation"),
            Row(
              children: [
                Expanded(child: RadioListTile(title: const Text("Tender"), value: true, groupValue: _isTender, onChanged: (v) => setState(() => _isTender = v!))),
                Expanded(child: RadioListTile(title: const Text("Quotation"), value: false, groupValue: _isTender, onChanged: (v) => setState(() => _isTender = v!))),
              ],
            ),
            
            TextFormField(controller: _tenderNoCtrl, decoration: InputDecoration(labelText: _isTender ? "Tender Number" : "Quotation Number")),
            _buildDatePicker("Date", _tenderDate, (d) => setState(() => _tenderDate = d)),

            if (_isTender) ...[
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextFormField(controller: _tenderFormFeeCtrl, decoration: const InputDecoration(labelText: "Form Fee (₹)"), keyboardType: TextInputType.number)),
                const SizedBox(width: 10),
                Expanded(child: TextFormField(controller: _tenderReceiptCtrl, decoration: const InputDecoration(labelText: "Receipt No"))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextFormField(controller: _emdAmountCtrl, decoration: const InputDecoration(labelText: "EMD Amount (₹)"), keyboardType: TextInputType.number)),
                const SizedBox(width: 10),
                Expanded(child: TextFormField(controller: _emdReceiptCtrl, decoration: const InputDecoration(labelText: "EMD Receipt"))),
              ]),
            ],

            const SizedBox(height: 20),
            _buildSectionHeader("Agreement & SD"),
            TextFormField(controller: _agreementNoCtrl, decoration: const InputDecoration(labelText: "Agreement Number")),
            _buildDatePicker("Agreement Date", _agreementDate, (d) => setState(() => _agreementDate = d)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: TextFormField(controller: _sdAmountCtrl, decoration: const InputDecoration(labelText: "SD Amount (₹)"), keyboardType: TextInputType.number)),
              const SizedBox(width: 10),
              Expanded(child: TextFormField(controller: _sdReceiptCtrl, decoration: const InputDecoration(labelText: "SD Receipt"))),
            ]),
            _buildDatePicker("Completion Date", _completionDate, (d) => setState(() => _completionDate = d)),

            const SizedBox(height: 20),
            _buildSectionHeader("Time Extensions"),
            ..._extensions.asMap().entries.map((entry) => ListTile(
              title: Text("Ext ${entry.key + 1}: Order ${entry.value.orderNumber}"),
              subtitle: Text("Till: ${DateFormat('dd/MM/yyyy').format(entry.value.extendedDate)}"),
              trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _extensions.removeAt(entry.key))),
            )),
            OutlinedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("Add Extension"),
              onPressed: _showAddExtensionDialog,
            ),

            const SizedBox(height: 20),
            _buildSectionHeader("Execution Mode"),
             SwitchListTile(
              title: const Text("Is Sub-Contracted?"),
              value: _isSubContract,
              onChanged: (v) => setState(() => _isSubContract = v),
            ),
            if (_isSubContract) ...[
              TextFormField(controller: _subContractorNameCtrl, decoration: const InputDecoration(labelText: "Sub-Contractor Name")),
              TextFormField(controller: _subContractAmountCtrl, decoration: const InputDecoration(labelText: "Contract Amount (₹)"), keyboardType: TextInputType.number),
            ],

            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: _saveDetails,
              child: const Text("SAVE DETAILS"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryColor)),
    );
  }

  Widget _buildDatePicker(String label, DateTime? date, Function(DateTime) onSelect) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(date != null ? DateFormat('dd/MM/yyyy').format(date) : "Select Date"),
      trailing: const Icon(Icons.calendar_today),
      onTap: () async {
        final d = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2030), initialDate: date ?? DateTime.now());
        if (d != null) onSelect(d);
      },
    );
  }

  void _showAddExtensionDialog() {
    final orderCtrl = TextEditingController();
    DateTime extDate = DateTime.now();
    DateTime orderDate = DateTime.now();

    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text("Add Extension"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: orderCtrl, decoration: const InputDecoration(labelText: "Order Number")),
          const SizedBox(height: 10),
          ElevatedButton(child: Text("Order Date: ${DateFormat('dd/MM/yy').format(orderDate)}"), onPressed: () async {
             final d = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2030), initialDate: orderDate);
             if(d!=null) orderDate = d;
          }),
           const SizedBox(height: 10),
           ElevatedButton(child: Text("Extended To: ${DateFormat('dd/MM/yy').format(extDate)}"), onPressed: () async {
             final d = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2030), initialDate: extDate);
             if(d!=null) extDate = d;
          }),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
        ElevatedButton(onPressed: () {
          setState(() {
            _extensions.add(TimeExtension(
              orderNumber: orderCtrl.text,
              date: orderDate,
              extendedDate: extDate
            ));
          });
          Navigator.pop(ctx);
        }, child: const Text("Add")),
      ],
    ));
  }

  void _saveDetails() {
    if (_formKey.currentState!.validate()) {
      final updatedKseb = KSEBDetails(
        uniqueId: widget.project.ksebDetails!.uniqueId,
        workCode: _workCodeCtrl.text,
        isTender: _isTender,
        number: _tenderNoCtrl.text,
        date: _tenderDate,
        tenderFormCash: double.tryParse(_tenderFormFeeCtrl.text),
        tenderFormReceipt: _tenderReceiptCtrl.text,
        emdAmount: double.tryParse(_emdAmountCtrl.text),
        emdReceipt: _emdReceiptCtrl.text,
        workOrderNumber: _workOrderNoCtrl.text,
        agreementNumber: _agreementNoCtrl.text,
        agreementDate: _agreementDate,
        sdAmount: double.tryParse(_sdAmountCtrl.text),
        sdReceipt: _sdReceiptCtrl.text,
        completionDate: _completionDate,
        timeExtensions: _extensions,
        isSubContracted: _isSubContract,
        subContractorName: _subContractorNameCtrl.text,
        subContractAmount: double.tryParse(_subContractAmountCtrl.text),
        boqItems: widget.project.ksebDetails!.boqItems,
      );

      final updatedProject = widget.project.copyWith(
        clientName: _sectionNameCtrl.text,
        ksebDetails: updatedKseb,
      );

      Provider.of<ProjectProvider>(context, listen: false).updateProject(updatedProject);
      Navigator.pop(context);
    }
  }
}
