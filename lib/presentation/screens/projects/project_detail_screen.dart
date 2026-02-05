import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../config/app_theme.dart';
import '../../../data/models/project_model.dart';
import '../../../logic/project_provider.dart';
import '../../../logic/transaction_provider.dart';
import '../../../services/pdf_service.dart';
import 'edit_contract_screen.dart';
import 'tabs/boq_tab.dart';
import 'tabs/field_details_tab.dart'; 
import 'tabs/photos_tab.dart';
import '../finance/add_transaction_screen.dart'; // Corrected Import
import '../../../data/models/transaction_model.dart'; // Added Import
import 'package:intl/intl.dart';
import 'boq_analysis_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  final ProjectModel project;
  const ProjectDetailScreen({super.key, required this.project});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  Future<void> _showPaymentVoucherDialog(BuildContext context, ProjectModel project) async {
    final payeeController = TextEditingController();
    final amountController = TextEditingController();
    final purposeController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Generate Payment Voucher"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: payeeController,
                      decoration: const InputDecoration(labelText: "Payee Name", hintText: "Sub-contractor or Vendor Name"),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: amountController,
                      decoration: const InputDecoration(labelText: "Amount", prefixText: "₹ "),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: purposeController,
                      decoration: const InputDecoration(labelText: "Purpose / Description"),
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      title: const Text("Date"),
                      subtitle: Text("${selectedDate.day}/${selectedDate.month}/${selectedDate.year}"),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() => selectedDate = picked);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                ElevatedButton(
                  onPressed: () async {
                     if (payeeController.text.isEmpty || amountController.text.isEmpty) return;
                     final amount = double.tryParse(amountController.text) ?? 0.0;
                     if (amount <= 0) return;
                     
                     Navigator.pop(context); // Close dialog
                     await PdfService.generatePaymentVoucher(
                       project, 
                       payeeController.text, 
                       amount, 
                       purposeController.text.isEmpty ? "Payment for ${project.name}" : purposeController.text, 
                       selectedDate
                     );
                  }, 
                  child: const Text("Generate PDF")
                ),
              ],
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to provider to get live updates for this project
    return Consumer<ProjectProvider>(
      builder: (context, provider, child) {
        // Find the latest version of the project, fallback to widget.project if not found (deleted?)
        final latestProject = provider.allProjects.firstWhere(
          (p) => p.id == widget.project.id, 
          orElse: () => widget.project
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(latestProject.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.analytics_outlined),
                tooltip: 'Cost Analysis',
                onPressed: () {
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => BOQAnalysisScreen(project: latestProject)
                    ));
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.print),
                tooltip: 'Generate Documents',
                onSelected: (value) async {
                  switch (value) {
                    case 'voucher':
                      _showPaymentVoucherDialog(context, latestProject);
                      break;
                    case 'completion':
                      await PdfService.generateCompletionRequest(latestProject);
                      break;
                    case 'declaration':
                      await PdfService.generateSelfDeclaration(latestProject);
                      break;
                    case 'detailed':
                      await PdfService.generateDetailedProjectReport(latestProject);
                      break;
                    case 'supply_invoice':
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Generating Invoice...")));
                      try {
                        await PdfService.generateProjectSupplyInvoice(latestProject);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
                      }
                      break;
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'voucher',
                    child: ListTile(leading: Icon(Icons.receipt), title: Text('Payment Voucher')),
                  ),
                  const PopupMenuItem<String>(
                    value: 'completion',
                    child: ListTile(leading: Icon(Icons.check_circle_outline), title: Text('Completion Request')),
                  ),
                  const PopupMenuItem<String>(
                    value: 'declaration',
                    child: ListTile(leading: Icon(Icons.verified), title: Text('Self Declaration')),
                  ),
                  const PopupMenuItem<String>(
                    value: 'detailed',
                    child: ListTile(leading: Icon(Icons.description), title: Text('Detailed Report')),
                  ),
                  if (latestProject.type == ProjectType.materialSupply)
                    const PopupMenuItem<String>(
                      value: 'supply_invoice',
                      child: ListTile(leading: Icon(Icons.receipt_long), title: Text('Material Invoice')),
                    ),
                ],
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: AppTheme.primaryColor,
              tabs: [
                const Tab(text: "Overview"),
                if (latestProject.type != ProjectType.materialSupply) ...[
                   Tab(text: "Contract Details"),
                   Tab(text: "Sub-Contract"),
                   Tab(text: "BOQ & Progress"),
                   Tab(text: "Polevar"),
                   Tab(text: "Photos"),
                ],
                if (latestProject.type == ProjectType.materialSupply) ...[
                   Tab(text: "Supply Items"),
                   Tab(text: "Financials"),
                ]
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _OverviewTab(project: latestProject, tabController: _tabController),
              if (latestProject.type != ProjectType.materialSupply) ...[
                  _ContractDetailsTab(project: latestProject),
                  _SubContractTab(project: latestProject),
                  BoqTab(project: latestProject),
                  FieldDetailsTab(project: latestProject),
                  PhotosTab(project: latestProject),
              ],
              if (latestProject.type == ProjectType.materialSupply) ...[
                  _MaterialSupplyTab(project: latestProject),
                  _MaterialFinancialsTab(project: latestProject),
              ],
            ],
          ),
        );
      }
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final ProjectModel project;
  final TabController tabController;
  const _OverviewTab({required this.project, required this.tabController});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _DetailCard(
          title: "Project Info",
          children: [
            _InfoRow(label: "Client / Section", value: project.clientName),
            _InfoRow(label: "Type", value: project.type.name),
            _InfoRow(label: "Status", value: project.status.name.toUpperCase(), isBold: true),
            if(project.status == ProjectStatus.workCompleted)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.orange.shade100,
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber, color: Colors.orange),
                      const SizedBox(width: 8),
                      Text("Pending for ${project.daysPending} Days", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                    ],
                  ),
                ),
              )
          ],
        ),
        const SizedBox(height: 16),
        Consumer<TransactionProvider>(
          builder: (context, transactionProvider, _) {
            final projectIncome = transactionProvider.getProjectIncome(project.id);
            final projectExpense = transactionProvider.getProjectExpense(project.id);
            final projectBalance = projectIncome - projectExpense;
            
            return _DetailCard(
              title: "Financials",
              children: [
                _InfoRow(label: "Estimated Amount", value: "₹ ${project.estimatedAmount.toStringAsFixed(2)}", isBold: true),
                const Divider(),
                _InfoRow(label: "Total Income", value: "₹ ${projectIncome.toStringAsFixed(2)}", isBold: false),
                _InfoRow(label: "Total Expense", value: "₹ ${projectExpense.toStringAsFixed(2)}", isBold: false),
                _InfoRow(
                  label: "Balance", 
                  value: "₹ ${projectBalance.toStringAsFixed(2)}", 
                  isBold: true,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        // Add Income Button (Visible even for completed projects)
        if (project.status != ProjectStatus.completed || (project.finalBillAmount != null && project.finalBillAmount! > 0)) // Show always or check balance? Let's show always to allow adjustments.
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_card),
              label: const Text("ADD PROJECT INCOME"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
              onPressed: () {
                 Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen(
                   initialType: TransactionType.income,
                   initialProject: project,
                   initialCategory: "Project Payment",
                   initialDescription: "Payment for ${project.name}",
                 )));
              },
            ),
          ),
        if(project.ksebDetails != null && project.ksebDetails!.boqItems.isNotEmpty) ...[
          const SizedBox(height: 16),
          _DetailCard(
            title: "Overall Progress",
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total Completion", style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      "${_calculateOverallProgress(project.ksebDetails!.boqItems).toStringAsFixed(1)}%",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.green),
                    ),
                  ],
                ),
              ),
              LinearProgressIndicator(
                value: _calculateOverallProgress(project.ksebDetails!.boqItems) / 100,
                backgroundColor: Colors.grey.shade200,
                color: Colors.green,
                minHeight: 8,
              ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        Text("Actions", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        
        if (project.status == ProjectStatus.ongoing)
          ElevatedButton.icon(
            icon: const Icon(Icons.assignment_turned_in),
            label: const Text("ENTER POLEVAR DETAILS & COMPLETE"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
            onPressed: () {
               // Switch to Field Details Tab (Index 4)
               tabController.animateTo(4);
            },
          ),
          
        if (project.status == ProjectStatus.workCompleted) ...[
          ElevatedButton.icon(
            icon: const Icon(Icons.print),
            label: const Text("PRINT COMPLETION REQUEST"),
            onPressed: () => PdfService.generateCompletionRequest(project),
          ),
          const SizedBox(height: 8),
          
           ElevatedButton.icon(
            icon: const Icon(Icons.print),
            label: const Text("PRINT POLEVAR (FIELD DETAILS)"),
            onPressed: () async {
              if (project.fieldDetails == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Polevar details are missing! Please go to the Polevar tab and click Save.'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 4),
                  ),
                );
                // Optional: Navigate them there?
                // tabController.animateTo(4); 
                return;
              }
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Generating PDF...')),
              );
              
              try {
                await PdfService.generateFieldDetailsReport(project);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error generating PDF: $e'), backgroundColor: Colors.red),
                );
              }
            },
          ),
          const SizedBox(height: 8),

          ElevatedButton.icon(
            icon: const Icon(Icons.verified),
            label: const Text("MARK CERTIFICATE RECEIVED"),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white),
            onPressed: () {
              if (project.fieldDetails?.isCompleted != true) {
                 showDialog(
                   context: context,
                   builder: (ctx) => AlertDialog(
                     title: const Text("Action Required"),
                     content: const Text("Field Details not marked as completed. Please go to Field Details tab and complete it."),
                     actions: [
                       TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
                       TextButton(
                         child: const Text("GO TO DETAILS"), 
                         onPressed: () {
                           Navigator.pop(ctx);
                           tabController.animateTo(4);
                         }
                       ),
                     ],
                   )
                 );
                 return;
              }

              // Ask for Final Bill Amount
              final amountController = TextEditingController(text: project.estimatedAmount.toStringAsFixed(0));
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Finalize Project"),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("Please enter the ACTUAL Final Bill Amount received/approved associated with the Completion Certificate."),
                      const SizedBox(height: 10),
                      TextField(
                        controller: amountController,
                        decoration: const InputDecoration(
                          labelText: "Actual Bill Amount",
                          prefixText: "₹ ",
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
                    ElevatedButton(
                      child: const Text("COMPLETE PROJECT"),
                      onPressed: () {
                         final amt = double.tryParse(amountController.text);
                         if (amt != null && amt > 0) {
                           Provider.of<ProjectProvider>(context, listen: false)
                               .updateProject(project.copyWith(
                                  status: ProjectStatus.completed,
                                  finalBillAmount: amt
                               ));
                           Navigator.pop(ctx);
                         } else {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid Amount")));
                         }
                      },
                    ),
                  ],
                )
              );
            },
          ),
        ],

        const SizedBox(height: 16),

        OutlinedButton.icon(
          icon: const Icon(Icons.description),
          label: const Text("PRINT SELF DECLARATION"),
          onPressed: () => PdfService.generateSelfDeclaration(project),
        ),
      ],
    );
  }

  double _calculateOverallProgress(List<BOQItem> items) {
    if (items.isEmpty) return 0.0;
    double totalQty = 0;
    double completedQty = 0;
    for (var item in items) {
      totalQty += item.quantity;
      completedQty += item.completedQuantity;
    }
    return totalQty > 0 ? (completedQty / totalQty) * 100 : 0.0;
  }
}

