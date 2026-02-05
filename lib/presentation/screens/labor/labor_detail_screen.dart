import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../config/app_theme.dart';
import '../../../data/models/labor_model.dart';
import '../../../data/models/labor_bonus_model.dart';
import '../../../logic/labor_provider.dart';
import '../../../logic/transaction_provider.dart';
import '../../../data/models/transaction_model.dart';
import '../../../logic/project_provider.dart';
import 'package:printing/printing.dart';
import '../../../services/pdf_service.dart';
import 'add_edit_labor_screen.dart';

class LaborDetailScreen extends StatefulWidget {
  final LaborModel labor;

  const LaborDetailScreen({super.key, required this.labor});

  @override
  State<LaborDetailScreen> createState() => _LaborDetailScreenState();
}

class _LaborDetailScreenState extends State<LaborDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _generateLaborReport() async {
    try {
      // Show Date Range Dialog
      final dateRange = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime.now(),
        initialDateRange: DateTimeRange(
          start: DateTime.now().subtract(const Duration(days: 30)),
          end: DateTime.now()
        ),
      );
      
      if (dateRange == null || !mounted) return;

      final provider = Provider.of<LaborProvider>(context, listen: false);
      final txProvider = Provider.of<TransactionProvider>(context, listen: false);
      
      // Get Data
      final attendance = provider.getAttendanceForLabor(widget.labor.id, dateRange.start, dateRange.end);
      final transactions = txProvider.transactions.where((t) => 
        (t.description.contains(widget.labor.name) || t.description.contains('to ${widget.labor.name}'))
      ).toList();
      
      // Generate PDF
      await PdfService.generateLaborStatement(widget.labor, attendance, transactions);
    } catch (e, stack) {
      debugPrint('Error generating report: $e\n$stack');
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error Generating Report'),
            content: SingleChildScrollView(
              child: SelectableText('Error: $e'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          )
        );
      }
    }
  }

  void _showAdvancePaymentDialog(BuildContext context, LaborModel labor) {
    final TextEditingController amountController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pay Advance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '₹',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(amountController.text);
              if (amount != null && amount > 0) {
                 Navigator.pop(context);
                 _processAdvancePayment(context, labor, amount);
              }
            },
            child: const Text('Pay'),
          ),
        ],
      ),
    );
  }

  void _processAdvancePayment(BuildContext context, LaborModel labor, double amount) async {
    // Date Selection
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Select Payment Date',
    );
    
    if (pickedDate == null || !mounted) return;

    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    await transactionProvider.addLaborAdvance(
      laborId: labor.id,
      laborName: labor.name,
      amount: amount,
      projectId: labor.currentProjectId,
      projectName: labor.currentProjectName,
      date: pickedDate,
    );

    if (mounted) {
       final tempTransaction = Transaction(
        id: "TEMP-${DateTime.now().millisecondsSinceEpoch}", 
        type: TransactionType.expense, 
        amount: amount, 
        description: 'Advance payment', 
        date: pickedDate,
        category: 'Labor Advance',
        projectName: labor.currentProjectName
      );

       showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Payment Successful'),
          content: Text('Advance of ₹${amount.toStringAsFixed(2)} recording successfully.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await PdfService.generateLaborPaymentVoucher(labor, tempTransaction);
                } catch (e) {
                  debugPrint('Error printing voucher: $e');
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to print voucher: $e'), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              icon: const Icon(Icons.print),
              label: const Text('Print Voucher'),
            )
          ],
        )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.labor.name),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _generateLaborReport,
            tooltip: 'Download Report',
          ),
          IconButton(
            icon: const Icon(Icons.payments),
            onPressed: () => _showAdvancePaymentDialog(context, widget.labor),
            tooltip: 'Record Advance Payment',
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditLaborScreen(labor: widget.labor),
                ),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Info', icon: Icon(Icons.info_outline, size: 20)),
            Tab(text: 'Attendance', icon: Icon(Icons.calendar_today, size: 20)),
            Tab(text: 'Salary', icon: Icon(Icons.currency_rupee, size: 20)),
            Tab(text: 'Bonus', icon: Icon(Icons.card_giftcard, size: 20)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _InfoTab(labor: widget.labor),
          _AttendanceTab(labor: widget.labor),
          _SalaryTab(labor: widget.labor),
          _BonusTab(labor: widget.labor),
        ],
      ),
    );
  }
}

