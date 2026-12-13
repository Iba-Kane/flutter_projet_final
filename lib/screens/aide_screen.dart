import 'package:flutter/material.dart';
import 'assistance_screen.dart';
import 'centre_aide_screen.dart';

class AideScreen extends StatelessWidget {
  const AideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Comment pouvons-nous vous aider ?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text('Choisissez une option ci-dessous.', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
          const SizedBox(height: 30),
          
          _buildMenuCard(
            context, 
            title: 'Assistance guidée', 
            subtitle: 'Des étapes pour résoudre vos problèmes', 
            icon: Icons.support_agent, 
            gradientColors: [Colors.blue[400]!, Colors.blue[700]!],
            destination: const AssistanceScreen()
          ),
          const SizedBox(height: 20),
          _buildMenuCard(
            context, 
            title: 'Centre d\'aide (FAQ)', 
            subtitle: 'Les questions les plus fréquentes', 
            icon: Icons.help_outline, 
            gradientColors: [Colors.green[400]!, Colors.green[700]!],
            destination: const CentreAideScreen()
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required List<Color> gradientColors, required Widget destination}) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => destination)),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}