class _SubContractTab extends StatelessWidget {
  final ProjectModel project;
  const _SubContractTab({required this.project});

  @override
  Widget build(BuildContext context) {
    if (project.ksebDetails == null) {
      return const Center(child: Text("Not a KSEB Project"));
    }
    final kseb = project.ksebDetails!;
    
    if (!kseb.isSubContracted) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.handshake_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text("This work is not sub-contracted", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    // Calculate profit
    final contractAmount = kseb.subContractAmount ?? 0;
    final totalAmount = project.estimatedAmount;
    final profit = totalAmount - contractAmount;
    final profitPercentage = totalAmount > 0 ? (profit / totalAmount) * 100 : 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Consumer<TransactionProvider>(
          builder: (context, txProvider, _) {
            // Calculate total paid to sub-contractor
            // Heuristic: Expenses for this project with category 'Sub-Contract'
            final totalPaid = txProvider.transactions
                .where((t) => t.projectId == project.id && t.type == TransactionType.expense && t.category == 'Sub-Contract')
                .fold(0.0, (sum, t) => sum + t.amount);
            
            final balance = contractAmount - totalPaid;

            return Column(
              children: [
                _DetailCard(
                  title: "Payment Status",
                  children: [
                     _InfoRow(label: "Contract Amount", value: "₹ ${contractAmount.toStringAsFixed(2)}", isBold: true),
                     _InfoRow(label: "Total Paid", value: "₹ ${totalPaid.toStringAsFixed(2)}", isBold: true),
                     const Divider(),
                     _InfoRow(
                       label: "Balance Pending", 
                       value: "₹ ${balance.toStringAsFixed(2)}", 
                       isBold: true,
                     ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            );
          }
        ),

        _DetailCard(
          title: "Sub-Contractor Information",
          children: [
            _InfoRow(label: "Name", value: kseb.subContractorName ?? "N/A"),
            _InfoRow(label: "Work Order ID", value: kseb.subOrderNumber ?? "N/A"),
          ],
        ),
        const SizedBox(height: 16),
        _DetailCard(
          title: "Profit Analysis",
          children: [
            _InfoRow(label: "Total Project Amount", value: "₹ ${totalAmount.toStringAsFixed(2)}"),
            _InfoRow(label: "Sub-Contract Amount", value: "₹ ${contractAmount.toStringAsFixed(2)}"),
            const Divider(),
            _InfoRow(label: "Profit", value: "₹ ${profit.toStringAsFixed(2)}", isBold: true),
            _InfoRow(label: "Profit %", value: "${profitPercentage.toStringAsFixed(2)}%", isBold: true),
          ],
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          icon: const Icon(Icons.payment),
          label: const Text("RECORD PAYMENT TO SUB-CONTRACTOR"),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen(
              initialType: TransactionType.expense,
              initialProject: project,
              initialCategory: "Sub-Contract",
              initialDescription: "Payment to ${kseb.subContractorName}",
            )));
          },
        ),
      ],
    );
  }
}

