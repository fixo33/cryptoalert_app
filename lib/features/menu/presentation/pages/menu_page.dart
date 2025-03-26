import 'package:crypto_alert/core/routes/app_routes.dart';
import 'package:crypto_alert/core/utils/navigator_service.dart';
import 'package:crypto_alert/features/contact/presentation/pages/contact_us_page.dart';
import 'package:crypto_alert/features/plans/presentation/pages/plans_page.dart';
import 'package:flutter/material.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menú'),
      ),
      body: ListView(
        children: <Widget>[
          ListTile(
            title: const Text('Pricing'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PlansPage()),
              );
            },
          ),
          ListTile(
            title: const Text('FAQ'),
            onTap: null, // Añadir funcionalidad de navegación si es necesario
          ),
          ListTile(
            title: const Text('Contact Us'),
            onTap: () {
              NavigatorService.pushNamed(Routes.contact);
            },
          ),
          ListTile(
            title: const Text('Terms of Service'),
            onTap: null, // Añadir funcionalidad de navegación si es necesario
          ),
          ListTile(
            title: const Text('Privacy Policy'),
            onTap: null, // Añadir funcionalidad de navegación si es necesario
          ),
        ],
      ),
    );
  }
}
