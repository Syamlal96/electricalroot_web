import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/app_theme.dart';
import '../../../data/models/project_model.dart';
import 'package:provider/provider.dart';
import '../../../logic/project_provider.dart';

class AddProjectScreen extends StatefulWidget {
  const AddProjectScreen({super.key});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Project'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          unselectedLabelStyle: GoogleFonts.inter(),
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: const [
            Tab(text: "KSEB Contract"),
            Tab(text: "Sub-Contract"),
            Tab(text: "AutoCAD"),
            Tab(text: "Wiring Work"),
            Tab(text: "Material Supply"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ProjectForm(type: ProjectType.ksebContract),
          _ProjectForm(type: ProjectType.subContractTaken),
          _ProjectForm(type: ProjectType.autoCad),
          _ProjectForm(type: ProjectType.wiringWork),
          _ProjectForm(type: ProjectType.materialSupply),
        ],
      ),
    );
  }
}

class _ProjectForm extends StatefulWidget {
  final ProjectType type;
  const _ProjectForm({required this.type});

  @override
  State<_ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<_ProjectForm> {
  final _formKey = GlobalKey<FormState>();
  
  // Common Controllers
  final _nameController = TextEditingController();
  final _clientController = TextEditingController();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  final _selfDeclarationController = TextEditingController(); // Custom declaration
  
  // Specific Controllers
  final _agreementNoController = TextEditingController();
  final _uniqueWorkIdController = TextEditingController();
  final _workNameController = TextEditingController();
  final _mainContractorController = TextEditingController();
  final _originalAmountController = TextEditingController();
  
  // Date Time
  DateTime _startDate = DateTime.now();
  bool _isWorkWhileAbroad = false;
  
  // Wiring Work Type
  WiringWorkType _wiringWorkType = WiringWorkType.newInstallation;

  @override
  void initState() {
    super.initState();
    // Auto-generate Unique Work ID for KSEB projects
    if (widget.type == ProjectType.ksebContract) {
      _uniqueWorkIdController.text = 'KSEB-${DateTime.now().millisecondsSinceEpoch}';
    }
    // Auto-generate Unique Work ID for Sub-Contract Taken projects
    if (widget.type == ProjectType.subContractTaken) {
      _uniqueWorkIdController.text = 'SUB-${DateTime.now().millisecondsSinceEpoch}';
    }
    // Auto-generate Unique Work ID for AutoCAD projects
    if (widget.type == ProjectType.autoCad) {
      _uniqueWorkIdController.text = 'CAD-${DateTime.now().millisecondsSinceEpoch}';
    }
    // Auto-generate Unique Work ID for Wiring Work projects
    if (widget.type == ProjectType.wiringWork) {
      _uniqueWorkIdController.text = 'WIRE-NEW-${DateTime.now().millisecondsSinceEpoch}';
    }
    // Auto-generate Unique Work ID for Material Supply projects
    if (widget.type == ProjectType.materialSupply) {
      _uniqueWorkIdController.text = 'SUPPLY-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(widget.type),
            const SizedBox(height: 24),
            
            // Common Fields
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Project Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.work_outline),
              ),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _clientController,
              decoration: InputDecoration(
                labelText: widget.type == ProjectType.ksebContract ? 'Section / Office Name' : 'Client Name',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.person_outline),
              ),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
             const SizedBox(height: 16),

             // Type Specific Fields
             if (widget.type == ProjectType.ksebContract) ...[
               TextFormField(
                 controller: _agreementNoController,
                 decoration: const InputDecoration(
                   labelText: 'Agreement Number',
                   border: OutlineInputBorder(),
                   prefixIcon: Icon(Icons.numbers),
                 ),
               ),
               const SizedBox(height: 16),
               TextFormField(
                 controller: _uniqueWorkIdController,
                 decoration: const InputDecoration(
                   labelText: 'Unique Work ID (Auto-generated)',
                   border: OutlineInputBorder(),
                   prefixIcon: Icon(Icons.tag),
                 ),
               ),
               const SizedBox(height: 16),
               TextFormField(
                 controller: _workNameController,
                 decoration: const InputDecoration(
                   labelText: 'Work Name',
                   border: OutlineInputBorder(),
                   prefixIcon: Icon(Icons.description),
                 ),
               ),
               const SizedBox(height: 16),
             ],

