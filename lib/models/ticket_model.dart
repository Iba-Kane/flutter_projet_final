import 'dart:convert';
import 'dart:typed_data';

class Message {
  final String text;
  final String senderEmail;
  final String senderName;
  final String time;

  Message({
    required this.text,
    required this.senderEmail,
    required this.senderName,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'senderEmail': senderEmail,
    'senderName': senderName,
    'time': time,
  };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    text: json['text'] ?? '',
    senderEmail: json['senderEmail'] ?? 'inconnu@test.com',
    senderName: json['senderName'] ?? 'Inconnu',
    time: json['time'] ?? '00:00',
  );
}

class Ticket {
  final String id;
  final String sujet;
  final String description;
  final String priorite;
  String statut; 
  final String date;
  final Uint8List? imageBytes;
  final String creatorEmail;
  String? technicianName;
  List<Message> messages;
  String? typingUser;
  
  // --- NOUVEAUX CHAMPS POUR LA NOTATION ---
  int? rating; 
  String? feedback; 

  Ticket({
    required this.id,
    required this.sujet,
    required this.description,
    required this.priorite,
    this.statut = 'En attente',
    required this.date,
    this.imageBytes,
    required this.creatorEmail,
    this.technicianName,
    this.messages = const [],
    this.typingUser,
    this.rating,    // <-- Ajouté
    this.feedback,  // <-- Ajouté
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'sujet': sujet,
    'description': description,
    'priorite': priorite,
    'statut': statut,
    'date': date,
    'imageBytes': imageBytes != null ? base64Encode(imageBytes!) : null,
    'creatorEmail': creatorEmail,
    'technicianName': technicianName,
    'messages': messages.map((m) => m.toJson()).toList(),
    'typingUser': typingUser,
    'rating': rating,     // <-- Ajouté
    'feedback': feedback, // <-- Ajouté
  };

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
    id: json['id'],
    sujet: json['sujet'],
    description: json['description'],
    priorite: json['priorite'],
    statut: json['statut'],
    date: json['date'],
    imageBytes: json['imageBytes'] != null ? base64Decode(json['imageBytes']) : null,
    creatorEmail: json['creatorEmail'] ?? 'Inconnu',
    technicianName: json['technicianName'],
    messages: (json['messages'] as List<dynamic>? ?? [])
        .map((m) => Message.fromJson(Map<String, dynamic>.from(m)))
        .toList(),
    typingUser: json['typingUser'],
    rating: json['rating'],     // <-- Ajouté
    feedback: json['feedback'], // <-- Ajouté
  );
}