// Info Tab
class _InfoTab extends StatelessWidget {
  final LaborModel labor;

  const _InfoTab({required this.labor});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _InfoCard(
          title: 'Personal Information',
          children: [
            _InfoRow('Name', labor.name),
            if (labor.phone != null) _InfoRow('Phone', labor.phone!),
            if (labor.address != null) _InfoRow('Address', labor.address!),
            _InfoRow('Category', labor.categoryName),
            _InfoRow('Join Date', DateFormat('dd MMM yyyy').format(labor.joinDate)),
            _InfoRow('Status', labor.isActive ? 'Active' : 'Inactive'),
          ],
        ),
        const SizedBox(height: 16),
        
        _InfoCard(
          title: 'Compensation',
          children: [
            _InfoRow('Daily Rate', '₹${labor.dailyRate.toStringAsFixed(0)}'),
            if (labor.foodAllowance != null && labor.foodAllowance! > 0)
              _InfoRow('Food Allowance', '₹${labor.foodAllowance!.toStringAsFixed(0)}/day'),
            if (labor.accommodationAllowance != null && labor.accommodationAllowance! > 0)
              _InfoRow('Accommodation', '₹${labor.accommodationAllowance!.toStringAsFixed(0)}/day'),
            _InfoRow('Provides Food', labor.providesFood ? 'Yes' : 'No'),
            _InfoRow('Provides Accommodation', labor.providesAccommodation ? 'Yes' : 'No'),
          ],
        ),
        const SizedBox(height: 16),
        
        _InfoCard(
          title: 'Project Assignment',
          children: [
            if (labor.currentProjectName != null)
              _InfoRow('Current Project', labor.currentProjectName!)
            else
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Not assigned to any project', style: TextStyle(color: Colors.grey)),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showAssignmentDialog(context, labor),
                icon: const Icon(Icons.edit),
                label: Text(labor.currentProjectId == null ? 'Assign Project' : 'Change Project'),
              ),
            ),
          ],
        ),
      ],
    );
  }





  void _showAssignmentDialog(BuildContext context, LaborModel labor) {
    showDialog(
      context: context,
      builder: (context) => _ProjectAssignmentDialog(labor: labor),
    );
  }
}

class _ProjectAssignmentDialog extends StatefulWidget {
  final LaborModel labor;

  const _ProjectAssignmentDialog({required this.labor});

  @override
  State<_ProjectAssignmentDialog> createState() => _ProjectAssignmentDialogState();
}

class _ProjectAssignmentDialogState extends State<_ProjectAssignmentDialog> {
  String? _selectedProjectId;
  String? _selectedProjectName;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedProjectId = widget.labor.currentProjectId;
    _selectedProjectName = widget.labor.currentProjectName;
  }

  @override
  Widget build(BuildContext context) {
    final projectProvider = Provider.of<ProjectProvider>(context, listen: false);
    final projects = projectProvider.ongoingProjects;

    return AlertDialog(
      title: const Text('Assign Project'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select a project to assign this worker to:'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedProjectId,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Project',
              ),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('No Assignment (Unassign)'),
                ),
                ...projects.map((p) => DropdownMenuItem(
                  value: p.id,
                  child: Text(
                    p.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                )),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedProjectId = value;
                  if (value != null) {
                    final project = projects.firstWhere((p) => p.id == value);
                    _selectedProjectName = project.name;
                  } else {
                    _selectedProjectName = null;
                  }
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : () async {
            setState(() => _isLoading = true);
            final laborProvider = Provider.of<LaborProvider>(context, listen: false);
            
            if (_selectedProjectId != null) {
              await laborProvider.assignToProject(
                widget.labor.id,
                _selectedProjectId!,
                _selectedProjectName!,
              );
            } else {
              await laborProvider.unassignFromProject(widget.labor.id);
            }
            
            if (mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(_selectedProjectId != null 
                    ? 'Assigned to $_selectedProjectName' 
                    : 'Unassigned from project')),
              );
            }
          },
          child: _isLoading 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save'),
        ),
      ],
    );
  }
}

// Attendance Tab
class _AttendanceTab extends StatefulWidget {
  final LaborModel labor;

