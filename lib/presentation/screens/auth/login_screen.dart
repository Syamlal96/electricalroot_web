import 'package:flutter/material.dart';
import '../../../services/google_drive_service.dart';
import '../dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GoogleDriveService _driveService = GoogleDriveService();
  bool _isLoading = false;

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final user = await _driveService.signIn();
      if (user != null) {
        if (mounted) {
          Navigator.pushReplacement(
            context, 
            MaterialPageRoute(builder: (_) => const DashboardScreen())
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Login Failed: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
               Container(
                 width: 120, 
                 height: 120,
                 child: Image.asset(
                   'assets/images/logo.png', 
                   fit: BoxFit.contain,
                   errorBuilder: (context, error, stackTrace) {
                     return const Icon(Icons.electrical_services, size: 80, color: Colors.amber);
                   },
                 ),
               ),
               const SizedBox(height: 24),
               const Text(
                "ELECTRICALROOT",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blueAccent),
              ),
              const Text(
                "The Complete Electrical Lifecycle",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 48),
              
              if (_isLoading)
                const CircularProgressIndicator()
              else ...[
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _handleGoogleSignIn,
                    icon: Image.asset(
                      'assets/images/google_logo.png', 
                      height: 24, 
                      errorBuilder: (_,__,___) => const Icon(Icons.login, size: 24, color: Colors.blue),
                    ), 
                    // Assuming google_logo might not exist, using Icon fallback or just Icon
                    label: const Text("Sign in with Google"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black87,
                      elevation: 2,
                      side: const BorderSide(color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                     Navigator.pushReplacement(
                      context, 
                      MaterialPageRoute(builder: (_) => const DashboardScreen())
                    );
                  },
                  child: const Text("Skip Login (Offline Mode)"),
                )
              ]
            ],
          ),
        ),
      ),
    );
  }
}
