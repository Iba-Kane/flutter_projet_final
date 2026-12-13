import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/ticket_provider.dart';
import '../providers/auth_provider.dart';
import '../models/ticket_model.dart';
import 'detail_ticket_screen.dart';

class MesTicketsScreen extends StatefulWidget {
  const MesTicketsScreen({super.key});

  @override
  State<MesTicketsScreen> createState() => _MesTicketsScreenState();
}

class _MesTicketsScreenState extends State<MesTicketsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TicketProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // --- BARRE DE RECHERCHE ---
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Rechercher un ticket...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            ),
          ),
        ),

        // --- LISTE DES TICKETS ---
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: provider.getTicketsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('Aucun ticket.', style: TextStyle(color: Colors.grey)));
              }

              final allTickets = snapshot.data!.docs.map((doc) => Ticket.fromJson(doc.data() as Map<String, dynamic>)).toList();

              // Filtrer par rôle ET par recherche
              var tickets = auth.canModifyTickets 
                  ? allTickets 
                  : allTickets.where((t) => t.creatorEmail == auth.userEmail).toList();
                  
              if (_searchQuery.isNotEmpty) {
                tickets = tickets.where((t) => 
                  t.sujet.toLowerCase().contains(_searchQuery) || 
                  t.id.toLowerCase().contains(_searchQuery) ||
                  t.creatorEmail.toLowerCase().contains(_searchQuery)
                ).toList();
              }

              if (tickets.isEmpty) {
                return const Center(child: Text('Aucun résultat pour cette recherche.', style: TextStyle(color: Colors.grey)));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: tickets.length,
                itemBuilder: (context, index) {
                  final ticket = tickets[index];
                  
                  Color couleurStatut = Colors.blue;
                  if (ticket.statut == 'En cours') couleurStatut = Colors.orange;
                  if (ticket.statut == 'Résolu') couleurStatut = Colors.green;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 15, offset: const Offset(0, 5))],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailTicketScreen(ticket: ticket))),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(ticket.id, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 13)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(color: couleurStatut.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                                    child: Text(ticket.statut, style: TextStyle(color: couleurStatut, fontWeight: FontWeight.bold, fontSize: 12)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 15),
                              Text(ticket.sujet, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                              const SizedBox(height: 8),
                              Text(ticket.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[isDark ? 400 : 600], height: 1.4)),
                              const SizedBox(height: 15),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.calendar_today_outlined, size: 14, color: Colors.grey[400]),
                                      const SizedBox(width: 5),
                                      Text(ticket.date, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                                    ],
                                  ),
                                  if (!auth.canModifyTickets)
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                      onPressed: () => provider.supprimerTicket(ticket.id),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}