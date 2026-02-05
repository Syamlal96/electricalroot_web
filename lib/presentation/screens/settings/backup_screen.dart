import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:intl/intl.dart';
import '../../../services/google_drive_service.dart';
import '../../../services/storage_service.dart';
import '../../../logic/project_provider.dart';
import '../../../logic/transaction_provider.dart';
import '../../../logic/asset_provider.dart';
import '../../../config/app_theme.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  final GoogleDriveService _driveService = GoogleDriveService();
  GoogleSignInAccount? _currentUser;
  bool _isLoading = false;
  List<drive.File> _backups = [];

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final user = await _driveService.signInSilently();
    if (user != null) {
      setState(() => _currentUser = user);
      _loadBackups();
    }
  }

  Future<void> _handleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final user = await _driveService.signIn();
      setState(() => _currentUser = user);
      if (user != null) {
        _loadBackups();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Login Failed: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSignOut() async {
    await _driveService.signOut();
    setState(() {
      _currentUser = null;
      _backups = [];
    });
  }

  Future<void> _loadBackups() async {
    if (_currentUser == null) return;
    setState(() => _isLoading = true);
    try {
      final files = await _driveService.listBackups();
      setState(() => _backups = files);
    } catch (e) {
      print("Load Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _performBackup() async {
    if (_currentUser == null) return;
    setState(() => _isLoading = true);

    try {
      final data = await StorageService.getAllData();
      await _driveService.uploadBackup(data);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Backup Uploaded Successfully!"), backgroundColor: Colors.green));
      _loadBackups();
    } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Backup Failed: $e"), backgroundColor: Colors.red));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _performRestore(drive.File file) async {
     if (file.id == null) return;

     final action = await showDialog<String>(
       context: context,
       builder: (context) => AlertDialog(
         title: const Text("Restore Backup"),
         content: const Text("Choose how you want to restore the data:\n\n• OVERWRITE: Replaces all current data with backup. (Current data will be lost)\n\n• MERGE: Adds missing projects and transactions from backup to current data. (Combines data)"),
         actions: [
           TextButton(
             onPressed: () => Navigator.pop(context, "CANCEL"), 
             child: const Text("Cancel")
           ),
           TextButton(
             onPressed: () => Navigator.pop(context, "MERGE"), 
             child: const Text("MERGE (COMBINE)", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))
           ),
           TextButton(
             onPressed: () => Navigator.pop(context, "OVERWRITE"), 
             child: const Text("OVERWRITE", style: TextStyle(color: Colors.red))
           ),
         ],
       )
     );

     if (action == null || action == "CANCEL") return;

     setState(() => _isLoading = true);
     try {
       final data = await _driveService.downloadBackup(file.id!);
       if (data != null) {
         String resultMessage = "";
         if (action == "RESTORE" || action == "OVERWRITE") {
            resultMessage = await StorageService.restoreAllData(data);
         } else if (action == "MERGE") {
            resultMessage = await StorageService.mergeData(data);
         }
         
         if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(
             content: Text("Success! $resultMessage. Please Restart App."), 
             duration: const Duration(seconds: 10), // Long duration to read
             backgroundColor: Colors.green
            ));
         }
       }
     } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Restore Failed: $e"), backgroundColor: Colors.red));
        }
     } finally {
       if (mounted) setState(() => _isLoading = false);
     }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Backup & Restore')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Account Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: _currentUser?.photoUrl != null ? NetworkImage(_currentUser!.photoUrl!) : null,
                      child: _currentUser?.photoUrl == null ? const Icon(Icons.person) : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_currentUser?.displayName ?? "Not Signed In", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(_currentUser?.email ?? "Sign in to backup to Google Drive", style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                        ],
                      ),
                    ),
                    if (_currentUser == null)
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _handleSignIn,
                        icon: const Icon(Icons.login),
                        label: const Text("Login"),
                      )
                    else
                      IconButton(
                         icon: const Icon(Icons.logout),
                         onPressed: _isLoading ? null : _handleSignOut,
                         tooltip: "Logout",
                      )
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            if (_isLoading)
               const LinearProgressIndicator(),

            const SizedBox(height: 20),

            if (_currentUser != null) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _performBackup,
                  icon: const Icon(Icons.cloud_upload),
                  label: const Text("BACKUP NOW"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              const Align(
                alignment: Alignment.centerLeft, 
                child: Text("Available Backups", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))
              ),
              const SizedBox(height: 10),
              
              Expanded(
                child: _backups.isEmpty && !_isLoading
                  ? const Center(child: Text("No backups found."))
                  : ListView.builder(
                      itemCount: _backups.length,
                      itemBuilder: (context, index) {
                         final file = _backups[index];
                         final date = file.createdTime ?? DateTime.now();
                         return Card(
                           child: ListTile(
                             leading: const Icon(Icons.restore, color: Colors.blue),
                             title: Text(DateFormat('dd MMM yyyy, hh:mm a').format(date)),
                             subtitle: Text("Size: ${file.size ?? '?'} bytes"),
                             trailing: ElevatedButton(
                               onPressed: _isLoading ? null : () => _performRestore(file),
                               style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                               child: const Text("Restore", style: TextStyle(color: Colors.white)),
                             ),
                           ),
                         );
                      },
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
