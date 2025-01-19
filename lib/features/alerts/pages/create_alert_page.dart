import 'package:crypto_alert/core/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';

class CreateAlertPage extends StatelessWidget {
  const CreateAlertPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 58.0, 16.0, 16.0),
          child: Column(
            children: [
              AppBar(
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
                title: const Text('Crear Alerta'),
                automaticallyImplyLeading: false,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: TextEditingController(),
                hintText: 'Ingrese el título de la alerta',
                labelText: 'Título de la alerta',
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: TextEditingController(),
                hintText: 'Ingrese la descripción de la alerta',
                labelText: 'Descripción de la alerta',
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  // Acción al guardar la alerta
                },
                child: const Text('Guardar Alerta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
