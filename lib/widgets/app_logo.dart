import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppLogo extends StatelessWidget {
  final bool isDark; // Permet de changer la couleur du texte si le fond est sombre

  const AppLogo({super.key, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // L'icône dans un joli carré dégradé
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)], // Le même dégradé que l'accueil
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4F46E5).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.support_agent, // Icône d'agent de support
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        
        // Le texte stylisé
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'IB',
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.w900, // Très gras
                color: isDark ? Colors.white : const Color(0xFF1E293B),
                height: 1,
              ),
            ),
            Text(
              'HELPDESK',
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.0, // Espacement des lettres pour faire "moderne"
                color: isDark ? Colors.white70 : const Color(0xFF4F46E5), // Bleu indigo
                height: 1.2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}