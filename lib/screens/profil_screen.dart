import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart'; // <-- IMPORT LOCALE
import '../theme_notifier.dart';
import 'manage_technicians_screen.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context); // <-- Écoute la langue
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Couleurs adaptatives
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    // Raccourci pour traduire
    String tr(String key) => localeProvider.translate(key);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          // En-tête du profil
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 15, offset: const Offset(0, 5))],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: auth.isAdmin ? Colors.purple : const Color(0xFFA9D1BE),
                  child: Icon(auth.isAdmin ? Icons.admin_panel_settings : Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(auth.userName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor)),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: auth.isAdmin ? Colors.purple.withOpacity(0.1) : Colors.blue.withOpacity(0.1), 
                        borderRadius: BorderRadius.circular(10)
                      ),
                      child: Text(
                        auth.userRole.toUpperCase(), 
                        style: TextStyle(
                          color: auth.isAdmin ? Colors.purple : Colors.blue, 
                          fontSize: 12, 
                          fontWeight: FontWeight.bold
                        )
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 30),
          
          _buildSectionTitle(tr('account_settings'), isDark),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.03), blurRadius: 10, offset: const Offset(0, 5))],
            ),
            child: Column(
              children: [
                _buildListTile(context, Icons.person_outline, tr('personal_info'), Colors.blue, textColor: textColor),
                const Divider(height: 1, indent: 60),
                _buildListTile(context, Icons.notifications_none, tr('notifications'), Colors.orange, textColor: textColor),
                const Divider(height: 1, indent: 60),
                
                // --- BOUTON CHANGEMENT DE LANGUE ---
                _buildListTile(
                  context, 
                  Icons.language, 
                  '${tr('language')} (${localeProvider.locale.languageCode.toUpperCase()})', 
                  Colors.purple, 
                  textColor: textColor,
                  onTap: () {
                    localeProvider.toggleLanguage(); // Change la langue
                  },
                ),
                
                const Divider(height: 1, indent: 60),
                _buildListTile(context, Icons.security, tr('security'), Colors.green, textColor: textColor),
              ],
            ),
          ),

          // --- SECTION ADMIN UNIQUEMENT ---
          if (auth.isAdmin) ...[
            const SizedBox(height: 20),
            _buildSectionTitle(tr('admin'), isDark),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.03), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Column(
                children: [
                  _buildListTile(
                    context,
                    Icons.manage_accounts, 
                    tr('manage_techs'), 
                    Colors.deepPurple,
                    textColor: textColor,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageTechniciansScreen())),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),
          _buildSectionTitle(tr('other'), isDark),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.03), blurRadius: 10, offset: const Offset(0, 5))],
            ),
            child: Column(
              children: [
                // --- BOUTON MODE SOMBRE ---
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: themeNotifier,
                  builder: (context, mode, child) {
                    return SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.indigo.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.dark_mode, color: Colors.indigo, size: 22),
                      ),
                      title: Text(tr('dark_mode'), style: TextStyle(fontWeight: FontWeight.w600, color: textColor)),
                      value: mode == ThemeMode.dark,
                      activeColor: const Color(0xFF4F46E5),
                      onChanged: (val) {
                        themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                      },
                    );
                  }
                ),
                const Divider(height: 1, indent: 60),
                
                // --- BOUTON DÉCONNEXION ---
                _buildListTile(
                  context,
                  Icons.logout, 
                  tr('logout'), 
                  Colors.red, 
                  textColor: Colors.red,
                  onTap: () {
                    Provider.of<AuthProvider>(context, listen: false).logout();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isDark ? Colors.grey[400] : Colors.grey)),
    );
  }

  Widget _buildListTile(BuildContext context, IconData icon, String title, Color iconColor, {Color? textColor, VoidCallback? onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: textColor ?? Colors.black87)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }
}