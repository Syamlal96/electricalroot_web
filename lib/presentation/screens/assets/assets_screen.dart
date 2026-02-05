import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../logic/asset_provider.dart';
import '../../../data/models/asset_model.dart';

class AssetsScreen extends StatelessWidget {
  const AssetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Company Assets"),
      ),
      body: Consumer<AssetProvider>(
        builder: (context, provider, child) {
          if (provider.assets.isEmpty) {
            return const Center(child: Text("No assets recorded."));
          }
          return Column(
            children: [
              // Summary Setup
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.blue.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total Asset Value:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text("Rs. ${provider.totalAssetValue.toStringAsFixed(2)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: provider.assets.length,
                  itemBuilder: (context, index) {
                    final asset = provider.assets[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Icon(_getIconForType(asset.type)),
                        ),
                        title: Text(asset.name),
                        subtitle: Text("${asset.type.name.toUpperCase()} • Purchased: ${DateFormat('dd-MM-yy').format(asset.purchaseDate)}"),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text("Rs. ${asset.currentValue.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text("Orig: ${asset.purchaseValue.toStringAsFixed(0)}", style: const TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                        onTap: () => _showAssetDialog(context, asset: asset),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAssetDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  IconData _getIconForType(AssetType type) {
    switch (type) {
      case AssetType.tool: return Icons.build;
      case AssetType.vehicle: return Icons.directions_car;
      case AssetType.equipment: return Icons.precision_manufacturing; // Or local_shipping, construction etc.
      case AssetType.furniture: return Icons.chair;
      case AssetType.other: return Icons.inventory_2;
    }
  }

  void _showAssetDialog(BuildContext context, {AssetModel? asset}) {
    final isEditing = asset != null;
    final nameController = TextEditingController(text: asset?.name ?? '');
    final purchaseValueController = TextEditingController(text: asset?.purchaseValue.toString() ?? '');
    final currentValueController = TextEditingController(text: asset?.currentValue.toString() ?? '');
    final descriptionController = TextEditingController(text: asset?.description ?? '');
    AssetType selectedType = asset?.type ?? AssetType.tool;
    DateTime selectedDate = asset?.purchaseDate ?? DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(isEditing ? "Edit Asset" : "Add Asset"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: "Asset Name"),
                    ),
                    DropdownButtonFormField<AssetType>(
                      value: selectedType,
                      decoration: const InputDecoration(labelText: "Type"),
                      items: AssetType.values.map((e) => DropdownMenuItem(value: e, child: Text(e.name.toUpperCase()))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => selectedType = val);
                      },
                    ),
                    TextField(
                      controller: purchaseValueController,
                      decoration: const InputDecoration(labelText: "Purchase Value (Rs.)"),
                      keyboardType: TextInputType.number,
                    ),
                    TextField(
                      controller: currentValueController,
                      decoration: const InputDecoration(labelText: "Current Value (Rs.)"),
                      keyboardType: TextInputType.number,
                    ),
                    ListTile(
                      title: const Text("Purchase Date"),
                      subtitle: Text(DateFormat('dd-MM-yyyy').format(selectedDate)),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) setState(() => selectedDate = picked);
                      },
                    ),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(labelText: "Description"),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              actions: [
                if (isEditing)
                  TextButton(
                    onPressed: () {
                      Provider.of<AssetProvider>(context, listen: false).deleteAsset(asset.id);
                      Navigator.pop(context);
                    },
                    child: const Text("Delete", style: TextStyle(color: Colors.red)),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final pValue = double.tryParse(purchaseValueController.text) ?? 0.0;
                    final cValue = double.tryParse(currentValueController.text) ?? 0.0;
                    
                    if (name.isEmpty) return;

                    final newAsset = AssetModel(
                      id: isEditing ? asset.id : const Uuid().v4(),
                      name: name,
                      type: selectedType,
                      purchaseDate: selectedDate,
                      purchaseValue: pValue,
                      currentValue: cValue,
                      description: descriptionController.text,
                    );

                    if (isEditing) {
                      Provider.of<AssetProvider>(context, listen: false).updateAsset(newAsset);
                    } else {
                      Provider.of<AssetProvider>(context, listen: false).addAsset(newAsset);
                    }
                    Navigator.pop(context);
                  },
                  child: const Text("Save"),
                )
              ],
            );
          },
        );
      },
    );
  }
}
