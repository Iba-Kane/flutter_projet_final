import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_provider.dart';
import 'add_technician_screen.dart';

class ManageTechniciansScreen extends StatelessWidget {
  const ManageTechniciansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Techniciens'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      // Bouton flottant pour ajouter un technicien
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTechnicianScreen()),
          );
        },
        backgroundColor: const Color(0xFF4F46E5),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Ajouter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: authProvider.getTechniciansStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Aucun technicien enregistré.\nCliquez sur "+ Ajouter" pour en créer un.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final techniciens = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: techniciens.length,
            itemBuilder: (context, index) {
              final data = techniciens[index].data() as Map<String, dynamic>;
              final email = techniciens[index].id;
              final nom = data['name'] ?? 'Inconnu';

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo.withOpacity(0.1),
                    child: const Icon(Icons.build, color: Colors.indigo),
                  ),
                  title: Text(nom, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(email, style: TextStyle(color: Colors.grey[600])),
                  trailing: const Icon(Icons.verified_user, color: Colors.green, size: 20),
                ),
              );
            },
          );
        },
      ),
    );
  }
}