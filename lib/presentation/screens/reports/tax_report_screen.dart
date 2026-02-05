import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../logic/transaction_provider.dart';
import '../../../data/models/transaction_model.dart';
import '../../../config/app_theme.dart';

class TaxReportScreen extends StatefulWidget {
  const TaxReportScreen({super.key});

  @override
  State<TaxReportScreen> createState() => _TaxReportScreenState();
}

class _TaxReportScreenState extends State<TaxReportScreen> {
  DateTimeRange? _dateRange;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("GST Tax Report")),
      body: Column(
        children: [
          _buildFilterHeader(),
          Expanded(
            child: Consumer<TransactionProvider>(
              builder: (context, provider, _) {
                final transactions = _dateRange == null 
                    ? provider.transactions 
                    : provider.transactions.where((t) => 
                        t.date.isAfter(_dateRange!.start.subtract(const Duration(days: 1))) && 
                        t.date.isBefore(_dateRange!.end.add(const Duration(days: 1)))
                      ).toList();

                // Calculate Totals
                double outputTax = 0; // Tax Collected (Income)
                double inputTax = 0; // Tax Paid (Expense)
                
                for (var t in transactions) {
                  if (t.isTaxable) {
                    double taxAmount = (t.cgst ?? 0) + (t.sgst ?? 0) + (t.igst ?? 0);
                    if (t.type == TransactionType.income) {
                      outputTax += taxAmount;
                    } else {
                      inputTax += taxAmount;
                    }
                  }
                }

                double netPayable = outputTax - inputTax;

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildSummaryCard(outputTax, inputTax, netPayable),
                    const SizedBox(height: 24),
                    const Text("Taxable Transactions", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 8),
                    ...transactions.where((t) => t.isTaxable).map((t) => _TaxTransactionTile(transaction: t)),
                    if (transactions.where((t) => t.isTaxable).isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: Text("No taxable transactions found")),
                      )
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today),
              label: Text(_dateRange == null 
                  ? "All Time" 
                  : "${DateFormat('dd/MM/yy').format(_dateRange!.start)} - ${DateFormat('dd/MM/yy').format(_dateRange!.end)}"),
              onPressed: () async {
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  initialDateRange: _dateRange,
                );
                if (picked != null) {
                  setState(() => _dateRange = picked);
                }
              },
            ),
          ),
          if (_dateRange != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () => setState(() => _dateRange = null),
            )
        ],
      ),
    );
  }

  Widget _buildSummaryCard(double output, double input, double net) {
    bool isPayable = net >= 0;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _SummaryItem(label: "Output Tax\n(Liability)", value: output, color: Colors.blue),
                Container(width: 1, height: 40, color: Colors.grey.shade300),
                _SummaryItem(label: "Input Tax\n(Credit)", value: input, color: Colors.green),
              ],
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(isPayable ? "Net GST Payable" : "Net Input Credit", 
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("₹ ${net.abs().toStringAsFixed(2)}", 
                    style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: isPayable ? Colors.red : Colors.green)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _SummaryItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text("₹ ${value.toStringAsFixed(2)}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}

class _TaxTransactionTile extends StatelessWidget {
  final Transaction transaction;
  const _TaxTransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    double totalTax = (transaction.cgst ?? 0) + (transaction.sgst ?? 0) + (transaction.igst ?? 0);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: transaction.type == TransactionType.income ? Colors.blue.shade100 : Colors.green.shade100,
          child: Icon(transaction.type == TransactionType.income ? Icons.arrow_downward : Icons.arrow_upward, 
              color: transaction.type == TransactionType.income ? Colors.blue : Colors.green),
        ),
        title: Text(transaction.description),
        subtitle: Text("${DateFormat('dd MMM').format(transaction.date)} • GST ${transaction.taxPercentage?.toStringAsFixed(0)}%"),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text("₹ ${transaction.amount.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
            Text("Tax: ₹ ${totalTax.toStringAsFixed(2)}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
