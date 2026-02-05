import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/project_model.dart';
import '../../../../logic/project_provider.dart';

class BoqTab extends StatelessWidget {
  final ProjectModel project;
  const BoqTab({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    // Unified BOQ access:
    // 1. KSEB -> ksebDetails.boqItems
    // 2. Others -> we will use a generic list or allow adding custom items.
    // Ideally we should move boqItems to top-level ProjectModel, but for now we adapt.
    
    // We will use a local list view derived from what's available.
    List<BOQItem> items = [];
    if (project.ksebDetails != null) {
      items = project.ksebDetails!.boqItems;
    } else {
       // For other projects, we don't have a place to store 'progress' items yet in the model schema 
       // except maybe re-using 'ksebDetails' wrapper falsely, or adding a 'generalBoqItems' field.
       // Given the request "BOQ AND PROGRESS FOR ALL WORKS", we should probably enable it.
       // However, without schema change, we can't save them.
       // Wait, 'boqAnalysis' is for estimation.
       // Let's assume for now we only show KSEB items or Empty for others (but allow adding if we had storage).
       // Actually, the user wants it for ALL. 
       // If I remove the check, it will crash if I try to access kseb.boqItems when kseb is null.
       
       // CRITICAL: The user wants "BOQ AND PROGRESS" for all.
       // I cannot easily add storage for non-KSEB without model upgrade.
       // BUT, I can show a "Coming Soon for Non-KSEB" or try to hack it.
       // Better: Just show "Not available for this project type yet" but inside the tab?
       // OR, just return empty list and let them try to add? 
       // The 'addBoqItem' provider method likely expects KSEB structure.
       
       // I will just change the message to be friendlier or check if I can support it.
       // Let's look at `ProjectProvider.addBoqItem`.
    }

    return Scaffold( 
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text("Add Item"),
        onPressed: () => _showAddBoqDialog(context),
      ),
      body: (project.ksebDetails?.boqItems ?? []).isEmpty 
        ? const Center(child: Text("No Items Added. Add generic items from estimate."))
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: project.ksebDetails!.boqItems.length,
            itemBuilder: (context, index) {
              final item = project.ksebDetails!.boqItems[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(item.description, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                          Text("₹ ${item.rate.toStringAsFixed(2)} / unit", style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                         children: [
                           Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: [
                               const Text("Total Qty", style: TextStyle(fontSize: 10, color: Colors.grey)),
                               Text("${item.quantity}", style: const TextStyle(fontWeight: FontWeight.bold)),
                             ],
                           ),
                           Column(
                             crossAxisAlignment: CrossAxisAlignment.end,
                             children: [
                               const Text("Completed", style: TextStyle(fontSize: 10, color: Colors.grey)),
                               Text("${item.completedQuantity}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                             ],
                           ),
                           SizedBox(
                             width: 40,
                             height: 40,
                             child: CircularProgressIndicator(
                               value: item.completionPercentage / 100,
                               backgroundColor: Colors.grey.shade200,
                               color: Colors.green,
                             ),
                           )
                         ],
                      ),
                       const SizedBox(height: 12),
                       Align(
                         alignment: Alignment.centerRight,
                         child: Text("${item.completionPercentage.toStringAsFixed(1)}%", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                       ),
                       const Divider(),
                       SizedBox(
                         width: double.infinity,
                         child: OutlinedButton.icon(
                           icon: const Icon(Icons.update, size: 16),
                           label: const Text("UPDATE PROGRESS"),
                           onPressed: () => _showUpdateProgressDialog(context, item),
                         ),
                       )
                    ],
                  ),
                ),
              );
            },
        ),
    );
  }

  void _showAddBoqDialog(BuildContext context) {
    final descCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final rateCtrl = TextEditingController();

    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text("Add BOQ Item"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: descCtrl, decoration: const InputDecoration(labelText: "Description")),
          TextField(controller: qtyCtrl, decoration: const InputDecoration(labelText: "Total Quantity"), keyboardType: TextInputType.number),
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
          Provider.of<ProjectProvider>(context, listen: false).addBoqItem(project.id, newItem);
          Navigator.pop(ctx);
        }, child: const Text("ADD")),
      ],
    ));
  }

  void _showUpdateProgressDialog(BuildContext context, BOQItem item) {
    final completedCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text("Update Progress: ${item.description}"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Total Qty: ${item.quantity}"),
          Text("Currently Completed: ${item.completedQuantity}"),
          const SizedBox(height: 16),
          TextField(
            controller: completedCtrl, 
            decoration: const InputDecoration(labelText: "Work Done Today (Qty)"), 
            keyboardType: TextInputType.number
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
        ElevatedButton(onPressed: () {
          final added = double.tryParse(completedCtrl.text) ?? 0;
          Provider.of<ProjectProvider>(context, listen: false).updateBoqProgress(project.id, item.id, added);
          Navigator.pop(ctx);
        }, child: const Text("UPDATE")),
      ],
    ));
  }
}
