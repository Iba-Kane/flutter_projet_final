import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ticket_model.dart';
import '../providers/ticket_provider.dart';
import '../providers/auth_provider.dart';

class DetailTicketScreen extends StatefulWidget {
  final Ticket ticket;

  const DetailTicketScreen({super.key, required this.ticket});

  @override
  State<DetailTicketScreen> createState() => _DetailTicketScreenState();
}

class _DetailTicketScreenState extends State<DetailTicketScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _typingTimer;
  bool _isMeTyping = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  void _gererFrappe(TicketProvider provider, String ticketId, String text, String userName) {
    if (text.trim().isNotEmpty) {
      if (!_isMeTyping) {
        _isMeTyping = true;
        provider.setTypingStatus(ticketId, userName);
      }
      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(seconds: 2), () {
        _isMeTyping = false;
        provider.setTypingStatus(ticketId, null);
      });
    } else {
      _typingTimer?.cancel();
      if (_isMeTyping) {
        _isMeTyping = false;
        provider.setTypingStatus(ticketId, null);
      }
    }
  }

  void _envoyerMessage(AuthProvider auth, TicketProvider provider, String ticketId) {
    _typingTimer?.cancel();
    _isMeTyping = false;
    
    if (_messageController.text.trim().isNotEmpty) {
      final newMessage = Message(
        text: _messageController.text.trim(),
        senderEmail: auth.userEmail,
        senderName: auth.userName,
        time: '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
      );
      
      provider.ajouterMessage(ticketId, newMessage);
      _messageController.clear();
      
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  // Popup pour évaluer le ticket
  void _afficherPopupNotation(TicketProvider provider, String ticketId) {
    int selectedStars = 5; // Par défaut 5 étoiles
    final feedbackController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Évaluer le service', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Comment s\'est passée votre expérience ?'),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < selectedStars ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 35,
                        ),
                        onPressed: () {
                          setStateDialog(() => selectedStars = index + 1);
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: feedbackController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Un commentaire ? (Optionnel)',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () {
                    provider.noterTicket(ticketId, selectedStars, feedbackController.text);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Merci pour votre évaluation !'), backgroundColor: Colors.green));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4F46E5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  child: const Text('Envoyer', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TicketProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('tickets').doc(widget.ticket.id).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text('Erreur de connexion'));
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || !snapshot.data!.exists) return const Center(child: Text('Ticket introuvable'));

        final currentTicket = Ticket.fromJson(snapshot.data!.data() as Map<String, dynamic>);
        
        final isClient = currentTicket.creatorEmail == auth.userEmail;
        final isAssignedToMe = currentTicket.technicianName == auth.userName;
        final isUnassigned = currentTicket.technicianName == null;
        final isOtherTech = auth.canModifyTickets && !isUnassigned && !isAssignedToMe;
        final canInteract = isAssignedToMe || (auth.isAdmin && !isUnassigned);
        final showTypingIndicator = currentTicket.typingUser != null && currentTicket.typingUser != auth.userName;

        const Color couleurFond = Color(0xFFF3F4F6);
        const Color couleurTexteRouge = Colors.redAccent;

        return Scaffold(
          backgroundColor: couleurFond,
          appBar: AppBar(
            title: const Text('Détails du ticket', style: TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: Colors.white,
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- INFOS DU TICKET ---
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Ticket : ${currentTicket.id}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
                            const SizedBox(height: 15),
                            Row(
                              children: [
                                const Text('PROBLÈME : ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                                Expanded(child: Text(currentTicket.sujet.toUpperCase(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: couleurTexteRouge, fontStyle: FontStyle.italic))),
                              ],
                            ),
                            const SizedBox(height: 15),
                            Text('Créé par : ${currentTicket.creatorEmail}', style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500)),
                            const SizedBox(height: 5),
                            Text('Technicien : ${currentTicket.technicianName ?? 'Non assigné'}', style: TextStyle(color: currentTicket.technicianName != null ? Colors.blue : Colors.orange, fontWeight: FontWeight.bold)),
                            
                            // --- AFFICHAGE DE LA NOTE (Si elle existe) ---
                            if (currentTicket.rating != null) ...[
                              const SizedBox(height: 20),
                              const Text('NOTE DU CLIENT :', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  ...List.generate(5, (index) {
                                    return Icon(
                                      index < currentTicket.rating! ? Icons.star : Icons.star_border,
                                      color: Colors.amber,
                                      size: 24,
                                    );
                                  }),
                                  if (currentTicket.feedback != null && currentTicket.feedback!.isNotEmpty) ...[
                                    const SizedBox(width: 10),
                                    Expanded(child: Text('"${currentTicket.feedback}"', style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey))),
                                  ]
                                ],
                              ),
                            ],

                            const SizedBox(height: 20),
                            const Text('Statut du ticket :', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: Colors.blue, width: 1.5),
                                color: Colors.blue.withOpacity(0.05),
                              ),
                              child: Center(
                                child: Text(
                                  currentTicket.statut.toUpperCase(),
                                  style: TextStyle(
                                    color: currentTicket.statut == 'Résolu' ? Colors.green : (currentTicket.statut == 'En cours' ? Colors.orange : Colors.blue), 
                                    fontWeight: FontWeight.bold, fontSize: 16
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            
                            Row(
                              children: [
                                const Text('PRIORITÉ : ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                                Text(currentTicket.priorite.toUpperCase(), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: couleurTexteRouge, fontStyle: FontStyle.italic)),
                              ],
                            ),
                            const SizedBox(height: 25),
                            
                            const Text('DESCRIPTION :', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.blue.withOpacity(0.5), width: 1.5),
                                color: Colors.grey[50],
                              ),
                              child: Text(currentTicket.description, style: const TextStyle(fontSize: 15, fontStyle: FontStyle.italic, height: 1.5)),
                            ),

                            if (currentTicket.imageBytes != null) ...[
                              const SizedBox(height: 25),
                              const Text('CAPTURE D\'ÉCRAN :', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.memory(currentTicket.imageBytes!, height: 200, width: double.infinity, fit: BoxFit.cover),
                              ),
                            ],
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // --- BOUTONS D'ACTION ---
                      if (auth.canModifyTickets) ...[
                        if (isUnassigned) ...[
                          if (auth.isAdmin)
                            SizedBox(
                              width: double.infinity, height: 55,
                              child: ElevatedButton.icon(
                                onPressed: () => _afficherListeTechniciens(context, provider, currentTicket.id),
                                icon: const Icon(Icons.assignment_ind, color: Colors.white),
                                label: const Text('Assigner à un technicien', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                              ),
                            ),
                          if (auth.isAdmin) const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity, height: 55,
                            child: ElevatedButton.icon(
                              onPressed: () => provider.assignerTechnicien(currentTicket.id, auth.userName),
                              icon: const Icon(Icons.handshake, color: Colors.white),
                              label: const Text('Prendre en charge moi-même', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                            ),
                          ),
                        ],
                        if (canInteract)
                          SizedBox(
                            width: double.infinity, height: 55,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                                  builder: (context) {
                                    return Padding(
                                      padding: const EdgeInsets.all(20.0),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text('Mettre à jour le statut', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                          const SizedBox(height: 15),
                                          _buildStatutOption(context, provider, currentTicket.id, 'En cours', Colors.orange),
                                          _buildStatutOption(context, provider, currentTicket.id, 'Résolu', Colors.green),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                              icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                              label: const Text('Modifier le statut du ticket', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4F46E5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                            ),
                          ),
                        if (isOtherTech && !auth.isAdmin)
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(15)),
                            child: Row(children: [
                              const Icon(Icons.lock, color: Colors.grey),
                              const SizedBox(width: 10),
                              Expanded(child: Text('Ce ticket est déjà géré par ${currentTicket.technicianName}.', style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
                            ]),
                          )
                      ],

                      // --- BOUTON DE NOTATION POUR LE CLIENT ---
                      if (isClient && currentTicket.statut == 'Résolu' && currentTicket.rating == null)
                        SizedBox(
                          width: double.infinity, height: 55,
                          child: ElevatedButton.icon(
                            onPressed: () => _afficherPopupNotation(provider, currentTicket.id),
                            icon: const Icon(Icons.star, color: Colors.white),
                            label: const Text('Évaluer le service', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                          ),
                        ),
                      
                      const SizedBox(height: 30),
                      
                      // --- ZONE DE DISCUSSION ---
                      const Text('DISCUSSION :', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                      const SizedBox(height: 15),
                      
                      if (currentTicket.messages.isEmpty)
                        Center(child: Text('Aucun message pour le moment.', style: TextStyle(color: Colors.grey[500], fontStyle: FontStyle.italic)))
                      else
                        ...currentTicket.messages.map((msg) {
                          final isMe = msg.senderEmail == auth.userEmail;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Row(
                              mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (!isMe) ...[
                                  CircleAvatar(radius: 14, backgroundColor: Colors.blueGrey, child: Text(msg.senderName[0].toUpperCase(), style: const TextStyle(fontSize: 12, color: Colors.white))),
                                  const SizedBox(width: 8),
                                ],
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: isMe ? const Color(0xFF4F46E5) : Colors.white,
                                      borderRadius: BorderRadius.only(
                                        topLeft: const Radius.circular(16),
                                        topRight: const Radius.circular(16),
                                        bottomLeft: Radius.circular(isMe ? 16 : 0),
                                        bottomRight: Radius.circular(isMe ? 0 : 16),
                                      ),
                                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5, offset: const Offset(0, 2))],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(isMe ? 'Vous (${msg.senderName})' : msg.senderName, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isMe ? Colors.white70 : Colors.blueGrey)),
                                        const SizedBox(height: 4),
                                        Text(msg.text, style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 15)),
                                        const SizedBox(height: 5),
                                        Align(alignment: Alignment.bottomRight, child: Text(msg.time, style: TextStyle(fontSize: 10, color: isMe ? Colors.white70 : Colors.grey))),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              
              // --- INDICATEUR DE FRAPPE ---
              if (showTypingIndicator)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  color: Colors.white,
                  child: Row(
                    children: [
                      const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.grey)),
                      const SizedBox(width: 10),
                      Text('${currentTicket.typingUser} est en train d\'écrire...', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: Colors.grey)),
                    ],
                  ),
                ),

              // --- BARRE DE SAISIE ---
              if (currentTicket.statut == 'Résolu')
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  color: Colors.white,
                  child: const Text('Ce ticket est clôturé.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                )
              else if (isUnassigned && auth.canModifyTickets)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  color: Colors.white,
                  child: const Text('Veuillez assigner ou prendre en charge le ticket pour discuter avec le client.', textAlign: TextAlign.center, style: TextStyle(color: Colors.orange, fontStyle: FontStyle.italic, fontWeight: FontWeight.bold)),
                )
              else if (isOtherTech && !auth.isAdmin)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  color: Colors.white,
                  child: const Text('Vous ne pouvez pas discuter sur un ticket qui ne vous est pas assigné.', textAlign: TextAlign.center, style: TextStyle(color: Colors.red, fontStyle: FontStyle.italic, fontWeight: FontWeight.bold)),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          onChanged: (text) => _gererFrappe(provider, currentTicket.id, text, auth.userName),
                          decoration: InputDecoration(
                            hintText: 'Écrire un message...',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                            filled: true,
                            fillColor: Colors.grey[100],
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      CircleAvatar(
                        backgroundColor: const Color(0xFF4F46E5),
                        radius: 24,
                        child: IconButton(
                          icon: const Icon(Icons.send, color: Colors.white, size: 20),
                          onPressed: () => _envoyerMessage(auth, provider, currentTicket.id),
                        ),
                      ),
                    ],
                  ),
                )
            ],
          ),
        );
      },
    );
  }

  // Fonction pour afficher la liste des techniciens
  void _afficherListeTechniciens(BuildContext context, TicketProvider provider, String ticketId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final authProv = Provider.of<AuthProvider>(context, listen: false);
        
        return StreamBuilder<QuerySnapshot>(
          stream: authProv.getTechniciansStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const SizedBox(height: 200, child: Center(child: Text('Aucun technicien disponible.')));
            }

            final techs = snapshot.data!.docs;

            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Choisir un technicien', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: techs.length,
                      itemBuilder: (context, index) {
                        final data = techs[index].data() as Map<String, dynamic>;
                        final nom = data['name'] ?? 'Inconnu';
                        final email = techs[index].id;

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Colors.indigo.withOpacity(0.1),
                            child: Text(nom[0].toUpperCase(), style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
                          ),
                          title: Text(nom, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(email, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                          onTap: () {
                            provider.assignerTechnicien(ticketId, nom);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Ticket assigné à $nom'), backgroundColor: Colors.green),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatutOption(BuildContext context, TicketProvider provider, String id, String statut, Color color) {
    return ListTile(
      leading: Icon(Icons.circle, color: color, size: 16),
      title: Text(statut, style: const TextStyle(fontWeight: FontWeight.w500)),
      onTap: () {
        provider.modifierStatut(id, statut);
        Navigator.pop(context);
      },
    );
  }
}