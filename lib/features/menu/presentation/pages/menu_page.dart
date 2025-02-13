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
            title: Text('FAQ'),
            onTap: null, // Añadir funcionalidad de navegación si es necesario
          ),
          ListTile(
            title: Text('Contact Us'),
            onTap: null, // Añadir funcionalidad de navegación si es necesario
          ),
          ListTile(
            title: Text('Terms of Service'),
            onTap: null, // Añadir funcionalidad de navegación si es necesario
          ),
          ListTile(
            title: Text('Privacy Policy'),
            onTap: null, // Añadir funcionalidad de navegación si es necesario
          ),
        ],
      ),
    );
  }
}
