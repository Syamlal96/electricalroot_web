import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart'; // Added
import '../../logic/dashboard_provider.dart';
import '../../logic/project_provider.dart'; // Added
import '../../config/app_theme.dart';
import '../widgets/main_drawer.dart';
import 'projects/project_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _showNotifications(BuildContext context, ProjectProvider projectProvider) {
    final pendingCerts = projectProvider.pendingCertificateProjects;
    final pendingKseb = projectProvider.pendingKsebNotificationProjects;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Pending Notifications"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (pendingCerts.isNotEmpty) ...[
                const Text("Completion Certificates Pending:", style: TextStyle(fontWeight: FontWeight.bold)),
                ...pendingCerts.map((p) => ListTile(
                  dense: true,
                  title: Text(p.name),
                  subtitle: Text("${p.daysPending} days pending"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProjectDetailScreen(project: p),
                      ),
                    );
                  },
                )),
                const Divider(),
              ],
              if (pendingKseb.isNotEmpty) ...[
                const Text("KSEB Notifications Pending:", style: TextStyle(fontWeight: FontWeight.bold)),
                ...pendingKseb.map((p) => ListTile(
                  dense: true,
                  title: Text(p.name),
                  subtitle: Text("${p.wiringWorkDetails?.daysPendingNotification ?? 0} days pending"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProjectDetailScreen(project: p),
                      ),
                    );
                  },
                )),
              ],
              if (pendingCerts.isEmpty && pendingKseb.isEmpty)
                const Text("No pending notifications"),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CLOSE"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DashboardProvider>(context);
    final currencyFormat = NumberFormat.compactCurrency(symbol: '₹', locale: 'en_IN');
    final fullCurrencyFormat = NumberFormat.currency(symbol: '₹', locale: 'en_IN');

    return Scaffold(
      drawer: const MainDrawer(),
      appBar: AppBar(
        title: const Text('ELECTRICALROOT'),
        centerTitle: true,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const CircleAvatar(
                backgroundColor: AppTheme.primaryColor,
                child: Icon(Icons.person, color: Colors.white, size: 20),
              ),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          }
        ),
        actions: [
            Consumer<ProjectProvider>(
              builder: (context, projectProvider, _) {
                final pendingCount = projectProvider.pendingCertificateProjects.length + 
                                    projectProvider.pendingKsebNotificationProjects.length;
                return Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications),
                      onPressed: () => _showNotifications(context, projectProvider),
                    ),
                    if (pendingCount > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$pendingCount',
                            style: const TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Dashboard",
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 24),

          // Summary Cards
          Consumer<ProjectProvider>(
            builder: (context, projectProvider, _) {
              return Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Ongoing Projects',
                      value: '${projectProvider.ongoingProjects.length}',
                      subtitle: "Projects",
                      icon: Icons.work,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Completed',
                      value: '${projectProvider.completedProjects.length}',
                      subtitle: "Projects",
                      icon: Icons.check_circle,
                      color: Colors.green,
                    ),
                  ),
                ],
              );
            },
          ),  
          const SizedBox(height: 24),

            // This Month Section
            _SectionHeader(title: "This Month"),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _FinancialCard(
                    title: "Income",
                    amount: fullCurrencyFormat.format(provider.monthIncome),
                    icon: Icons.arrow_downward,
                    color: Colors.green,
                    isExpense: false,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _FinancialCard(
                    title: "Expense",
                    amount: fullCurrencyFormat.format(provider.monthExpense),
                    icon: Icons.arrow_upward,
                    color: Colors.red,
                    isExpense: true,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),

            // Financial Year Section
            _SectionHeader(title: "Financial Year"),
             const SizedBox(height: 12),
             Card(
               elevation: 0,
               color: Colors.white,
               shape: RoundedRectangleBorder(
                 side: BorderSide(color: Colors.grey.shade200),
                 borderRadius: BorderRadius.circular(16)
               ),
               child: Padding(
                 padding: const EdgeInsets.all(20.0),
                 child: Column(
                   children: [
                     _FinancialRow(
                       label: "Total Income",
                       amount: fullCurrencyFormat.format(provider.yearIncome),
                       color: Colors.green.shade700,
                     ),
                     const Divider(height: 32),
                     _FinancialRow(
                       label: "Total Expense",
                       amount: fullCurrencyFormat.format(provider.yearExpense),
                       color: Colors.red.shade700,
                     ),
                     const Divider(height: 32),
                     _FinancialRow(
                       label: "Net Profit / Loss",
                       amount: fullCurrencyFormat.format(provider.yearProfitLoss),
                       color: provider.yearProfitLoss >= 0 ? AppTheme.primaryColor : AppTheme.errorColor,
                       isBold: true,
                       isLarge: true,
                     ),
                   ],
                 ),
               ),
             )

          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.05),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 24),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          Text(
            "$title $subtitle",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}


class _FinancialCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final Color color;
  final bool isExpense;

  const _FinancialCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    required this.isExpense,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isExpense ? Colors.red.shade50 : Colors.green.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            amount,
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400)
      ],
    );
  }
}

class _FinancialRow extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;
  final bool isBold;
  final bool isLarge;

  const _FinancialRow({
    required this.label,
    required this.amount,
    required this.color,
    this.isBold = false,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: isLarge ? 18 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: AppTheme.textSecondary,
          ),
        ),
        Text(
          amount,
          style: GoogleFonts.outfit(
            fontSize: isLarge ? 24 : 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
