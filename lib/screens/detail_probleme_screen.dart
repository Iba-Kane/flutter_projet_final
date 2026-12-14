import 'package:flutter/material.dart';
import 'package:flutter_projet_test1/widgets/bottom_nav.dart';

class DetailProblemeScreen extends StatelessWidget {
  final String probleme;

  const DetailProblemeScreen({super.key, required this.probleme});

  @override
  Widget build(BuildContext context) {
    String titre = "";
    String description = "";
    IconData icone = Icons.help_outline;
    Color couleur = Colors.blue;
    List<String> etapes = [];

    // On personnalise TOUT le contenu selon le problème
    if (probleme == 'Réseau / WiFi') {
      titre = "Problème de Réseau / WiFi";
      description = "Vérifiez que votre box est allumée et que vous êtes proche du routeur.";
      icone = Icons.wifi_off;
      couleur = Colors.blue;
      etapes = [
        'Vérifiez que le câble Ethernet est bien branché.',
        'Redémarrez votre box internet (débranchez 30 sec).',
        'Oubliez le réseau sur votre appareil et reconnectez-vous.',
        'Si le problème persiste, créez un ticket.'
      ];
    } else if (probleme == 'Matériel') {
      titre = "Problème Matériel";
      description = "Vérifiez l'état physique de votre équipement.";
      icone = Icons.computer;
      couleur = Colors.orange;
      etapes = [
        'Vérifiez que l\'appareil est bien chargé ou branché.',
        'Testez avec un autre câble d\'alimentation.',
        'Tentez un redémarrage forcé (maintenez le bouton power).',
        'Si l\'appareil ne s\'allume pas, créez un ticket.'
      ];
    } else if (probleme == 'Logiciel') {
      titre = "Problème Logiciel";
      description = "Un programme ne fonctionne pas correctement ?";
      icone = Icons.apps;
      couleur = Colors.purple;
      etapes = [
        'Fermez complètement le logiciel et relancez-le.',
        'Vérifiez si une mise à jour est disponible.',
        'Redémarrez votre ordinateur.',
        'Si l\'erreur persiste, créez un ticket.'
      ];
    } else {
      titre = "Autre problème";
      description = "Nous n'avons pas de guide spécifique pour ce problème.";
      icone = Icons.more_horiz;
      couleur = Colors.grey;
      etapes = [
        'Essayez de redémarrer votre appareil.',
        'Vérifiez votre connexion internet.',
        'Si le problème persiste, créez un ticket.'
      ];
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(title: Text(probleme)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(color: couleur.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icone, size: 80, color: couleur),
            ),
            const SizedBox(height: 30),
            Text(titre, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 15),
            Text(description, style: TextStyle(fontSize: 16, color: Colors.grey[700], height: 1.5), textAlign: TextAlign.center),
            const SizedBox(height: 40),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Que faire ?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  // On génère la liste d'étapes dynamiquement
                  ...etapes.asMap().entries.map((entry) {
                    return _buildEtape('${entry.key + 1}', entry.value);
                  }).toList(),
                ],
              ),
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context); 
                },
                icon: const Icon(Icons.add),
                label: const Text('Le problème persiste, créer un ticket'),
              ),
            )
          ],
        ),
      ),
       bottomNavigationBar: const BottomNav(), // <-- AJOUTEZ CETTE LIGNE
    );
  }

  Widget _buildEtape(String numero, String texte) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: const Color(0xFF4F46E5).withOpacity(0.1),
            child: Text(numero, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4F46E5))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(texte, style: TextStyle(color: Colors.grey[800], height: 1.4))),
        ],
      ),
    );
  }
}