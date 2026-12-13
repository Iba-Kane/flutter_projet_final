import 'package:flutter/material.dart';

// Cette variable globale retient l'onglet actif (0=Accueil, 1=Tickets, 2=Aide, 3=Profil)
final ValueNotifier<int> ongletActif = ValueNotifier<int>(0);