  const _AttendanceTab({required this.labor});

  @override
  State<_AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<_AttendanceTab> {
  DateTime _selectedMonth = DateTime.now();

  void _markAttendance() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (date == null || !mounted) return;

    final attendanceValue = await showDialog<double>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Mark Attendance'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 1.0),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text('Full Day Present', style: TextStyle(fontSize: 16)),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 0.5),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text('Half Day Present', style: TextStyle(fontSize: 16)),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 0.0),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text('Absent', style: TextStyle(fontSize: 16, color: Colors.red)),
            ),
          ),
        ],
      ),
    );

    if (attendanceValue == null || !mounted) return;

    final provider = Provider.of<LaborProvider>(context, listen: false);
    await provider.markAttendance(
      widget.labor.id,
      date,
      attendanceValue,
      widget.labor.currentProjectId,
      widget.labor.currentProjectName,
    );

    if (mounted) {
      String status = attendanceValue == 1.0 ? "Full Day" : (attendanceValue == 0.5 ? "Half Day" : "Absent");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Marked as $status')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LaborProvider>(
      builder: (context, provider, _) {
        final startDate = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
        final endDate = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);
        final attendance = provider.getAttendanceForLabor(widget.labor.id, startDate, endDate);
        final totalDays = provider.getTotalAttendanceDays(widget.labor.id, startDate, endDate);

        return Column(
          children: [
            // Month Selector
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () {
                      setState(() {
                        _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
                      });
                    },
                  ),
                  Text(
                    DateFormat('MMMM yyyy').format(_selectedMonth),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () {
                      setState(() {
                        _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
                      });
                    },
                  ),
                ],
              ),
            ),

            // Mark Attendance Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _markAttendance,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Mark Today\'s Attendance'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),

            // Summary
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.blue.shade50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatItem('Days Present', totalDays.toStringAsFixed(1), Colors.green),
                  // Calculating absent days roughly, considering total days in month vs present.
                  // Note: This simple calculation assumes all non-present days are absent, which might not be true if not marked.
                  // But for summary it's acceptable.
                  _StatItem('Days Absent', (endDate.day - totalDays).toStringAsFixed(1), Colors.red),
                ],
              ),
            ),

            // Attendance List
            Expanded(
              child: attendance.isEmpty
                  ? const Center(child: Text('No attendance records for this month'))
                  : ListView.builder(
                      itemCount: attendance.length,
                      itemBuilder: (context, index) {
                        final record = attendance[index];
                        Color color;
                        IconData icon;
                        String statusText;

                        if (record.attendanceValue == 1.0) {
                          color = Colors.green;
                          icon = Icons.check;
                          statusText = "Present";
                        } else if (record.attendanceValue == 0.5) {
                          color = Colors.orange;
                          icon = Icons.hourglass_bottom;
                          statusText = "Half Day";
                        } else {
                          color = Colors.red;
                          icon = Icons.close;
                          statusText = "Absent";
                        }

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color.withOpacity(0.2),
                            child: Icon(icon, color: color),
                          ),
                          title: Text(DateFormat('dd MMM yyyy').format(record.date)),
                          subtitle: record.projectName != null 
                              ? Text('Project: ${record.projectName}')
                              : null,
                          trailing: Text(
                            statusText,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

// Salary Tab
class _SalaryTab extends StatefulWidget {
  final LaborModel labor;

  const _SalaryTab({required this.labor});

  @override
  State<_SalaryTab> createState() => _SalaryTabState();
}

class _SalaryTabState extends State<_SalaryTab> {
  DateTime _startDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _endDate = DateTime.now();

  void _showAdvanceDialog(BuildContext context) {
    final TextEditingController amountController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pay Advance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '₹',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text);
              if (amount != null && amount > 0) {
                 Navigator.pop(context);
                 _paySalary(context, amount, 'advance', 'Advance');
              }
            },
            child: const Text('Pay'),
          ),
        ],
      ),
    );
  }

  Future<void> _paySalary(BuildContext context, double amount, String type, String description) async {
    
    // Date Selection
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Select Payment Date',
    );
    
    if (pickedDate == null || !mounted) return;

    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    
    if (type == 'salary') {
      await transactionProvider.addLaborPayment(
        laborId: widget.labor.id,
        laborName: widget.labor.name,
        amount: amount,
        projectId: widget.labor.currentProjectId,
        projectName: widget.labor.currentProjectName,
        date: pickedDate,
      );
    } else if (type == 'advance') {
      await transactionProvider.addLaborAdvance(
        laborId: widget.labor.id,
        laborName: widget.labor.name,
        amount: amount,
        projectId: widget.labor.currentProjectId,
        projectName: widget.labor.currentProjectName,
        date: pickedDate,
      );
    } else if (type == 'food') {
      await transactionProvider.addFoodAllowance(
        laborId: widget.labor.id,
        laborName: widget.labor.name,
        amount: amount,
        projectId: widget.labor.currentProjectId,
        projectName: widget.labor.currentProjectName,
      );
    } else if (type == 'accommodation') {
      await transactionProvider.addAccommodationAllowance(
        laborId: widget.labor.id,
        laborName: widget.labor.name,
        amount: amount,
        projectId: widget.labor.currentProjectId,
        projectName: widget.labor.currentProjectName,
      );
    }

    if (context.mounted) {
      // Create a temporary transaction object to generate the voucher immediately
      // In a real app we might want to get the actual ID back from the provider, 
      // but for generating the receipt now, we can construct one with the known details.
      final tempTransaction = Transaction(
        id: "TEMP-${DateTime.now().millisecondsSinceEpoch}", 
        type: TransactionType.expense, 
        amount: amount, 
        description: description, 
        date: pickedDate,
        category: type == 'advance' ? 'Labor Advance' : (type == 'salary' ? 'Labor' : 'Allowance'),
        projectName: widget.labor.currentProjectName
      );

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Payment Successful'),
          content: Text('$description of ₹${amount.toStringAsFixed(2)} recording successfully.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await PdfService.generateLaborPaymentVoucher(widget.labor, tempTransaction);
                } catch (e) {
                  debugPrint('Error printing voucher: $e');
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to print voucher: $e'), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              icon: const Icon(Icons.print),
              label: const Text('Print Voucher'),
            )
          ],
        )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LaborProvider>(
      builder: (context, provider, _) {
        final daysPresent = provider.getTotalAttendanceDays(widget.labor.id, _startDate, _endDate);
        final salary = provider.calculateSalary(widget.labor.id, _startDate, _endDate);
        final allowances = provider.calculateAllowances(widget.labor.id, _startDate, _endDate);
        final totalCompensation = provider.getTotalCompensation(widget.labor.id, _startDate, _endDate);

        return Consumer<TransactionProvider>(
          builder: (context, txProvider, _) {
            final lifetimeEarnings = provider.getLifetimeEarnings(widget.labor.id);
            final lifetimePayments = txProvider.getLifetimePayments(widget.labor.name);
            final balanceDue = lifetimeEarnings - lifetimePayments;
            final isNegative = balanceDue > 0; // Positive means we owe them

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Total Balance Card
                Card(
                  elevation: 4,
                  color: isNegative ? Colors.orange.shade50 : Colors.green.shade50,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text('Total Balance Due', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(
                          '₹${balanceDue.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 24, 
                            fontWeight: FontWeight.bold,
                            color: isNegative ? Colors.orange.shade900 : Colors.green.shade900
                          ),
                        ),
                        Text(
                          isNegative ? 'To Pay' : 'Paid',
                          style: TextStyle(
                            fontSize: 12,
                            color: isNegative ? Colors.orange.shade900 : Colors.green.shade900
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Date Range Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Select Period', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _startDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                setState(() => _startDate = date);
                              }
                            },
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: Text(DateFormat('dd MMM').format(_startDate)),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text('to'),
                        ),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _endDate,
                                firstDate: _startDate,
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                setState(() => _endDate = date);
                              }
                            },
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: Text(DateFormat('dd MMM').format(_endDate)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Salary Breakdown
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Salary Breakdown', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const Divider(height: 24),
                    _SalaryRow('Days Present', daysPresent.toStringAsFixed(1)),
                    _SalaryRow('Daily Rate', '₹${widget.labor.dailyRate.toStringAsFixed(0)}'),
                    const Divider(),
                    _SalaryRow('Base Salary', '₹${salary.toStringAsFixed(2)}', isBold: true),
                    if (allowances['food']! > 0) ...[
                      const SizedBox(height: 8),
                      _SalaryRow('Food Allowance', '₹${allowances['food']!.toStringAsFixed(2)}'),
                      ElevatedButton(
                        onPressed: () => _paySalary(context, allowances['food']!, 'food', 'Food allowance'),
                        child: const Text('Pay Food Allowance'),
                      ),
                    ],
                    if (allowances['accommodation']! > 0) ...[
                      const SizedBox(height: 8),
                      _SalaryRow('Accommodation', '₹${allowances['accommodation']!.toStringAsFixed(2)}'),
                      ElevatedButton(
                        onPressed: () => _paySalary(context, allowances['accommodation']!, 'accommodation', 'Accommodation'),
                        child: const Text('Pay Accommodation'),
                      ),
                    ],
                    const Divider(),
                    _SalaryRow('Total Compensation', '₹${totalCompensation.toStringAsFixed(2)}', 
                        isBold: true, color: Colors.green.shade700),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: salary > 0 
                            ? () => _paySalary(context, salary, 'salary', 'Salary')
                            : null,
                        icon: const Icon(Icons.payment),
                        label: const Text('Pay Base Salary'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                          backgroundColor: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _showAdvanceDialog(context),
                        icon: const Icon(Icons.money),
                        label: const Text('Pay Advance'),
                         style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  },
);
  }
}

