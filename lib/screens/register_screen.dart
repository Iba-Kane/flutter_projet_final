import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_left_panel.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _prenomController = TextEditingController();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _sInscrire() async {
    if (_formKey.currentState!.validate()) {
      if (_passwordController.text != _confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Les mots de passe ne correspondent pas'), backgroundColor: Colors.red));
        return;
      }

      setState(() => _isLoading = true);
      String nomComplet = '${_prenomController.text} ${_nomController.text}';
      
      bool success = await Provider.of<AuthProvider>(context, listen: false).register(
        nomComplet,
        _emailController.text,
        _passwordController.text,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erreur: Cet email est peut-être déjà utilisé'), backgroundColor: Colors.red));
      } else {
        Navigator.pop(context);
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(child: Text('inscription', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.black87))),
                      const SizedBox(height: 40),

                      Row(
                        children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('Prenom', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            const SizedBox(height: 8),
                            TextFormField(controller: _prenomController, decoration: const InputDecoration(hintText: 'votre prenom', filled: true, fillColor: Color(0xFFF0F0F0), border: OutlineInputBorder(borderSide: BorderSide.none)), validator: (v) => v!.isEmpty ? 'Requis' : null),
                          ])),
                          const SizedBox(width: 20),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('nom', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            const SizedBox(height: 8),
                            TextFormField(controller: _nomController, decoration: const InputDecoration(hintText: 'nom', filled: true, fillColor: Color(0xFFF0F0F0), border: OutlineInputBorder(borderSide: BorderSide.none)), validator: (v) => v!.isEmpty ? 'Requis' : null),
                          ])),
                        ],
                      ),
                      const SizedBox(height: 20),

                      const Text('Adresse e-mail', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 8),
                      TextFormField(controller: _emailController, decoration: const InputDecoration(hintText: 'Adresse E-mail', filled: true, fillColor: Color(0xFFF0F0F0), border: OutlineInputBorder(borderSide: BorderSide.none)), validator: (v) => v!.isEmpty || !v.contains('@') ? 'Email invalide' : null),
                      const SizedBox(height: 20),

                      const Text('Mot de passe', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 8),
                      TextFormField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(hintText: 'Mot de passe', prefixIcon: Icon(Icons.lock_outline), filled: true, fillColor: Color(0xFFF0F0F0), border: OutlineInputBorder(borderSide: BorderSide.none)), validator: (v) => v!.length < 6 ? 'Minimum 6 caractères' : null),
                      const SizedBox(height: 20),

                      const Text('Confirmer mot de passe', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 8),
                      TextFormField(controller: _confirmPasswordController, obscureText: true, decoration: const InputDecoration(hintText: 'confirmer le mot de passe', prefixIcon: Icon(Icons.lock_outline), filled: true, fillColor: Color(0xFFF0F0F0), border: OutlineInputBorder(borderSide: BorderSide.none)), validator: (v) => v!.isEmpty ? 'Requis' : null),
                      const SizedBox(height: 40),

                      Center(
                        child: SizedBox(
                          width: 250,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _sInscrire,
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A31FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                            child: _isLoading 
                                ? const CircularProgressIndicator(color: Colors.white) 
                                : const Text('S\'inscrire', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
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