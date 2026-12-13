import 'package:flutter/material.dart';
import '../navigation_notifier.dart'; // <-- Import

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ongletActif,
      builder: (context, currentIndex, child) {
        return Container(
          decoration: BoxDecoration(
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
          ),
          child: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: (index) {
              // Si on est sur une sous-page, on revient à la racine
              Navigator.of(context).popUntil((route) => route.isFirst);
              // On change l'onglet
              ongletActif.value = index;
            },
            backgroundColor: Colors.white,
            elevation: 0,
            height: 70,
            indicatorColor: const Color(0xFF4F46E5).withOpacity(0.1),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: Color(0xFF4F46E5)), label: 'Accueil'),
              NavigationDestination(icon: Icon(Icons.confirmation_number_outlined), selectedIcon: Icon(Icons.confirmation_number, color: Color(0xFF4F46E5)), label: 'Tickets'),
              NavigationDestination(icon: Icon(Icons.help_outline), selectedIcon: Icon(Icons.help, color: Color(0xFF4F46E5)), label: 'Aide'),
              NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: Color(0xFF4F46E5)), label: 'Profil'),
            ],
          ),
        );
      }
    );
  }
}