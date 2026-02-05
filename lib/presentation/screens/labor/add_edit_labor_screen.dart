import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/app_theme.dart';
import '../../../logic/labor_provider.dart';
import '../../../data/models/labor_model.dart';

class AddEditLaborScreen extends StatefulWidget {
  final LaborModel? labor;

  const AddEditLaborScreen({super.key, this.labor});

  @override
  State<AddEditLaborScreen> createState() => _AddEditLaborScreenState();
}

class _AddEditLaborScreenState extends State<AddEditLaborScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _dailyRateController;
  late TextEditingController _foodAllowanceController;
  late TextEditingController _accommodationAllowanceController;
  
  LaborCategory _selectedCategory = LaborCategory.labor;
  bool _providesFood = false;
  bool _providesAccommodation = false;
  DateTime _joinDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.labor?.name ?? '');
    _phoneController = TextEditingController(text: widget.labor?.phone ?? '');
    _addressController = TextEditingController(text: widget.labor?.address ?? '');
    _dailyRateController = TextEditingController(
      text: widget.labor?.dailyRate.toString() ?? '',
    );
    _foodAllowanceController = TextEditingController(
      text: widget.labor?.foodAllowance?.toString() ?? '',
    );
    _accommodationAllowanceController = TextEditingController(
      text: widget.labor?.accommodationAllowance?.toString() ?? '',
    );
    
    if (widget.labor != null) {
      _selectedCategory = widget.labor!.category;
      _providesFood = widget.labor!.providesFood;
      _providesAccommodation = widget.labor!.providesAccommodation;
      _joinDate = widget.labor!.joinDate;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _dailyRateController.dispose();
    _foodAllowanceController.dispose();
    _accommodationAllowanceController.dispose();
    super.dispose();
  }

  Future<void> _saveLabor() async {
    if (!_formKey.currentState!.validate()) return;

    final labor = LaborModel(
      id: widget.labor?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      category: _selectedCategory,
      dailyRate: double.parse(_dailyRateController.text),
      foodAllowance: _foodAllowanceController.text.isEmpty 
          ? null 
          : double.parse(_foodAllowanceController.text),
      accommodationAllowance: _accommodationAllowanceController.text.isEmpty 
          ? null 
          : double.parse(_accommodationAllowanceController.text),
      providesFood: _providesFood,
      providesAccommodation: _providesAccommodation,
      currentProjectId: widget.labor?.currentProjectId,
      currentProjectName: widget.labor?.currentProjectName,
      joinDate: _joinDate,
      isActive: widget.labor?.isActive ?? true,
    );

    final provider = Provider.of<LaborProvider>(context, listen: false);
    
    if (widget.labor == null) {
      await provider.addLabor(labor);
    } else {
      await provider.updateLabor(labor);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.labor == null ? 'Add Labor' : 'Edit Labor'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Address',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            
            DropdownButtonFormField<LaborCategory>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category *',
                border: OutlineInputBorder(),
              ),
              items: LaborCategory.values.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(_getCategoryName(category)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedCategory = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _dailyRateController,
              decoration: const InputDecoration(
                labelText: 'Daily Rate *',
                border: OutlineInputBorder(),
                prefixText: '₹ ',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter daily rate';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _foodAllowanceController,
              decoration: const InputDecoration(
                labelText: 'Food Allowance (per day)',
                border: OutlineInputBorder(),
                prefixText: '₹ ',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            
            CheckboxListTile(
              title: const Text('Provides Food'),
              value: _providesFood,
              onChanged: (value) {
                setState(() {
                  _providesFood = value ?? false;
                });
              },
            ),
            const SizedBox(height: 16),
            
            TextFormField(
              controller: _accommodationAllowanceController,
              decoration: const InputDecoration(
                labelText: 'Accommodation Allowance (per day)',
                border: OutlineInputBorder(),
                prefixText: '₹ ',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            
            CheckboxListTile(
              title: const Text('Provides Accommodation'),
              value: _providesAccommodation,
              onChanged: (value) {
                setState(() {
                  _providesAccommodation = value ?? false;
                });
              },
            ),
            const SizedBox(height: 24),
            
            ElevatedButton(
              onPressed: _saveLabor,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppTheme.primaryColor,
              ),
              child: Text(
                widget.labor == null ? 'Add Labor' : 'Update Labor',
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCategoryName(LaborCategory category) {
    switch (category) {
      case LaborCategory.labor:
        return 'Labor';
      case LaborCategory.supervisor:
        return 'Supervisor';
      case LaborCategory.skilledWorker:
        return 'Skilled Worker';
      case LaborCategory.helper:
        return 'Helper';
    }
  }
}
