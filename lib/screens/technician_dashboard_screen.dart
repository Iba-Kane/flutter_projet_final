import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/ticket_provider.dart';
import '../providers/auth_provider.dart';
import '../models/ticket_model.dart';
import 'detail_ticket_screen.dart';

class TechnicianDashboardScreen extends StatelessWidget {
  const TechnicianDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TicketProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bonjour ${auth.userName} 👋', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            const Text('Voici un résumé de votre activité', style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 30),
            
            StreamBuilder<QuerySnapshot>(
              stream: provider.getTicketsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData) return const Center(child: Text('Erreur de chargement'));
                
                final allTickets = snapshot.data!.docs.map((doc) => Ticket.fromJson(doc.data() as Map<String, dynamic>)).toList();
                
                // On filtre uniquement les tickets assignés à CE technicien
                final myTickets = allTickets.where((t) => t.technicianName == auth.userName).toList();
                
                final enCours = myTickets.where((t) => t.statut == 'En cours').length;
                final resolus = myTickets.where((t) => t.statut == 'Résolu').length;
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cartes de statistiques
                    Row(
                      children: [
                        Expanded(child: _buildStatCard('Assignés', myTickets.length.toString(), Icons.assignment, Colors.indigo)),
                        const SizedBox(width: 15),
                        Expanded(child: _buildStatCard('En cours', enCours.toString(), Icons.sync, Colors.orange)),
                        const SizedBox(width: 15),
                        Expanded(child: _buildStatCard('Résolus', resolus.toString(), Icons.check_circle, Colors.green)),
                      ],
                    ),
                    const SizedBox(height: 40),
                    
                    // Liste des tickets en cours
                    const Text('Mes tickets à traiter', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),
                    
                    if (myTickets.where((t) => t.statut == 'En cours').isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                        child: const Text('Vous n\'avez aucun ticket en cours pour le moment.', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                      )
                    else
                      ...myTickets.where((t) => t.statut == 'En cours').map((t) {
                         return Card(
                           margin: const EdgeInsets.only(bottom: 10),
                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                           child: ListTile(
                             contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                             leading: const Icon(Icons.build, color: Colors.orange),
                             title: Text(t.sujet, style: const TextStyle(fontWeight: FontWeight.bold)),
                             subtitle: Text('Client : ${t.creatorEmail}', style: TextStyle(color: Colors.grey[600])),
                             trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                             onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailTicketScreen(ticket: t))),
                           ),
                         );
                      }).toList(),
                  ],
                );
              }
            )
          ],
        ),
      ),
    );
  }
  
  // Widget pour les cartes de statistiques
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}