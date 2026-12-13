import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // <-- AJOUT IMPORT PROVIDER
import '../providers/auth_provider.dart'; // <-- AJOUT IMPORT AUTH PROVIDER
import 'creer_ticket_screen.dart';
import 'detail_probleme_screen.dart'; 

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  String? _problemeSelectionne;
  final List<String> _problemes = ['Réseau / WiFi', 'Matériel', 'Logiciel', 'Autre'];

  @override
  Widget build(BuildContext context) {
    // --- RÉCUPÉRATION DU PROVIDER D'AUTHENTIFICATION ---
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // En-tête avec Dégradé
            Container(
              padding: const EdgeInsets.fromLTRB(25, 60, 25, 30),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- NOM DYNAMIQUE ICI ---
                      Text(
                        'Bonjour ${auth.userName} 👋', 
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)
                      ),
                      const SizedBox(height: 5),
                      Text('Comment pouvons-nous vous aider ?', style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.8))),
                    ],
                  ),
                  const CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: Color(0xFF4F46E5), size: 30),
                  )
                ],
              ),
            ),
            
            // Contenu principal
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bouton Créer avec Ombre colorée
                  SizedBox(
                    width: double.infinity,
                    height: 65,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreerTicketScreen())),
                      icon: const Icon(Icons.add_circle_outline, size: 26),
                      label: const Text('Créer un Ticket'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5),
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: const Color(0xFF4F46E5).withOpacity(0.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 35),

                  // Menu déroulant
                  const Text('Quel est votre problème ?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _problemeSelectionne,
                    icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                    decoration: InputDecoration(
                      hintText: 'Sélectionnez une catégorie...',
                      prefixIcon: const Icon(Icons.category_outlined, color: Color(0xFF4F46E5)),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
                    ),
                    items: _problemes.map((String p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                    
                    onChanged: (String? val) {
                      setState(() {
                        _problemeSelectionne = val;
                      });
                      
                      if (val != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailProblemeScreen(probleme: val),
                          ),
                        ).then((_) {
                          setState(() {
                            _problemeSelectionne = null;
                          });
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 35),

                  // Carte d'aide
                  InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
                            child: const Icon(Icons.support_agent, color: Colors.orange, size: 28),
                          ),
                          const SizedBox(width: 15),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Besoin d\'aide immédiate ?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                SizedBox(height: 5),
                                Text('Consultez nos guides de dépannage.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}