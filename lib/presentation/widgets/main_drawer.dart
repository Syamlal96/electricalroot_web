import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/app_theme.dart';
import '../screens/auth/login_screen.dart';
import '../screens/finance/add_transaction_screen.dart';
import '../screens/projects/project_list_screen.dart';
import '../screens/projects/boq_analysis_screen.dart';

import '../screens/assets/assets_screen.dart'; // Added
import '../screens/reports/reports_screen.dart';
import '../screens/settings/backup_screen.dart';
import '../screens/labor/labor_list_screen.dart';
import '../screens/boq_estimate/boq_estimate_list_screen.dart';
import '../screens/settings/company_profile_screen.dart';

import 'package:google_sign_in/google_sign_in.dart';

class MainDrawer extends StatefulWidget {
  const MainDrawer({super.key});

  @override
  State<MainDrawer> createState() => _MainDrawerState();
}

class _MainDrawerState extends State<MainDrawer> {
  GoogleSignInAccount? _currentUser;

  @override
  void initState() {
    super.initState();
    _fetchUser();
  }

  Future<void> _fetchUser() async {
    final googleSignIn = GoogleSignIn();
    final user = await googleSignIn.signInSilently();
    if (mounted) {
      setState(() {
        _currentUser = user;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Header with User Info
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primaryColor),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              backgroundImage: _currentUser?.photoUrl != null 
                  ? NetworkImage(_currentUser!.photoUrl!) 
                  : const AssetImage('assets/images/logo.png') as ImageProvider,
              onBackgroundImageError: (_, __) {
                // Determine what to do on error - maybe nothing, as child will show
              },
              child: (_currentUser?.photoUrl == null) 
                  ? null // If we have a local asset, don't show child icon over it immediately unless load fails? 
                  // Actually, AssetImage doesn't have an easy error builder in CircleAvatar.
                  // Simpler: Use a custom widget or just keep it simple.
                  // Let's use a Container clip behavior instead of CircleAvatar for better control if needed, 
                  // but CircleAvatar is standard.
                  // Fallback to Icon if AssetImage fails is tricky in CircleAvatar.
                  // Let's just set the child to the Logo if no user photo.
                  : null, 
            ),
            accountName: Text(
              _currentUser?.displayName ?? "ELECTRICALROOT",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(
              _currentUser?.email ?? "company@electricalroot.com",
              style: GoogleFonts.inter(),
            ),
          ),
          
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [


                _DrawerItem(
                  icon: Icons.list_alt,
                  title: "Projects",
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProjectListScreen())),
                ),

                _DrawerItem(
                  icon: Icons.calculate,
                  title: "BOQ Feasibility Analysis",
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BOQEstimateListScreen())),
                ),
                ListTile(
                  leading: const Icon(Icons.add_circle),
                  title: const Text('Add Income / Expense'),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen())),
                ),
                const Divider(),
                _DrawerItem(
                  icon: Icons.inventory_2,
                  title: "Company Assets",
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AssetsScreen())),
                ),
                const Divider(),
                _DrawerItem(
                  icon: Icons.engineering,
                  title: "Polevar (Field Details)",
                  onTap: () {
                    // Navigate to Project List with Filter
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ProjectListScreen(showPolevarOnly: true)));
                  },
                ),
                const Divider(),
                _DrawerItem(
                  icon: Icons.description,
                  title: "Reports",
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen())),
                ),
                _DrawerItem(
                  icon: Icons.business,
                  title: "Company Profile",
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CompanyProfileScreen())),
                ),
                _DrawerItem(
                  icon: Icons.backup,
                  title: "Backup & Restore",
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BackupScreen())),
                ),
              ],
            ),
          ),
          
          const Divider(),
          _DrawerItem(
            icon: Icons.logout,
            title: "Logout",
            color: Colors.red,
            onTap: () async {
               await GoogleSignIn().signOut();
               if(mounted) {
                  Navigator.pop(context);
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
               }
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppTheme.textSecondary),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w500,
          color: color ?? AppTheme.textPrimary,
        ),
      ),
      onTap: onTap,
    );
  }
}
