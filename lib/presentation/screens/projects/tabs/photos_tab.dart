import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';
import '../../../../data/models/project_model.dart';
import '../../../../logic/project_provider.dart';

class PhotosTab extends StatefulWidget {
  final ProjectModel project;

  const PhotosTab({super.key, required this.project});

  @override
  State<PhotosTab> createState() => _PhotosTabState();
}

class _PhotosTabState extends State<PhotosTab> {
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickImage(ImageSource source) async {
    if (widget.project.photoPaths.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 3 photos allowed per project.')),
      );
      return;
    }

    try {
      final XFile? image = await _picker.pickImage(source: source, imageQuality: 80);
      if (image == null) return;

      setState(() => _isUploading = true);

      // Get document directory
      final appDir = await getApplicationDocumentsDirectory();
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(image.path)}';
      final File localImage = await File(image.path).copy('${appDir.path}/$fileName');

      // Update Project
      final updatedPhotos = List<String>.from(widget.project.photoPaths)..add(localImage.path);
      final updatedProject = widget.project.copyWith(photoPaths: updatedPhotos);
      
      if (mounted) {
        Provider.of<ProjectProvider>(context, listen: false).updateProject(updatedProject);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo added successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding photo: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _deletePhoto(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }

      final updatedPhotos = List<String>.from(widget.project.photoPaths)..remove(path);
      final updatedProject = widget.project.copyWith(photoPaths: updatedPhotos);

      if (mounted) {
        Provider.of<ProjectProvider>(context, listen: false).updateProject(updatedProject);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo deleted.')),
        );
      }
    } catch (e) {
      print("Error deleting file: $e");
       // Even if file delete fails (or verified file doesn't exist), remove from list
       final updatedPhotos = List<String>.from(widget.project.photoPaths)..remove(path);
       final updatedProject = widget.project.copyWith(photoPaths: updatedPhotos);
       if(mounted) Provider.of<ProjectProvider>(context, listen: false).updateProject(updatedProject);
    }
  }

  void _showAddPhotoOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.project.photoPaths;

    if (photos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.photo_library_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text("No photos added yet", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
             ElevatedButton.icon(
              onPressed: _showAddPhotoOptions,
              icon: const Icon(Icons.add_a_photo),
              label: const Text("ADD PHOTO"),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.8,
        ),
        itemCount: photos.length,
        itemBuilder: (context, index) {
          final photoPath = photos[index];
          return Card(
            elevation: 4,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(
                  File(photoPath),
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, stack) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    radius: 16,
                    child: IconButton(
                      icon: const Icon(Icons.delete, size: 16, color: Colors.white),
                      onPressed: () => _deletePhoto(photoPath),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: photos.length < 3
          ? FloatingActionButton.extended(
              onPressed: _isUploading ? null : _showAddPhotoOptions,
              icon: _isUploading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.add_a_photo),
              label: Text(_isUploading ? "Saving..." : "Add Photo"),
            )
          : null,
    );
  }
}
