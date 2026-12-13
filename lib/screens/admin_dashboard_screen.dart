import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/ticket_provider.dart';
import '../models/ticket_model.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TicketProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            const Text(
              'Tableau de bord',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 5),
            const Text(
              'Vue d\'ensemble de l\'activité du support',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),

            // Statistiques en temps réel
            StreamBuilder<QuerySnapshot>(
              stream: provider.getTicketsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData) {
                  return const Center(child: Text('Aucune donnée disponible.'));
                }

                // Conversion des données
                final tickets = snapshot.data!.docs
                    .map((doc) => Ticket.fromJson(doc.data() as Map<String, dynamic>))
                    .toList();

                // Calculs
                final total = tickets.length;
                final enAttente = tickets.where((t) => t.statut == 'En attente').length;
                final enCours = tickets.where((t) => t.statut == 'En cours').length;
                final resolus = tickets.where((t) => t.statut == 'Résolu').length;

                return Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: [
                    _buildStatCard('Total Tickets', total.toString(), Icons.confirmation_number, Colors.indigo),
                    _buildStatCard('En attente', enAttente.toString(), Icons.hourglass_empty, Colors.orange),
                    _buildStatCard('En cours', enCours.toString(), Icons.sync, Colors.blue),
                    _buildStatCard('Résolus', resolus.toString(), Icons.check_circle, Colors.green),
                  ],
                );
              },
            ),

            const SizedBox(height: 40),

            // Section d'information (pour faire joli)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.admin_panel_settings, color: Colors.white, size: 50),
                  SizedBox(width: 20),
                  Expanded(
                    child: Text(
                      'En tant qu\'Administrateur, vous pouvez assigner les tickets aux techniciens depuis l\'onglet "Tickets".',
                      style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget pour créer une jolie carte de statistique
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 160, // Largeur fixe pour un effet grille
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 20),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 5),
          Text(title, style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}