             if (widget.type == ProjectType.subContractTaken) ...[
               TextFormField(
                 controller: _uniqueWorkIdController,
                 decoration: const InputDecoration(
                   labelText: 'Unique Work ID (Auto-generated)',
                   border: OutlineInputBorder(),
                   prefixIcon: Icon(Icons.tag),
                 ),
                 enabled: false,
                 style: const TextStyle(color: Colors.grey),
               ),
               const SizedBox(height: 16),
               TextFormField(
                 controller: _mainContractorController,
                 decoration: const InputDecoration(
                   labelText: 'Main Contractor Name',
                   border: OutlineInputBorder(),
                   prefixIcon: Icon(Icons.business),
                 ),
                 validator: (v) => v!.isEmpty ? 'Required' : null,
               ),
               const SizedBox(height: 16),
               TextFormField(
                 controller: _originalAmountController,
                 keyboardType: TextInputType.number,
                 decoration: const InputDecoration(
                   labelText: 'Original Contract Amount (₹)',
                   border: OutlineInputBorder(),
                   prefixIcon: Icon(Icons.currency_rupee),
                 ),
                 validator: (v) => v!.isEmpty ? 'Required' : null,
               ),
               const SizedBox(height: 16),
             ],
if (widget.type == ProjectType.autoCad) ...[ 
  TextFormField(
    controller: _uniqueWorkIdController,
    decoration: const InputDecoration(
      labelText: 'Unique Work ID (Auto-generated)',
      border: OutlineInputBorder(),
      prefixIcon: Icon(Icons.tag),
    ),
    enabled: false,
    style: const TextStyle(color: Colors.grey),
  ),
  const SizedBox(height: 16),
],
              if (widget.type == ProjectType.wiringWork) ...[
                TextFormField(
                  controller: _uniqueWorkIdController,
                  decoration: const InputDecoration(
                    labelText: 'Unique Work ID (Auto-generated)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.tag),
                  ),
                  enabled: false,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Work Type", style: TextStyle(fontWeight: FontWeight.bold)),
                        RadioListTile<WiringWorkType>(
                          title: const Text("New Installation"),
                          subtitle: const Text("Requires KSEB notification"),
                          value: WiringWorkType.newInstallation,
                          groupValue: _wiringWorkType,
                          onChanged: (v) {
                            setState(() {
                              _wiringWorkType = v!;
                              _uniqueWorkIdController.text = 'WIRE-NEW-${DateTime.now().millisecondsSinceEpoch}';
                            });
                          },
                        ),
                        RadioListTile<WiringWorkType>(
                          title: const Text("Maintenance"),
                          value: WiringWorkType.maintenance,
                          groupValue: _wiringWorkType,
                          onChanged: (v) {
                            setState(() {
                              _wiringWorkType = v!;
                              _uniqueWorkIdController.text = 'WIRE-MAINT-${DateTime.now().millisecondsSinceEpoch}';
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (widget.type == ProjectType.materialSupply) ...[
                TextFormField(
                  controller: _uniqueWorkIdController,
                  decoration: const InputDecoration(
                    labelText: 'Unique Supply ID (Auto-generated)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.tag),
                  ),
                  enabled: false,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
              ],

             TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Estimated Amount (₹)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.currency_rupee),
              ),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Date Picker
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Start Date"),
              subtitle: Text("${_startDate.day}/${_startDate.month}/${_startDate.year}"),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final d = await showDatePicker(
                  context: context, 
                  firstDate: DateTime(2020), 
                  lastDate: DateTime(2030),
                  initialDate: _startDate
                );
                if(d != null) setState(() => _startDate = d);
              },
            ),
            const Divider(),
            
            TextFormField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description / Notes',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            
            CheckboxListTile(
              title: const Text("Work done while I was abroad"),
              subtitle: const Text("Mark if this project was executed in India while you were overseas"),
              value: _isWorkWhileAbroad,
              onChanged: (v) => setState(() => _isWorkWhileAbroad = v!),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _selfDeclarationController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Self Declaration (Optional)',
                hintText: 'I, SYAMLAL T S, hereby declare that this work...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            
            ElevatedButton(
              onPressed: _saveProject,
              child: const Text("SAVE PROJECT"),
            ),
             const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ProjectType type) {
    String title = "";
    String subtitle = "";
    IconData icon = Icons.work;

    switch (type) {
      case ProjectType.ksebContract:
        title = "Main Contract (KSEB)";
        subtitle = "Manage works taken directly from KSEB.";
        icon = Icons.flash_on;
        break;
      case ProjectType.subContractTaken:
        title = "Sub-Contract Taken";
        subtitle = "Works taken from other contractors.";
        icon = Icons.handshake;
        break;
      case ProjectType.autoCad:
        title = "AutoCAD Drawing";
        subtitle = "Drafting and design projects.";
        icon = Icons.architecture;
        break;
      case ProjectType.wiringWork:
        title = "Wiring Works";
        subtitle = "Domestic and commercial wiring jobs.";
        icon = Icons.electrical_services;
        break;
      case ProjectType.materialSupply:
        title = "Material Supply";
        subtitle = "Supply materials to clients or sites.";
        icon = Icons.local_shipping;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 32, color: AppTheme.primaryColor),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
                Text(subtitle, style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _saveProject() {
    if (_formKey.currentState!.validate()) {
      
      KSEBDetails? ksebDetails;
      if (widget.type == ProjectType.ksebContract) {
        ksebDetails = KSEBDetails(
          uniqueId: _uniqueWorkIdController.text,
          workCode: "WC-${DateTime.now().second}",
        );
      }

      SubContractDetails? subContractDetails;
      if (widget.type == ProjectType.subContractTaken) {
        final originalAmt = double.tryParse(_originalAmountController.text) ?? 0.0;
        final ourAmt = double.tryParse(_amountController.text) ?? 0.0;
        
        subContractDetails = SubContractDetails(
          uniqueWorkId: _uniqueWorkIdController.text,
          mainContractorName: _mainContractorController.text,
          originalAmount: originalAmt,
          ourAmount: ourAmt,
        );
      }

      WiringWorkDetails? wiringWorkDetails;
      if (widget.type == ProjectType.wiringWork) {
        wiringWorkDetails = WiringWorkDetails(
          uniqueWorkId: _uniqueWorkIdController.text,
          workType: _wiringWorkType,
        );
      }

      MaterialSupplyDetails? materialSupplyDetails;
      if (widget.type == ProjectType.materialSupply) {
          materialSupplyDetails = MaterialSupplyDetails(
            uniqueWorkId: _uniqueWorkIdController.text,
          ); 
      }

      // AutoCAD work ID in otherDetails
      Map<String, dynamic>? otherDetails;
      if (widget.type == ProjectType.autoCad) {
        otherDetails = {
          'uniqueWorkId': _uniqueWorkIdController.text,
          'description': _descController.text,
        };
      } else {
        otherDetails = {
          'description': _descController.text,
        };
      }

      final project = ProjectModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        type: widget.type,
        clientName: _clientController.text,
        estimatedAmount: double.tryParse(_amountController.text) ?? 0.0,
        startDate: _startDate,
        ksebDetails: ksebDetails,
        subContractDetails: subContractDetails,
        wiringWorkDetails: wiringWorkDetails,
        materialSupplyDetails: materialSupplyDetails,
        otherDetails: otherDetails,
        selfDeclaration: _selfDeclarationController.text.isNotEmpty ? _selfDeclarationController.text : null,
        isWorkWhileAbroad: _isWorkWhileAbroad,
      );

      Provider.of<ProjectProvider>(context, listen: false).addProject(project);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Project Saved Successfully!')),
      );
      Navigator.pop(context);
    }
  }
}
