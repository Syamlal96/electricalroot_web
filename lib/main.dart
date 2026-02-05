import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/app_theme.dart';
import 'logic/dashboard_provider.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'services/google_drive_service.dart';

import 'logic/project_provider.dart';
import 'logic/transaction_provider.dart';
import 'logic/asset_provider.dart';
import 'logic/labor_provider.dart';
import 'logic/boq_estimate_provider.dart';
import 'logic/company_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final projectProvider = ProjectProvider();
  final transactionProvider = TransactionProvider();
  final assetProvider = AssetProvider();
  final laborProvider = LaborProvider();
  final boqEstimateProvider = BOQEstimateProvider();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: projectProvider),
        ChangeNotifierProvider.value(value: transactionProvider),
        ChangeNotifierProvider.value(value: assetProvider),
        ChangeNotifierProvider.value(value: laborProvider),
        ChangeNotifierProvider.value(value: boqEstimateProvider),
        ChangeNotifierProvider(create: (_) => CompanyProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider(projectProvider, transactionProvider)),
      ],
      child: const ElectricalRootApp(),
    ),
  );
}

class ElectricalRootApp extends StatelessWidget {
  const ElectricalRootApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ELECTRICALROOT ERP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Check Login Status
    final driveService = GoogleDriveService();
    driveService.signInSilently().then((user) {
      if (mounted) {
         Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => user != null ? const DashboardScreen() : const LoginScreen(),
          ),
        );
      }
    });
    
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/logo.png', width: 150, height: 150),
            const SizedBox(height: 20),
            const Text(
              "ELECTRICALROOT",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueAccent),
            ),
            const SizedBox(height: 8),
            const Text(
              "The Complete Electrical Lifecycle",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
