import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../config/app_theme.dart';
import '../../../logic/boq_estimate_provider.dart';
import '../../../data/models/boq_analysis_model.dart';
import 'create_boq_estimate_screen.dart';
import 'package:electrical_root/services/pdf_service.dart';

class BOQEstimateListScreen extends StatelessWidget {
  const BOQEstimateListScreen({super.key});

  Future<void> _exportPDF(BuildContext context, BOQAnalysis estimate) async {
    try {
      final path = await PdfService.generateBOQEstimatePDF(estimate);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF saved: $path'),
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating PDF: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', locale: 'en_IN', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('BOQ Feasibility Analysis'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CreateBOQEstimateScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<BOQEstimateProvider>(
        builder: (context, provider, _) {
          final estimates = provider.allEstimates;

          if (estimates.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calculate_outlined, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'No BOQ estimates yet',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create estimates to analyze project profitability',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CreateBOQEstimateScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Create Estimate'),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Info Card
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue.shade700),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'These estimates are for feasibility analysis only. They won\'t affect your projects or balance sheet.',
                          style: TextStyle(color: Colors.blue.shade900, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Estimates List
              ...estimates.map((estimate) => _EstimateCard(
                estimate: estimate,
                currencyFormat: currencyFormat,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateBOQEstimateScreen(estimate: estimate),
                    ),
                  );
                },
                onExportPDF: () => _exportPDF(context, estimate),
                onDelete: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Estimate'),
                      content: Text('Delete "${estimate.workName}"?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: TextButton.styleFrom(foregroundColor: Colors.red),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true && context.mounted) {
                    await Provider.of<BOQEstimateProvider>(context, listen: false)
                        .deleteEstimate(estimate.id);
                  }
                },
              )),
            ],
          );
        },
      ),
    );
  }
}

class _EstimateCard extends StatelessWidget {
  final BOQAnalysis estimate;
  final NumberFormat currencyFormat;
  final VoidCallback onTap;
  final VoidCallback onExportPDF;
  final VoidCallback onDelete;

  const _EstimateCard({
    required this.estimate,
    required this.currencyFormat,
    required this.onTap,
    required this.onExportPDF,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isProfitable = estimate.projectedProfit > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      estimate.workName,
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
                    onPressed: onExportPDF,
                    tooltip: 'Export PDF',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: onDelete,
                  ),
                ],
              ),
              const Divider(height: 24),
              
              // Cost Breakdown
              _InfoRow('BOQ Value', currencyFormat.format(estimate.totalBOQValue), Colors.blue.shade700),
              const SizedBox(height: 8),
              _InfoRow('Total Cost', currencyFormat.format(estimate.totalWithAdditional), Colors.grey.shade700),
              const SizedBox(height: 12),
              
              // Profit/Loss
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isProfitable ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isProfitable ? Icons.trending_up : Icons.trending_down,
                              color: isProfitable ? Colors.green.shade700 : Colors.red.shade700,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Projected Profit',
                              style: TextStyle(
                                color: isProfitable ? Colors.green.shade900 : Colors.red.shade900,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          currencyFormat.format(estimate.projectedProfit),
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isProfitable ? Colors.green.shade700 : Colors.red.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${estimate.projectedProfitMargin.toStringAsFixed(1)}% margin',
                          style: TextStyle(
                            fontSize: 12,
                            color: isProfitable ? Colors.green.shade700 : Colors.red.shade700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InfoRow(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade600)),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
