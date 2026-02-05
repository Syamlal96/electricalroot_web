import 'package:flutter/material.dart';
import '../../utils/financial_year_helper.dart';

class FYSelectorWidget extends StatelessWidget {
  final String? selectedFY;
  final Function(String?) onChanged;
  final bool showAllOption;

  const FYSelectorWidget({
    super.key,
    required this.selectedFY,
    required this.onChanged,
    this.showAllOption = true,
  });

  @override
  Widget build(BuildContext context) {
    final fys = FinancialYearHelper.getAllFYs();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Financial Year',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              value: selectedFY,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_month),
                hintText: 'Select Financial Year',
              ),
              items: [
                if (showAllOption)
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All Years'),
                  ),
                ...fys.map((fy) => DropdownMenuItem<String>(
                      value: fy,
                      child: Text(FinancialYearHelper.getFYDisplayName(fy)),
                    )),
              ],
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
