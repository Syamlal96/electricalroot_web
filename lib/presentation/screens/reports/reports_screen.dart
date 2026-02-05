import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../logic/project_provider.dart';
import '../../../logic/transaction_provider.dart';
import '../../../logic/asset_provider.dart';
import '../../../data/models/project_model.dart'; // Import ProjectModel
import '../../../services/pdf_service.dart';
import '../../../config/app_theme.dart';
import '../../../utils/financial_year_helper.dart';
import '../../widgets/fy_selector_widget.dart';
import 'balance_sheet_screen.dart';
import 'tax_report_screen.dart';
import 'generate_invoice_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedReportType = 'Projects';
  String? _selectedProjectId;
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedFY; // Financial Year filter
  final _sectionNameController = TextEditingController();

  final dateFormat = DateFormat('dd-MM-yyyy');
  
  @override
  void dispose() {
    _sectionNameController.dispose();
    super.dispose();
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  Future<void> _generateReport() async {
    final projectProvider = Provider.of<ProjectProvider>(context, listen: false);
    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    final assetProvider = Provider.of<AssetProvider>(context, listen: false);

    try {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Generating Report...')),
        );
      }

      // Filter projects by FY if selected
      List<ProjectModel> filteredProjects = projectProvider.allProjects;
      if (_selectedFY != null) {
        filteredProjects = projectProvider.allProjects.where((p) {
          return FinancialYearHelper.isDateInFY(p.startDate, _selectedFY!);
        }).toList();
      }

      // Filter transactions by FY if selected
      List transactions = transactionProvider.transactions;
      if (_selectedFY != null) {
        transactions = transactionProvider.transactions.where((t) {
          return FinancialYearHelper.isDateInFY(t.date, _selectedFY!);
        }).toList();
      }

      switch (_selectedReportType) {
        case 'Projects':
          await PdfService.generateProjectsReport(filteredProjects);
          break;
        case 'Section-wise Report':
           // Empty text means ALL SECTIONS
           await PdfService.generateSectionReport(filteredProjects, _sectionNameController.text.isEmpty ? null : _sectionNameController.text);
           break;
        case 'Period Abstract':
           await PdfService.generatePeriodAbstractReport(filteredProjects, _startDate, _endDate);
           break;
        case 'Detailed Project Report':
           if (_selectedProjectId == null) throw Exception("Please select a project.");
           final project = projectProvider.allProjects.firstWhere((p) => p.id == _selectedProjectId);
           await PdfService.generateDetailedProjectReport(project);
           break;
        case 'Transactions':
          await PdfService.generateTransactionsReport(
            transactions,
            _startDate,
            _endDate,
          );
          break;
        case 'Dashboard':
          await PdfService.generateDashboardReport(
            projectProvider,
            transactionProvider,
          );
          break;
        case 'BOQ Analysis':
          if (_selectedProjectId == null) {
              throw Exception("Please select a project first");
          }
          final project = projectProvider.allProjects.firstWhere((p) => p.id == _selectedProjectId);
          if (project.boqAnalysis != null) {
             await PdfService.generateBOQAnalysisReport(project.boqAnalysis!);
          } else {
             throw Exception("Selected project has no BOQ Analysis saved.");
          }
          break;
        case 'Asset Report':
          await PdfService.generateAssetsReport(assetProvider.assets);
          break;
        case 'Balance Sheet':
          await PdfService.generateBalanceSheet(assetProvider, transactionProvider);
          break;
        case 'Income Tax Report':
          await PdfService.generateIncomeTaxReport(transactionProvider, _startDate, _endDate);
          break;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report generated successfully!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            const Text(
              'Live Reports',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _ReportNavCard(
                    title: "Balance Sheet",
                    icon: Icons.account_balance,
                    color: Colors.blue.shade700,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BalanceSheetScreen())),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ReportNavCard(
                    title: "GST Report",
                    icon: Icons.percent,
                    color: Colors.orange.shade700,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TaxReportScreen())),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ReportNavCard(
              title: "KSEB Invoice Generator",
              icon: Icons.receipt_long,
              color: Colors.purple.shade700,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GenerateInvoiceScreen())),
            ),
            const SizedBox(height: 32),

            const Text(
              'Generate PDF Reports',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // Report Type Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Report Type', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedReportType,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description),
                      ),
                      items: ['Projects', 'Section-wise Report', 'Period Abstract', 'Detailed Project Report', 'Transactions', 'Dashboard', 'BOQ Analysis', 'Asset Report', 'Balance Sheet', 'Income Tax Report']
                          .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                          .toList(),
                      onChanged: (value) => setState(() {
                         _selectedReportType = value!;
                         // Reset filters when switching
                         _selectedProjectId = null;
                         _startDate = null; 
                         _endDate = null;
                         _selectedFY = null;
                         _sectionNameController.clear();
                      }),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Financial Year Filter (for most reports)
            if (_selectedReportType != 'BOQ Analysis' && _selectedReportType != 'Detailed Project Report') ...[
              FYSelectorWidget(
                selectedFY: _selectedFY,
                onChanged: (fy) => setState(() => _selectedFY = fy),
                showAllOption: true,
              ),
              const SizedBox(height: 16),
            ],

            // Section Name Dropdown
            if (_selectedReportType == 'Section-wise Report') ...[
               Consumer<ProjectProvider>(
                 builder: (context, provider, child) {
                   // Get unique section names from all projects
                   final uniqueSections = provider.allProjects
                       .map((p) => p.clientName)
                       .where((name) => name.isNotEmpty)
                       .toSet()
                       .toList()
                     ..sort();
                   
                   if (uniqueSections.isEmpty) {
                     return const Card(
                       child: Padding(
                         padding: EdgeInsets.all(16.0),
                         child: Text("No sections found. Add projects first.", style: TextStyle(color: Colors.orange)),
                       ),
                     );
                   }
                   
                     return Card(
                     child: Padding(
                       padding: const EdgeInsets.all(16),
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           const Text('Select Section', style: TextStyle(fontWeight: FontWeight.bold)),
                           const SizedBox(height: 12),
                           DropdownButtonFormField<String?>(
                             value: _sectionNameController.text.isEmpty ? null : _sectionNameController.text,
                             isExpanded: true,
                             decoration: const InputDecoration(
                               border: OutlineInputBorder(),
                               prefixIcon: Icon(Icons.location_city),
                             ),
                             hint: const Text("Select Section"),
                             items: [
                               const DropdownMenuItem<String?>(value: null, child: Text("All Sections (Combined Report)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
                               ...uniqueSections.map((section) => DropdownMenuItem<String?>(
                               value: section,
                               child: Text(section, overflow: TextOverflow.ellipsis),
                             ))],
                             onChanged: (value) {
                               setState(() {
                                 _sectionNameController.text = value ?? '';
                               });
                             },
                           ),
                         ],
                       ),
                     ),
                   );
                 }
               ),
               const SizedBox(height: 16),
            ],

            // Date Range
            if (_selectedReportType == 'Transactions' || _selectedReportType == 'Period Abstract' || _selectedReportType == 'Income Tax Report') ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Date Range (Optional)', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      ListTile(
                        title: Text(_startDate != null && _endDate != null
                            ? '${dateFormat.format(_startDate!)} - ${dateFormat.format(_endDate!)}'
                            : 'All Time'),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: _selectDateRange,
                        tileColor: Colors.grey.shade100,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      if (_startDate != null)
                        TextButton(
                          onPressed: () => setState(() {
                            _startDate = null;
                            _endDate = null;
                          }),
                          child: const Text('Clear Date Range'),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Project Selection
            if (_selectedReportType == 'BOQ Analysis' || _selectedReportType == 'Detailed Project Report') ...[
              Consumer<ProjectProvider>(
                builder: (context, provider, child) {
                  // For BOQ Analysis, filter for those having it. For Detailed, show all.
                  final projectsToShow = _selectedReportType == 'BOQ Analysis' 
                      ? provider.allProjects.where((p) => p.boqAnalysis != null).toList()
                      : provider.allProjects;
                  
                  if (projectsToShow.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text("No applicable projects found.", style: TextStyle(color: Colors.orange)),
                      ),
                    );
                  }

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Select Project', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _selectedProjectId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.work_outline),
                            ),
                            hint: const Text("Choose a project"),
                            items: projectsToShow.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name, overflow: TextOverflow.ellipsis))).toList(),
                            onChanged: (value) => setState(() => _selectedProjectId = value),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              ),
              const SizedBox(height: 16),
            ],

            // Generate Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('GENERATE PDF REPORT'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _generateReport,
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportDescription extends StatelessWidget {
  final String title;
  final String description;

  const _ReportDescription({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(description, style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportNavCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ReportNavCard({required this.title, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
