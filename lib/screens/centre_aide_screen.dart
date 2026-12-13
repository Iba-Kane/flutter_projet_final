import 'package:flutter/material.dart';

class CentreAideScreen extends StatelessWidget {
  const CentreAideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Centre d\'aide (FAQ)')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // On passe le 'context' à la fonction ici
          _buildFaqItem(
            context, 
            'Comment créer un ticket ?', 
            'Rendez-vous sur l\'accueil et cliquez sur le bouton vert "Créer un Ticket". Remplissez le formulaire et ajoutez une capture d\'écran si nécessaire.'
          ),
          _buildFaqItem(
            context,
            'Combien de temps pour une réponse ?', 
            'Nos techniciens répondent généralement sous 24 heures ouvrées. Vous pouvez suivre l\'état de votre ticket dans l\'onglet "Mes Tickets".'
          ),
          _buildFaqItem(
            context,
            'Puis-je supprimer un ticket ?', 
            'Oui, allez dans "Mes Tickets" et cliquez sur l\'icône poubelle rouge à côté du ticket que vous souhaitez supprimer.'
          ),
          _buildFaqItem(
            context,
            'Comment modifier le statut d\'un ticket ?', 
            'Ouvrez le ticket dans la liste, puis cliquez sur le bouton bleu "Modifier le statut" en bas de la page.'
          ),
        ],
      ),
    );
  }

  // On ajoute BuildContext context dans les paramètres de la fonction
  Widget _buildFaqItem(BuildContext context, String question, String reponse) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Theme(
        // Maintenant 'context' est reconnu !
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent), 
        child: ExpansionTile(
          iconColor: const Color(0xFF2E5BFF),
          collapsedIconColor: Colors.grey,
          title: Text(question, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Text(reponse, style: TextStyle(color: Colors.grey[700], height: 1.5)),
            )
          ],
        ),
      ),
    );
  }
}