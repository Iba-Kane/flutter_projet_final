import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ticket_model.dart';

class TicketProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot> getTicketsStream() {
    return _db.collection('tickets').snapshots();
  }

  Future<void> ajouterTicket(Ticket ticket) async {
    await _db.collection('tickets').doc(ticket.id).set(ticket.toJson());
  }

  Future<void> supprimerTicket(String id) async {
    await _db.collection('tickets').doc(id).delete();
  }

  Future<void> modifierStatut(String id, String nouveauStatut) async {
    await _db.collection('tickets').doc(id).update({'statut': nouveauStatut});
  }

  Future<void> assignerTechnicien(String id, String nomTechnicien) async {
    await _db.collection('tickets').doc(id).update({
      'technicianName': nomTechnicien,
      'statut': 'En cours'
    });
  }

  Future<void> ajouterMessage(String ticketId, Message message) async {
    await _db.collection('tickets').doc(ticketId).update({
      'messages': FieldValue.arrayUnion([message.toJson()]),
      'typingUser': null,
    });
  }

  Future<void> setTypingStatus(String ticketId, String? userName) async {
    await _db.collection('tickets').doc(ticketId).update({
      'typingUser': userName,
    });
  }

  // --- NOUVEAU : Enregistrer la note du client ---
  Future<void> noterTicket(String ticketId, int rating, String feedback) async {
    await _db.collection('tickets').doc(ticketId).update({
      'rating': rating,
      'feedback': feedback,
    });
  }
}