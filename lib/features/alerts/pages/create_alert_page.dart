import 'package:crypto_alert/core/styles/styles.dart';
import 'package:crypto_alert/core/widgets/custom_dropdown_button_form_field.dart';
import 'package:crypto_alert/core/enums/alert_enums.dart';
import 'package:flutter/material.dart';

class CreateAlertPage extends StatefulWidget {
  CreateAlertPage({super.key});

  @override
  _CreateAlertPageState createState() => _CreateAlertPageState();
}

class _CreateAlertPageState extends State<CreateAlertPage> {
  AlertType? selectedCondition = AlertType.PRICE;
  final List<String> timeIntervals = [
    '1m',
    '3m',
    '5m',
    '10m',
    '15m',
    '30m',
    '1h',
    '2h',
    '3h',
    '4h',
    '6h',
    '12h',
    '1d',
    '3d',
    '1w',
    '1M'
  ];

  final List<AlertType> condiciones = [
    AlertType.PRICE,
    AlertType.PERCENTAGE,
    AlertType.VOLUME,
    AlertType.RSI,
    AlertType.EMA,
  ];

  final List<Map<String, String>> simbolos = [
    {'symbol': 'BTCUSD', 'image': 'assets/images/btc.png'},
    {'symbol': 'ETHUSD', 'image': 'assets/images/eth.png'},
  ];

  final List<AlertConditionType> alertConditions = [
    AlertConditionType.CROSS_UP,
    AlertConditionType.CROSS_DOWN,
    AlertConditionType.GREATER_THAN,
    AlertConditionType.LESS_THAN,
    AlertConditionType.ENTERING_CHANNEL,
    AlertConditionType.EXITING_CHANNEL,
    AlertConditionType.UPWARD_MOVEMENT,
    AlertConditionType.DOWNWARD_MOVEMENT,
    AlertConditionType.UPWARD_PERCENTAGE_MOVEMENT,
    AlertConditionType.PERCENTAGE_MOVEMENT,
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFF303030),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 58.0, 16.0, 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppBar(
                backgroundColor: const Color(0xFF303030),
                title: const Text(
                  'Crear Alerta',
                  style: TextStyle(color: Colors.white),
                ),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF424242),
                    ),
                    child: const Text('General',
                        style: TextStyle(color: Colors.white)),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF424242),
                    ),
                    child: const Text('Notificaciones',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Símbolos',
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: CustomDropdownButtonFormField<
                                Map<String, String>>(
                              decoration: dropdownDecoration,
                              dropdownColor: const Color(0xFF424242),
                              value: simbolos.first,
                              items: simbolos.map((Map<String, String> value) {
                                return DropdownMenuItem<Map<String, String>>(
                                  value: value,
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        value['image']!,
                                        width: 24,
                                        height: 24,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        value['symbol']!,
                                        style: const TextStyle(
                                            color: Colors.white),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {},
                            ),
                          ),
                          if (selectedCondition != AlertType.PRICE) ...[
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 90,
                              child: DropdownButtonFormField<String>(
                                decoration: dropdownDecoration,
                                dropdownColor: const Color(0xFF424242),
                                value: timeIntervals.first,
                                items: timeIntervals.map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value,
                                        style: const TextStyle(
                                            color: Colors.white)),
                                  );
                                }).toList(),
                                onChanged: (value) {},
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Tipo',
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 5),
                      CustomDropdownButtonFormField<AlertType>(
                        decoration: dropdownDecoration,
                        dropdownColor: const Color(0xFF424242),
                        value: condiciones.first,
                        items: condiciones.map((AlertType value) {
                          return DropdownMenuItem<AlertType>(
                            value: value,
                            child: Text(value.label,
                                style: const TextStyle(color: Colors.white)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedCondition = value;
                          });
                        },
                      ),
                      const SizedBox(height: 20),
                      if (selectedCondition == AlertType.PERCENTAGE) ...[
                        const Text(
                          'Valor del Porcentaje',
                          style: TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 5),
                        TextField(
                          decoration: textFieldDecoration.copyWith(
                              hintText: 'Ingrese el valor del porcentaje'),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Valor en Barra',
                          style: TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 5),
                        TextField(
                          decoration: textFieldDecoration.copyWith(
                              hintText: 'Ingrese el valor en barra'),
                        ),
                        const SizedBox(height: 20),
                      ],
                      const Text(
                        'Condición',
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 5),
                      CustomDropdownButtonFormField<AlertConditionType>(
                        decoration: dropdownDecoration,
                        dropdownColor: const Color(0xFF424242),
                        value: alertConditions.first,
                        items: alertConditions.map((AlertConditionType value) {
                          return DropdownMenuItem<AlertConditionType>(
                            value: value,
                            child: Text(value.label,
                                style: const TextStyle(color: Colors.white)),
                          );
                        }).toList(),
                        onChanged: (value) {},
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        decoration: textFieldDecoration.copyWith(
                            hintText: 'Ingrese el valor'),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Activación',
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF616161),
                            ),
                            child: const Text('Sólo una vez'),
                          ),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF616161),
                            ),
                            child: const Text('Todo el tiempo'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Vencimiento',
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 5),
                      TextField(
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFF424242),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(5.0),
                            borderSide: BorderSide.none,
                          ),
                          hintText: '18 de febrero de 2025, 00:12',
                          hintStyle: const TextStyle(color: Colors.white),
                          enabled: false,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF44336),
                    ),
                    child: const Text('Eliminar'),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF616161),
                    ),
                    child: const Text('Cancelar'),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      // color: Colors.white,
                      backgroundColor: const Color(0xFF303030),
                    ),
                    child: const Text('Guardar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
