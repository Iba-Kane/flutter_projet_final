import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart'; // Requis pour l'app secondaire
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? _user;
  String _userName = '';
  String _userRole = 'user';

  bool get isLoggedIn => _user != null;
  String get userName => _userName;
  String get userEmail => _user?.email ?? '';
  String get userRole => _userRole;
  bool get canModifyTickets => _userRole == 'admin' || _userRole == 'technician';
  bool get isAdmin => _userRole == 'admin';

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) async {
      _user = user;
      if (user != null) {
        // On précise le type pour éviter d'autres avertissements
        DocumentSnapshot<Map<String, dynamic>> doc = 
            await _db.collection('users').doc(user.email).get();
        
        if (doc.exists) {
          _userName = doc.data()?['name'] ?? 'Utilisateur';
          _userRole = doc.data()?['role'] ?? 'user';
        }
      } else {
        _userName = '';
        _userRole = 'user';
      }
      notifyListeners();
    });
  }

  Future<bool> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> register(String name, String email, String password, {bool isAdmin = false}) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await _db.collection('users').doc(email).set({
        'name': name,
        'role': isAdmin ? 'admin' : 'user',
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // Fonction corrigée pour ajouter un technicien SANS déconnecter l'admin
  Future<bool> addTechnician(String name, String email, String password) async {
    try {
      // 1. On crée une instance secondaire de Firebase pour ne pas toucher à la session de l'admin
      FirebaseApp secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: Firebase.app().options,
      );
      
      // 2. On crée l'utilisateur dans cette instance secondaire
      FirebaseAuth authSecondaire = FirebaseAuth.instanceFor(app: secondaryApp);
      await authSecondaire.createUserWithEmailAndPassword(email: email, password: password);
      
      // 3. On déconnecte l'instance secondaire (propreté)
      await authSecondaire.signOut();

      // 4. On sauvegarde le rôle du technicien dans la base de données
      await _db.collection('users').doc(email).set({
        'name': name,
        'role': 'technician',
      });
      
      return true;
    } catch (e) {
      print('Erreur ajout technicien: $e');
      return false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

   // Récupérer la liste des techniciens en temps réel
  Stream<QuerySnapshot> getTechniciansStream() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'technician')
        .snapshots();
  }
}