class _ContractDetailsTab extends StatelessWidget {
  final ProjectModel project;
  const _ContractDetailsTab({required this.project});

  @override
  Widget build(BuildContext context) {
     if (project.ksebDetails == null) {
       return const Center(child: Text("Not a KSEB Project"));
     }
     final kseb = project.ksebDetails!;
     
     return ListView(
       padding: const EdgeInsets.all(16),
       children: [
         _DetailCard(
           title: project.type == ProjectType.subContractTaken ? "Contract Info" : "Agreement Info",
           children: [
             _InfoRow(
               label: project.type == ProjectType.subContractTaken ? "Main Contractor" : "Electrical Section", 
               value: project.clientName, 
               isBold: true
             ),
             _InfoRow(label: "Unique Work ID", value: kseb.uniqueId),
             if (project.type != ProjectType.subContractTaken)
               _InfoRow(label: "Work Code", value: kseb.workCode),
             
             _InfoRow(
               label: project.type == ProjectType.subContractTaken ? "Work Order No" : "Agreement No", 
               value: kseb.agreementNumber ?? "N/A"
             ),
             
             if(kseb.isTender) 
               _InfoRow(
                 label: project.type == ProjectType.subContractTaken ? "Tender/Quote No" : "Tender No", 
                 value: kseb.number ?? "N/A"
               ),
             if(!kseb.isTender) 
               _InfoRow(label: "Quotation No", value: kseb.number ?? "N/A"),
           ],
         ),
         const SizedBox(height: 16),
         if(kseb.isSubContracted) _DetailCard(
           title: "Sub-Contract Details",
           children: [
             _InfoRow(label: "Sub-Contractor", value: kseb.subContractorName ?? "N/A"),
             _InfoRow(label: "Contract Amount", value: "₹ ${kseb.subContractAmount ?? 0}"),
             _InfoRow(label: "Order Number", value: kseb.subOrderNumber ?? "N/A"),
             ],
           ),
           const SizedBox(height: 16),
           ElevatedButton(
             onPressed: (){
               Navigator.push(context, MaterialPageRoute(builder: (_) => EditContractScreen(project: project)));
             }, 
             child: const Text("EDIT CONTRACT DETAILS")
           )
         ],
       );
    } 
  }
 
  class _DetailCard extends StatelessWidget {
    // ... (rest of the file as before, I'm just editing the targeted tabs)

  final String title;
  final List<Widget> children;
  const _DetailCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _MaterialSupplyTab extends StatelessWidget {
  final ProjectModel project;
  const _MaterialSupplyTab({required this.project});

  @override
  Widget build(BuildContext context) {
    // Re-use BoqTab essentially but pass customized items? 
    // Actually BoqTab is coupled to ksebDetails.
    // Let's modify BoqTab to handle Generic Items or duplicated logic if BoqTab is too rigid.
    // Given BoqTab checks ksebDetails, let's just make a simple list view here or reuse BoqTab if we can inject items.
    // ProjectModel now has materialSupplyDetails.
    
    final details = project.materialSupplyDetails;
    if (details == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.orange),
            const SizedBox(height: 16),
            const Text("Supply Details Missing", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.0, vertical: 8.0),
              child: Text("This project is missing required supply data. Click below to initialize.", textAlign: TextAlign.center),
            ),
            ElevatedButton(
              onPressed: () {
                 final newDetails = MaterialSupplyDetails(
                   uniqueWorkId: "MS-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}", // Generate temp ID or ask user? Temp is fine.
                 );
                 Provider.of<ProjectProvider>(context, listen: false).updateProject(
                   project.copyWith(materialSupplyDetails: newDetails)
                 );
              }, 
              child: const Text("INITIALIZE DATA")
            )
          ],
        )
      );
    }

    return Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text("Add Supply Item"),
          onPressed: () => _showAddSupplyItemDialog(context),
        ),
        body: details.supplyItems.isEmpty 
          ? const Center(child: Text("No Items Added. Add items you are supplying."))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: details.supplyItems.length,
              itemBuilder: (context, index) {
                final item = details.supplyItems[index];
                return Card(
                  child: ListTile(
                    title: Text(item.description, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("${item.quantity} units x ₹${item.rate} = ₹${item.totalAmount}"),
                    trailing: Text("₹${item.totalAmount}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                );
              },
          ),
    );
  }

  void _showAddSupplyItemDialog(BuildContext context) {
      final descCtrl = TextEditingController();
      final qtyCtrl = TextEditingController();
      final rateCtrl = TextEditingController();

      showDialog(context: context, builder: (ctx) => AlertDialog(
        title: const Text("Add Supply Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: "Description")),
            TextField(controller: qtyCtrl, decoration: const InputDecoration(labelText: "Quantity"), keyboardType: TextInputType.number),
            TextField(controller: rateCtrl, decoration: const InputDecoration(labelText: "Rate per Unit"), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(onPressed: () {
            final newItem = BOQItem(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              description: descCtrl.text,
              quantity: double.tryParse(qtyCtrl.text) ?? 0,
              rate: double.tryParse(rateCtrl.text) ?? 0,
            );
            
            // We need a provider method to add supply item
            // Provider.of<ProjectProvider>(context, listen: false).addSupplyItem(project.id, newItem);
            // Since we haven't implemented that yet, we'll notify user or implement generic updateProject
            
            final updatedDetails = MaterialSupplyDetails(
               uniqueWorkId: project.materialSupplyDetails?.uniqueWorkId ?? '',
               supplyItems: [...?project.materialSupplyDetails?.supplyItems, newItem],
               vehicleNumber: project.materialSupplyDetails?.vehicleNumber,
               deliveryLocation: project.materialSupplyDetails?.deliveryLocation,
               paymentReceived: project.materialSupplyDetails?.paymentReceived ?? 0,
            );
            
            Provider.of<ProjectProvider>(context, listen: false).updateProject(
               project.copyWith(materialSupplyDetails: updatedDetails)
            );

            Navigator.pop(ctx);
          }, child: const Text("ADD")),
        ],
      ));
  }
}

class _MaterialFinancialsTab extends StatelessWidget {
  final ProjectModel project;
  const _MaterialFinancialsTab({required this.project});

  @override
  Widget build(BuildContext context) {
     final details = project.materialSupplyDetails;
     if (details == null) return const Center(child: Text("Data Missing. Please initialize in Supply Items tab."));
     
     final totalValue = details.totalSupplyValue;
     
     return Consumer<TransactionProvider>(
       builder: (context, txProvider, _) {
          final paymentsReceived = txProvider.transactions
             .where((t) => t.projectId == project.id && t.type == TransactionType.income)
             .fold(0.0, (sum, t) => sum + t.amount);
          
          final balance = totalValue - paymentsReceived;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
               _DetailCard(
                 title: "Financial Overview",
                 children: [
                   _InfoRow(label: "Total Supply Value", value: "₹ ${totalValue.toStringAsFixed(2)}", isBold: true),
                   _InfoRow(label: "Payments Received", value: "₹ ${paymentsReceived.toStringAsFixed(2)}", isBold: true),
                   const Divider(),
                   _InfoRow(label: "Balance Pending", value: "₹ ${balance.toStringAsFixed(2)}", isBold: true),
                 ],
               ),
               const SizedBox(height: 24),
               ElevatedButton.icon(
                 icon: const Icon(Icons.add_card),
                 label: const Text("RECORD PAYMENT RECEIVED"),
                 style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                 onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen(
                      initialType: TransactionType.income,
                      initialProject: project,
                      initialCategory: "Payment Received",
                      initialDescription: "Payment for materials supplied",
                    )));
                 },
               ),
            ],
          );
       }
     );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  const _InfoRow({required this.label, required this.value, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
