import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/project_model.dart';
import '../../../../data/models/field_details_model.dart';
import '../../../../logic/project_provider.dart';
import '../../../../services/pdf_service.dart';

class FieldDetailsTab extends StatefulWidget {
  final ProjectModel project;
  const FieldDetailsTab({super.key, required this.project});

  @override
  State<FieldDetailsTab> createState() => _FieldDetailsTabState();
}

class _FieldDetailsTabState extends State<FieldDetailsTab> {
  final _summaryController = TextEditingController();
  final List<PoleItem> _poles = [];
  
  // Pole Form
  final _poleNoController = TextEditingController();
  final _poleLocController = TextEditingController();
  final _poleDescController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize with existing details if available
    _initializeData();
  }

  @override
  void didUpdateWidget(FieldDetailsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If project updates (e.g. status change), ensure we have latest data
    if (oldWidget.project != widget.project) {
        // Optional: decide if we want to re-populate or keep user edits?
        // Usually, if the user is editing, we don't want to overwrite unless it's a remote update.
        // For now, let's trust the local state unless it's empty.
    }
  }

  void _initializeData() {
    if (widget.project.fieldDetails != null) {
      _summaryController.text = widget.project.fieldDetails!.summary;
      if (_poles.isEmpty) {
          _poles.addAll(widget.project.fieldDetails!.poles);
          _poleNoController.text = (_poles.length + 1).toString();
      }
    } else {
      _poleNoController.text = "1";
    }
  }

  @override
  void dispose() {
    _summaryController.dispose();
    _poleNoController.dispose();
    _poleLocController.dispose();
    _poleDescController.dispose();
    super.dispose();
  }

  void _addPole() {
    if (_poleNoController.text.isEmpty) return;
    setState(() {
      _poles.add(PoleItem(
        poleNumber: _poleNoController.text, 
        location: _poleLocController.text, 
        description: _poleDescController.text
      ));
      _poleNoController.text = (_poles.length + 1).toString();
      _poleLocController.clear();
      _poleDescController.clear();
    });
  }

  ProjectModel _saveDetails({bool? isCompleted}) {
    // Logic: Use passed value, otherwise fallback to existing status, default to false.
    final bool finalStatus = isCompleted ?? widget.project.fieldDetails?.isCompleted ?? false;

    final details = FieldDetails(
      id: widget.project.fieldDetails?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      summary: _summaryController.text,
      isCompleted: finalStatus,
      completedDate: finalStatus ? (widget.project.fieldDetails?.completedDate ?? DateTime.now()) : null,
      poles: _poles,
    );
    
    final updatedProject = widget.project.copyWith(fieldDetails: details);
    final provider = Provider.of<ProjectProvider>(context, listen: false);
    
    provider.updateProject(updatedProject);
    
    if (finalStatus && widget.project.status == ProjectStatus.ongoing) {
       provider.updateStatus(widget.project.id, ProjectStatus.workCompleted);
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Work Marked Completed!')),
       );
       return updatedProject;
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(finalStatus ? 'Details Saved (Completed)' : 'Details Saved')),
    );

    return updatedProject;
  }

  @override
  Widget build(BuildContext context) {
    // If details are already finalized (e.g. certificate received), maybe make it read-only?
    // For now, allowing edits even later is fine.

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.project.status != ProjectStatus.ongoing && widget.project.fieldDetails == null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.red.shade50, border: Border.all(color: Colors.red)),
                child: const Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red),
                    SizedBox(width: 8),
                    Expanded(child: Text("Polevar details are missing! Please re-enter them and click SAVE to fix PDF generation.", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
                  ],
                ),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               const Text("General Summary", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
               Row(
                 children: [
                    IconButton(
                        icon: const Icon(Icons.print, color: Colors.blueGrey),
                        tooltip: "Print Field Details",
                        onPressed: () async {
                              if (widget.project.fieldDetails == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Details missing. Please Save first.'), backgroundColor: Colors.red),
                                );
                                return;
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Generating PDF...')),
                              );
                              try {
                                await PdfService.generateFieldDetailsReport(widget.project);
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                                );
                              }
                          },
                     ),
                    IconButton(
                        icon: const Icon(Icons.save, color: Colors.blue),
                        tooltip: "Save Draft",
                        onPressed: () => _saveDetails(),
                    ),
                 ],
               )
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _summaryController,
            maxLines: 3,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: "Enter overall work summary..."
            ),
          ),
          const SizedBox(height: 24),
          
          const Text("Pole Schedule / Variations", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          
          // Form Area
          Card(
            color: Colors.grey.shade50,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _poleNoController, decoration: const InputDecoration(labelText: "SL NO"))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: _poleLocController, decoration: const InputDecoration(labelText: "LOCATION"))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(controller: _poleDescController, decoration: const InputDecoration(labelText: "WORK DETAILS")),
                  const SizedBox(height: 8),
                  SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(onPressed: _addPole, child: const Text("ADD ITEM"))
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          if (_poles.isEmpty) 
             const Center(child: Padding(
               padding: EdgeInsets.all(16.0),
               child: Text("No items added yet.", style: TextStyle(color: Colors.grey)),
             )),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _poles.length,
            itemBuilder: (ctx, i) {
              final pole = _poles[i];
              return Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(side: BorderSide(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(child: Text(pole.poleNumber), backgroundColor: Colors.blue.shade50, radius: 16,),
                  title: Text(pole.location),
                  subtitle: Text(pole.description),
                  trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 20), 
                      onPressed: () => setState(() => _poles.removeAt(i))
                  ),
                ),
              );
            }
          ),

          const SizedBox(height: 32),
          
          if (widget.project.status == ProjectStatus.ongoing)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check_circle),
                label: const Text("MARK POLEVAR COMPLETED"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, 
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16)
                ),
                onPressed: () {
                   _saveDetails(isCompleted: true);
                },
              ),
            )
          else 
             Container(
               width: double.infinity,
               padding: const EdgeInsets.all(12),
               color: Colors.green.shade50,
               child: const Row(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                   Icon(Icons.check_circle, color: Colors.green),
                   SizedBox(width: 8),
                   Text("Polevar Work Marked as Completed", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                 ],
               ),
             )
        ],
      ),
    );
  }
}
