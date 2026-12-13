import 'package:flutter/material.dart';

class AssistanceScreen extends StatelessWidget {
  const AssistanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assistance guidée')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Suivez ces étapes pour résoudre votre problème', style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 20),
          _buildEtapeCard(1, 'Vérifier que le WiFi est activé', 'Allez dans les paramètres de votre appareil et activez le WiFi.', true),
          _buildEtapeCard(2, 'Vérifier le mot de passe', 'Assurez-vous que le mot de passe réseau est correct.', false),
          _buildEtapeCard(3, 'Redémarrer la box', 'Débranchez et rebranchez votre routeur.', false),
        ],
      ),
    );
  }

  Widget _buildEtapeCard(int numero, String titre, String description, bool isFirst) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Colonne de la timeline (Cercle + Ligne)
          Column(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(color: Color(0xFF2E5BFF), shape: BoxShape.circle),
                child: Center(child: Text('$numero', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              ),
              if (numero != 3) // Ne pas afficher la ligne pour la dernière étape
                Expanded(child: Container(width: 2, color: Colors.grey[300])),
            ],
          ),
          const SizedBox(width: 15),
          // Carte de contenu
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2E5BFF))),
                  const SizedBox(height: 8),
                  Text(description, style: TextStyle(color: Colors.grey[700], height: 1.4)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}