import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/app_logo.dart';
import '../navigation_notifier.dart';
import '../providers/auth_provider.dart';
import 'accueil_screen.dart';
import 'mes_tickets_screen.dart';
import 'aide_screen.dart';
import 'profil_screen.dart';
import 'admin_dashboard_screen.dart';
import 'technician_dashboard_screen.dart'; // <-- Import du Dashboard Technicien

class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    // On génère la liste des pages dynamiquement selon le rôle
    final List<Widget> pages = [
      // 1. L'Accueil (Différent pour Admin, Technicien et Client)
      if (auth.isAdmin)
        const AdminDashboardScreen()
      else if (auth.userRole == 'technician')
        const TechnicianDashboardScreen()
      else
        const AccueilScreen(),
        
      // 2. Mes Tickets
      const MesTicketsScreen(),
      
      // 3. Aide
      const AideScreen(),
      
      // 4. Profil
      const ProfilScreen(),
    ];

    return ValueListenableBuilder<int>(
      valueListenable: ongletActif,
      builder: (context, currentIndex, child) {
        return Scaffold(
          appBar: AppBar(
            title: const AppLogo(), 
            centerTitle: true,
          ),
          body: pages[currentIndex], 
          bottomNavigationBar: const BottomNav(),
        );
      }
    );
  }
}