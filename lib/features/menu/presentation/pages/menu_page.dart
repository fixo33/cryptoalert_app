import 'package:tradevigil/core/routes/app_routes.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';
import 'package:flutter/material.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';
import 'package:tradevigil/shared/presentation/widgets/section_title.dart';
import 'terms_of_service_page.dart';
import 'privacy_policy_page.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FuturisticBackground(
      child: Scaffold(
        // Fondo con gradiente moderno
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SectionTitle(text: 'Menu'),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'Cerrar',
              ),
            ],
          ),
        ),
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.transparent,
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 0.0, vertical: 0.0),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 0.0, vertical: 0.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 16),
                      const SizedBox(height: 8),
                      _MenuItem(
                        icon: Icons.attach_money,
                        text: 'Pricing',
                        onTap: () => NavigatorService.pushNamed(Routes.plans),
                      ),
                      // _MenuItem(
                      //   icon: Icons.help_outline,
                      //   text: 'FAQ',
                      //   onTap: null, // Añadir funcionalidad si es necesario
                      // ),
                      _MenuItem(
                        icon: Icons.mail_outline,
                        text: 'Contact Us',
                        onTap: () => NavigatorService.pushNamed(Routes.contact),
                      ),
                      _MenuItem(
                        icon: Icons.description_outlined,
                        text: 'Terms of Service',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const TermsOfServicePage(),
                          ),
                        ),
                      ),
                      _MenuItem(
                        icon: Icons.privacy_tip_outlined,
                        text: 'Privacy Policy',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const PrivacyPolicyPage(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget reutilizable para cada ítem del menú
class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  const _MenuItem({
    required this.icon,
    required this.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.cyanAccent, size: 28),
      title: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 17,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      // tileColor: Colors.white.withOpacity(0.04),
      hoverColor: Colors.cyanAccent.withOpacity(0.08),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      enabled: onTap != null,
    );
  }
}
