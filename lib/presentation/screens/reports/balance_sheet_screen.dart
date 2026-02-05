import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../logic/project_provider.dart';
import '../../../logic/transaction_provider.dart';
import '../../../logic/asset_provider.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../config/app_theme.dart';

class BalanceSheetScreen extends StatelessWidget {
  const BalanceSheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Balance Sheet")),
      body: Consumer3<ProjectProvider, TransactionProvider, AssetProvider>(
        builder: (context, projectProvider, transactionProvider, assetProvider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAssetsSection(projectProvider, transactionProvider, assetProvider),
                const SizedBox(height: 24),
                _buildLiabilitiesSection(projectProvider, transactionProvider),
                const SizedBox(height: 24),
                _buildEquitySection(projectProvider, transactionProvider, assetProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAssetsSection(ProjectProvider projectProvider, TransactionProvider transactionProvider, AssetProvider assetProvider) {
    // 1. Fixed Assets (Equipment, Vehicles, etc.)
    final double fixedAssets = assetProvider.totalValue;

    // 2. Current Assets
    // Cash/Bank Balance
    final double totalIncome = transactionProvider.totalIncome;
    final double totalExpense = transactionProvider.totalExpense;
    final double cashBankBalance = totalIncome - totalExpense;

    // Accounts Receivable (Pending Project Payments)
    // For completed projects, use finalBillAmount if available, otherwise estimatedAmount
    double receivables = 0.0;
    for (var project in projectProvider.allProjects) {
        if(project.status != ProjectStatus.completed) {
             double received = transactionProvider.getProjectIncome(project.id);
             double pending = project.estimatedAmount - received;
             if(pending > 0) receivables += pending;
        } else {
             // For completed projects, use finalBillAmount if set
             double billAmount = project.finalBillAmount ?? project.estimatedAmount;
             double received = transactionProvider.getProjectIncome(project.id);
             double pending = billAmount - received;
             if(pending > 0) receivables += pending;
        }
    }

    final double totalAssets = fixedAssets + cashBankBalance + receivables;

    return _SectionCard(
      title: "ASSETS",
      color: Colors.green.shade700,
      total: totalAssets,
      children: [
        _RowItem(label: "Fixed Assets (Equipment, etc.)", value: fixedAssets),
        _RowItem(label: "Cash & Bank Balance", value: cashBankBalance),
        _RowItem(label: "Accounts Receivable (Pending Income)", value: receivables),
      ],
    );
  }

  Widget _buildLiabilitiesSection(ProjectProvider projectProvider, TransactionProvider transactionProvider) {
    // Accounts Payable (Pending Sub-Contractor Payments)
    // Logic: Sum of (SubContract Amount - Expense Paid for that Project?)
    // This is tricky because Expense isn't strictly linked to SubContract. 
    // Simplified Logic: We don't have explicit "Payable" tracking per invoice yet.
    // We can assume "Estimates" for now or just leave it simpler.
    // Let's deduce Payables: Sum of Sub-Contract values - Expenses tagged to that project (assuming all expenses are payments).
    
    double payables = 0.0;
    for (var project in projectProvider.allProjects) {
      if (project.ksebDetails?.isSubContracted == true) {
        double contractAmount = project.ksebDetails!.subContractAmount ?? 0;
        double paid = transactionProvider.getProjectExpense(project.id); // All project expenses assumed to be payments
        double pending = contractAmount - paid;
        if (pending > 0) payables += pending;
      }
    }

    final double totalLiabilities = payables; // Add Loans/Tax Payable later

    return _SectionCard(
      title: "LIABILITIES",
      color: Colors.red.shade700,
      total: totalLiabilities,
      children: [
        _RowItem(label: "Accounts Payable (Sub-Contractors)", value: payables),
        // Add Tax Payable here later
      ],
    );
  }

  Widget _buildEquitySection(ProjectProvider pp, TransactionProvider tp, AssetProvider ap) {
     // Re-calculate totals (or pass them, but clearer to re-calc for independence)
     double assets = ap.totalValue + (tp.totalIncome - tp.totalExpense); // + Receivables
     
     // Correct Equity = Assets - Liabilities
     // Here: Equity is essentially "Owner's Value"
     
     // Let's compute directly:
     // Assets:
    final double fixedAssets = ap.totalValue;
    final double cashBankBalance = tp.totalIncome - tp.totalExpense;
    double receivables = 0.0;
    for (var project in pp.allProjects) {
        if(project.status != ProjectStatus.completed) {
             double received = tp.getProjectIncome(project.id);
             double pending = project.estimatedAmount - received;
             if(pending > 0) receivables += pending;
        } else {
             // For completed projects, use finalBillAmount if set
             double billAmount = project.finalBillAmount ?? project.estimatedAmount;
             double received = tp.getProjectIncome(project.id);
             double pending = billAmount - received;
             if(pending > 0) receivables += pending;
        }
    }
    double totalAssets = fixedAssets + cashBankBalance + receivables;

    // Liabilities
    double payables = 0.0;
    for (var project in pp.allProjects) {
      if (project.ksebDetails?.isSubContracted == true) {
        double contractAmount = project.ksebDetails!.subContractAmount ?? 0;
        double paid = tp.getProjectExpense(project.id); 
        double pending = contractAmount - paid;
        if (pending > 0) payables += pending;
      }
    }
    double totalLiabilities = payables;

    double equity = totalAssets - totalLiabilities;

    return _SectionCard(
      title: "EQUITY (NET WORTH)",
      color: Colors.blue.shade700,
      total: equity,
      children: [
        _RowItem(label: "Total Assets", value: totalAssets, isBold: true),
        _RowItem(label: "Total Liabilities", value: -totalLiabilities, isBold: true), // Negative for display
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Color color;
  final double total;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.color, required this.total, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text("₹ ${total.toStringAsFixed(2)}", style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final String label;
  final double value;
  final bool isBold;

  const _RowItem({required this.label, required this.value, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal))),
          Text("₹ ${value.toStringAsFixed(2)}", style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
