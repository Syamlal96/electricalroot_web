import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../logic/company_provider.dart';
import '../../../data/models/company_profile_model.dart';
import '../../../config/app_theme.dart';

class CompanyProfileScreen extends StatefulWidget {
  const CompanyProfileScreen({super.key});

  @override
  State<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends State<CompanyProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _companyNameController;
  late TextEditingController _proprietorNameController;
  late TextEditingController _phoneNumberController;
  late TextEditingController _emailIdController;
  late TextEditingController _bankNameController;
  late TextEditingController _accountNameController;
  late TextEditingController _accountNumberController;
  late TextEditingController _ifscController;
  late TextEditingController _branchController;

  @override
  void initState() {
    super.initState();
    final profile = context.read<CompanyProvider>().profile;
    _companyNameController = TextEditingController(text: profile.companyName);
    _proprietorNameController = TextEditingController(text: profile.proprietorName);
    _phoneNumberController = TextEditingController(text: profile.phoneNumber);
    _emailIdController = TextEditingController(text: profile.emailId);
    _bankNameController = TextEditingController(text: profile.bankName);
    _accountNameController = TextEditingController(text: profile.accountName);
    _accountNumberController = TextEditingController(text: profile.accountNumber);
    _ifscController = TextEditingController(text: profile.ifsc);
    _branchController = TextEditingController(text: profile.branch);
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _proprietorNameController.dispose();
    _phoneNumberController.dispose();
    _emailIdController.dispose();
    _bankNameController.dispose();
    _accountNameController.dispose();
    _accountNumberController.dispose();
    _ifscController.dispose();
    _branchController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      final newProfile = CompanyProfileModel(
        companyName: _companyNameController.text,
        proprietorName: _proprietorNameController.text,
        bankName: _bankNameController.text,
        accountName: _accountNameController.text,
        accountNumber: _accountNumberController.text,
        ifsc: _ifscController.text,
        branch: _branchController.text,
        phoneNumber: _phoneNumberController.text,
        emailId: _emailIdController.text,
      );

      context.read<CompanyProvider>().updateProfile(newProfile);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Company Profile Updated")));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Company Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader("Company Details"),
                TextFormField(
                  controller: _companyNameController,
                  decoration: const InputDecoration(labelText: "Company Name"),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),
                TextFormField(
                  controller: _proprietorNameController,
                  decoration: const InputDecoration(labelText: "Proprietor Name"),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),
                TextFormField(
                  controller: _phoneNumberController,
                  decoration: const InputDecoration(labelText: "Phone Number"),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                  keyboardType: TextInputType.phone,
                ),
                TextFormField(
                  controller: _emailIdController,
                  decoration: const InputDecoration(labelText: "Email ID"),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                  keyboardType: TextInputType.emailAddress,
                ),
                
                const SizedBox(height: 24),
                _buildSectionHeader("Bank Details (Default for Invoices)"),
                TextFormField(
                  controller: _bankNameController,
                  decoration: const InputDecoration(labelText: "Bank Name"),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),
                TextFormField(
                  controller: _accountNameController,
                  decoration: const InputDecoration(labelText: "Account Name"),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),
                TextFormField(
                  controller: _accountNumberController,
                  decoration: const InputDecoration(labelText: "Account Number"),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),
                TextFormField(
                  controller: _ifscController,
                  decoration: const InputDecoration(labelText: "IFSC Code"),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),
                TextFormField(
                  controller: _branchController,
                  decoration: const InputDecoration(labelText: "Branch Name"),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),

                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("SAVE PROFILE"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blueAccent)),
        const Divider(color: Colors.blueAccent),
        const SizedBox(height: 8),
      ],
    );
  }
}