// Bonus Tab
class _BonusTab extends StatelessWidget {
  final LaborModel labor;

  const _BonusTab({required this.labor});

  void _addBonus(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _AddBonusDialog(labor: labor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LaborProvider>(
      builder: (context, provider, _) {
        final bonuses = provider.getBonusesForLabor(labor.id);

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _addBonus(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Bonus'),
                ),
              ),
            ),
            Expanded(
              child: bonuses.isEmpty
                  ? const Center(child: Text('No bonuses yet'))
                  : ListView.builder(
                      itemCount: bonuses.length,
                      itemBuilder: (context, index) {
                        final bonus = bonuses[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: bonus.status == BonusStatus.paid 
                                  ? Colors.green.shade100 
                                  : Colors.orange.shade100,
                              child: Icon(
                                bonus.status == BonusStatus.paid ? Icons.check : Icons.pending,
                                color: bonus.status == BonusStatus.paid ? Colors.green : Colors.orange,
                              ),
                            ),
                            title: Text('₹${bonus.amount.toStringAsFixed(0)}'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(bonus.reason),
                                Text(DateFormat('dd MMM yyyy').format(bonus.date), 
                                    style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                            trailing: bonus.status == BonusStatus.pending
                                ? ElevatedButton(
                                    onPressed: () async {
                                      final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
                                      await transactionProvider.addLaborBonus(
                                        laborId: labor.id,
                                        laborName: labor.name,
                                        amount: bonus.amount,
                                        reason: bonus.reason,
                                        projectId: bonus.projectId,
                                        projectName: bonus.projectName,
                                      );
                                      await provider.markBonusPaid(bonus.id);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Bonus paid')),
                                        );
                                      }
                                    },
                                    child: const Text('Pay'),
                                  )
                                : const Text('Paid', style: TextStyle(color: Colors.green)),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

// Helper Widgets
class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: TextStyle(color: Colors.grey.shade600)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(color: Colors.grey.shade600)),
      ],
    );
  }
}

class _SalaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? color;

  const _SalaryRow(this.label, this.value, {this.isBold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddBonusDialog extends StatefulWidget {
  final LaborModel labor;

  const _AddBonusDialog({required this.labor});

  @override
  State<_AddBonusDialog> createState() => _AddBonusDialogState();
}

class _AddBonusDialogState extends State<_AddBonusDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final bonus = LaborBonusModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      laborId: widget.labor.id,
      amount: double.parse(_amountController.text),
      reason: _reasonController.text.trim(),
      date: DateTime.now(),
      projectId: widget.labor.currentProjectId,
      projectName: widget.labor.currentProjectName,
    );

    final provider = Provider.of<LaborProvider>(context, listen: false);
    await provider.addBonus(bonus);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bonus added')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Bonus'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount *', prefixText: '₹ '),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || double.tryParse(v) == null ? 'Invalid amount' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _reasonController,
              decoration: const InputDecoration(labelText: 'Reason *'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
