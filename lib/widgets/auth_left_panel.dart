import 'package:flutter/material.dart';

class AuthLeftPanel extends StatelessWidget {
  const AuthLeftPanel({super.key});

  @override
  Widget build(BuildContext context) {
    const Color darkBlue = Color(0xFF031063);

    return Container(
      color: darkBlue,
      // On enveloppe le contenu dans un SingleChildScrollView
      // pour permettre le défilement si l'écran est trop petit
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(50.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          // On retire MainAxisAlignment.center pour que ça commence en haut
          // et que ça descende naturellement
          children: [
            // Logo
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A31FF), // Bleu vif
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(Icons.headphones, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 15),
                const Text(
                  'IT HelpDesk',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Tagline
            const Text(
              'un support informatique\nplus simple, plus rapide, plus proche de vous',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white, height: 1.4),
            ),
            const SizedBox(height: 40),

            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                'https://images.unsplash.com/photo-1553775282-20af80779df7?q=80&w=800&auto=format&fit=crop',
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 40),

            // Points forts
            _buildFeature(Icons.bolt, 'Signaler vos problemes'),
            const SizedBox(height: 20),
            _buildFeature(Icons.security, 'suivez vos ticket en temps reel'),
            const SizedBox(height: 20),
            _buildFeature(Icons.people_outline, 'une equipe dediee a votre service'),
          ],
        ),
      ),
    );
  }

  Widget _buildFeature(IconData icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFF0A31FF),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 15),
        Expanded( // <-- Ajout de Expanded pour éviter les débordements de texte
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}