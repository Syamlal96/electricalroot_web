import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/project_model.dart';
import '../../../logic/project_provider.dart';
import '../../../services/pdf_service.dart';
import 'package:google_fonts/google_fonts.dart';

class SubContractDetailScreen extends StatelessWidget {
  final ProjectModel project;
  const SubContractDetailScreen({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final subDetails = project.subContractDetails;
    if (subDetails == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Sub-Contract Details")),
        body: const Center(child: Text("Not a Sub-Contract project")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(project.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DetailCard(
            title: "Contract Information",
            children: [
              _InfoRow(label: "Unique Work ID", value: subDetails.uniqueWorkId),
              _InfoRow(label: "Main Contractor", value: subDetails.mainContractorName),
              const Divider(),
              _InfoRow(label: "Original Amount", value: "₹ ${subDetails.originalAmount.toStringAsFixed(2)}"),
              _InfoRow(label: "Our Amount", value: "₹ ${subDetails.ourAmount.toStringAsFixed(2)}", isBold: true),
              _InfoRow(label: "Discount", value: "${subDetails.discountPercentage.toStringAsFixed(2)}%", isBold: true),
            ],
          ),
          const SizedBox(height: 16),
          _DetailCard(
            title: "Progress Summary",
            children: [
              _InfoRow(label: "Completed Amount", value: "₹ ${subDetails.totalCompleted.toStringAsFixed(2)}"),
              _InfoRow(label: "Balance Amount", value: "₹ ${subDetails.balanceAmount.toStringAsFixed(2)}", isBold: true),
              _InfoRow(label: "Overall Progress", value: "${subDetails.overallProgress.toStringAsFixed(1)}%", isBold: true),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: subDetails.overallProgress / 100,
                backgroundColor: Colors.grey.shade200,
                color: Colors.green,
                minHeight: 8,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text("Actions", style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.receipt_long),
            label: const Text("GENERATE INVOICE"),
            onPressed: () => PdfService.generateSubContractInvoice(project),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.description),
            label: const Text("GENERATE EXPERIENCE LETTER REQUEST"),
            onPressed: () => PdfService.generateExperienceLetterRequest(project),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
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
