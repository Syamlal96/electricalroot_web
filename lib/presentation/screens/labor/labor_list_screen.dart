import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/app_theme.dart';
import '../../../logic/labor_provider.dart';
import '../../../data/models/labor_model.dart';
import 'add_edit_labor_screen.dart';
import 'labor_detail_screen.dart';

class LaborListScreen extends StatefulWidget {
  const LaborListScreen({super.key});

  @override
  State<LaborListScreen> createState() => _LaborListScreenState();
}

class _LaborListScreenState extends State<LaborListScreen> {
  String _searchQuery = '';
  LaborCategory? _filterCategory;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Labor Management'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddEditLaborScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by name...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        isSelected: _filterCategory == null,
                        onTap: () {
                          setState(() {
                            _filterCategory = null;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Labor',
                        isSelected: _filterCategory == LaborCategory.labor,
                        onTap: () {
                          setState(() {
                            _filterCategory = LaborCategory.labor;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Supervisor',
                        isSelected: _filterCategory == LaborCategory.supervisor,
                        onTap: () {
                          setState(() {
                            _filterCategory = LaborCategory.supervisor;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Skilled Worker',
                        isSelected: _filterCategory == LaborCategory.skilledWorker,
                        onTap: () {
                          setState(() {
                            _filterCategory = LaborCategory.skilledWorker;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Helper',
                        isSelected: _filterCategory == LaborCategory.helper,
                        onTap: () {
                          setState(() {
                            _filterCategory = LaborCategory.helper;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Labor List
          Expanded(
            child: Consumer<LaborProvider>(
              builder: (context, provider, _) {
                var laborers = provider.activeLaborers;

                // Apply search filter
                if (_searchQuery.isNotEmpty) {
                  laborers = laborers
                      .where((l) => l.name.toLowerCase().contains(_searchQuery))
                      .toList();
                }

                // Apply category filter
                if (_filterCategory != null) {
                  laborers = laborers
                      .where((l) => l.category == _filterCategory)
                      .toList();
                }

                if (laborers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          'No labor records found',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddEditLaborScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Labor'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: laborers.length,
                  itemBuilder: (context, index) {
                    final labor = laborers[index];
                    return _LaborCard(labor: labor);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _LaborCard extends StatelessWidget {
  final LaborModel labor;

  const _LaborCard({required this.labor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LaborDetailScreen(labor: labor),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 28,
                backgroundColor: _getCategoryColor(labor.category).withOpacity(0.2),
                child: Icon(
                  _getCategoryIcon(labor.category),
                  color: _getCategoryColor(labor.category),
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      labor.name,
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getCategoryColor(labor.category).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            labor.categoryName,
                            style: TextStyle(
                              color: _getCategoryColor(labor.category),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (labor.currentProjectName != null) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '📋 ${labor.currentProjectName}',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.currency_rupee, size: 16, color: Colors.green.shade700),
                        Text(
                          '${labor.dailyRate.toStringAsFixed(0)}/day',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                        if (labor.foodAllowance != null && labor.foodAllowance! > 0) ...[
                          const SizedBox(width: 12),
                          const Icon(Icons.restaurant, size: 14, color: Colors.orange),
                          const SizedBox(width: 4),
                          Text(
                            '₹${labor.foodAllowance!.toStringAsFixed(0)}',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                          ),
                        ],
                        if (labor.accommodationAllowance != null && labor.accommodationAllowance! > 0) ...[
                          const SizedBox(width: 12),
                          const Icon(Icons.home, size: 14, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text(
                            '₹${labor.accommodationAllowance!.toStringAsFixed(0)}',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Arrow
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(LaborCategory category) {
    switch (category) {
      case LaborCategory.labor:
        return Colors.blue;
      case LaborCategory.supervisor:
        return Colors.purple;
      case LaborCategory.skilledWorker:
        return Colors.orange;
      case LaborCategory.helper:
        return Colors.green;
    }
  }

  IconData _getCategoryIcon(LaborCategory category) {
    switch (category) {
      case LaborCategory.labor:
        return Icons.construction;
      case LaborCategory.supervisor:
        return Icons.engineering;
      case LaborCategory.skilledWorker:
        return Icons.build;
      case LaborCategory.helper:
        return Icons.handyman;
    }
  }
}
