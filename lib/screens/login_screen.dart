import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_left_panel.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false; // <-- UTILISÉ PLUS BAS

  Future<void> _seConnecter() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final auth = Provider.of<AuthProvider>(context, listen: false);
      bool success = await auth.login(_emailController.text, _passwordController.text);

      // Vérification importante après le await
      if (!mounted) return; 
      
      setState(() => _isLoading = false);

      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email ou mot de passe incorrect'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          if (MediaQuery.of(context).size.width > 800)
            const Expanded(flex: 2, child: AuthLeftPanel()),
          
          Expanded(
            flex: 3,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 80.0, vertical: 40.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text('connexion', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.black87)),
                      const SizedBox(height: 50),

                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(hintText: 'Adresse E-mail', prefixIcon: Icon(Icons.email_outlined, color: Colors.black54), filled: true, fillColor: Color(0xFFF0F0F0), border: OutlineInputBorder(borderSide: BorderSide.none), enabledBorder: OutlineInputBorder(borderSide: BorderSide.none)),
                        validator: (v) => v!.isEmpty || !v.contains('@') ? 'Email invalide' : null,
                      ),
                      const SizedBox(height: 20),

                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(hintText: 'Mot de passe', prefixIcon: Icon(Icons.lock_outline, color: Colors.black54), filled: true, fillColor: Color(0xFFF0F0F0), border: OutlineInputBorder(borderSide: BorderSide.none), enabledBorder: OutlineInputBorder(borderSide: BorderSide.none)),
                        validator: (v) => v!.length < 6 ? 'Minimum 6 caractères' : null, // Firebase exige 6 caractères min
                      ),
                      const SizedBox(height: 40),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          // Désactive le bouton si en cours de chargement
                          onPressed: _isLoading ? null : _seConnecter, 
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A31FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                          child: _isLoading 
                              // Affiche un cercle de chargement
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('Se connecter', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),

                      TextButton(onPressed: () {}, child: const Text('Mot de passe oubliee ?', style: TextStyle(color: Color(0xFF0A31FF), fontSize: 16))),
                      const SizedBox(height: 40),

                      SizedBox(
                        width: 250,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen())),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFCDD2DF), foregroundColor: const Color(0xFF031063), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)), elevation: 0),
                          child: const Text('creer un compte', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}