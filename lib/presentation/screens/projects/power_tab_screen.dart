import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../logic/project_provider.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/location_work_model.dart';
import '../../../config/app_theme.dart';

class PowerTabScreen extends StatefulWidget {
  const PowerTabScreen({super.key});

  @override
  State<PowerTabScreen> createState() => _PowerTabScreenState();
}

class _PowerTabScreenState extends State<PowerTabScreen> {
  ProjectModel? _selectedProject;
  final List<LocationWork> _locationWorks = [];
  
  final _locationController = TextEditingController();
  final _workDescriptionController = TextEditingController();

  @override
  void dispose() {
    _locationController.dispose();
    _workDescriptionController.dispose();
    super.dispose();
  }

  void _addLocationWork() {
    if (_locationController.text.isEmpty || _workDescriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() {
      _locationWorks.add(LocationWork(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        serialNumber: _locationWorks.length + 1,
        location: _locationController.text,
        workDescription: _workDescriptionController.text,
        date: DateTime.now(),
      ));
      _locationController.clear();
      _workDescriptionController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Power Tab - Field Work'),
        actions: [
          if (_locationWorks.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: () {
                // TODO: Generate PDF report
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PDF generation coming soon')),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Project Selection
          Consumer<ProjectProvider>(
            builder: (context, provider, _) {
              return Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: DropdownButtonFormField<ProjectModel>(
                    value: _selectedProject,
                    decoration: const InputDecoration(
                      labelText: 'Select Project',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.folder),
                    ),
                    items: provider.allProjects.map((project) {
                      return DropdownMenuItem(
                        value: project,
                        child: Text(project.name),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedProject = value),
                  ),
                ),
              );
            },
          ),

          if (_selectedProject != null) ...[
            // Add Location Work Form
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Add Field Work Entry', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _workDescriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Work Description',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('ADD ENTRY'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _addLocationWork,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Location Works Table
            Expanded(
              child: _locationWorks.isEmpty
                  ? const Center(child: Text('No entries yet. Add field work above.'))
                  : Card(
                      margin: const EdgeInsets.all(16),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('S.No', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Location', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Work Description', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                          rows: _locationWorks.map((work) {
                            return DataRow(cells: [
                              DataCell(Text('${work.serialNumber}')),
                              DataCell(Text(work.location)),
                              DataCell(Text(work.workDescription)),
                              DataCell(Text('${work.date.day}/${work.date.month}/${work.date.year}')),
                              DataCell(
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    setState(() => _locationWorks.remove(work));
                                  },
                                ),
                              ),
                            ]);
                          }).toList(),
                        ),
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
