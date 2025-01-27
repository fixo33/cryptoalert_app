import 'package:crypto_alert/core/styles/styles.dart';
import 'package:crypto_alert/core/widgets/custom_dropdown_button_form_field.dart';
import 'package:crypto_alert/core/enums/alert_enums.dart';
import 'package:crypto_alert/core/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';

class CreateAlertGeneralTab extends StatefulWidget {
  const CreateAlertGeneralTab({Key? key}) : super(key: key);

  @override
  State<CreateAlertGeneralTab> createState() => _CreateAlertGeneralTabState();
}

class _CreateAlertGeneralTabState extends State<CreateAlertGeneralTab> {
  AlertType? selectedCondition = AlertType.PRICE;
  String selectedActivation = 'Sólo una vez';
  Map<String, String>? selectedSymbol;
  String? selectedBroker = 'Binance';

  @override
  Widget build(BuildContext context) {
    final List<String> brokers = ['Binance', 'Coinbase', 'Kraken', 'Bitfinex'];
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
      // AlertConditionType.ENTERING_CHANNEL,
      // AlertConditionType.EXITING_CHANNEL,
      AlertConditionType.UPWARD_MOVEMENT,
      AlertConditionType.DOWNWARD_MOVEMENT,
    ];

    final List<int> volumeIncrements = [
      ...List<int>.generate(9, (index) => index + 2),
      ...List<int>.generate(5, (index) => (index + 3) * 5)
    ];

    final List<String> percentageConditions = [
      'goes up',
      'goes down',
      'changes'
    ];

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text(
            'Broker',
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 5),
          CustomDropdownButtonFormField<String>(
            decoration: dropdownDecoration,
            dropdownColor: const Color(0xFF424242),
            value: selectedBroker,
            items: brokers.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value, style: const TextStyle(color: Colors.white)),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedBroker = value;
              });
            },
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
                        child:
                            CustomDropdownButtonFormField<Map<String, String>>(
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
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedSymbol = value;
                            });
                          },
                        ),
                      ),
                      if (selectedCondition != AlertType.PRICE) ...[
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 90,
                          child: CustomDropdownButtonFormField<String>(
                            decoration: dropdownDecoration,
                            dropdownColor: const Color(0xFF424242),
                            value: timeIntervals.first,
                            items: timeIntervals.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value,
                                    style:
                                        const TextStyle(color: Colors.white)),
                              );
                            }).toList(),
                            onChanged: (value) {},
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (selectedSymbol != null)
                    Text(
                      'Precio actual: \$${getCurrentPrice(selectedSymbol!['symbol']!)}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                                      style:
                                          const TextStyle(color: Colors.white)),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedCondition = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      if (selectedCondition == AlertType.EMA ||
                          selectedCondition == AlertType.RSI) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Periodos',
                                style: TextStyle(color: Colors.white),
                              ),
                              const SizedBox(height: 5),
                              CustomTextField(
                                controller: TextEditingController(
                                    text: selectedCondition == AlertType.RSI
                                        ? '14'
                                        : '20'),
                                hintText: 'Ingrese los periodos',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Condición',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 5),
                  if (selectedCondition == AlertType.VOLUME) ...[
                    CustomDropdownButtonFormField<int>(
                      decoration: dropdownDecoration,
                      dropdownColor: const Color(0xFF424242),
                      value: volumeIncrements.first,
                      items: volumeIncrements.map((int value) {
                        return DropdownMenuItem<int>(
                          value: value,
                          child: Text('${value}x',
                              style: const TextStyle(color: Colors.white)),
                        );
                      }).toList(),
                      onChanged: (value) {},
                    ),
                  ] else if (selectedCondition == AlertType.PERCENTAGE) ...[
                    CustomDropdownButtonFormField<String>(
                      decoration: dropdownDecoration,
                      dropdownColor: const Color(0xFF424242),
                      value: percentageConditions.first,
                      items: percentageConditions.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value,
                              style: const TextStyle(color: Colors.white)),
                        );
                      }).toList(),
                      onChanged: (value) {},
                    ),
                  ] else ...[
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
                  ],
                  const SizedBox(height: 20),
                  if (selectedCondition == AlertType.PERCENTAGE) ...[
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                              controller: TextEditingController(),
                              hintText: '1.00'),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          '% en',
                          style: TextStyle(color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                              controller: TextEditingController(),
                              hintText: '1'),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'barra',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (selectedCondition != AlertType.PERCENTAGE &&
                      selectedCondition != AlertType.EMA &&
                      selectedCondition != AlertType.VOLUME) ...[
                    CustomTextField(
                        controller: TextEditingController(),
                        hintText: 'Ingrese el valor'),
                    const SizedBox(height: 5),
                  ],
                  const SizedBox(height: 20),
                  const Text(
                    'Activación',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      ChoiceChip(
                        label: Text('Sólo una vez',
                            style: TextStyle(
                                color: /* selectedCondition == AlertType.PRICE
                                    ? Colors.black
                                    :  */
                                    Colors.white)),
                        selected: selectedActivation == 'Sólo una vez',
                        onSelected: selectedCondition == AlertType.PRICE
                            ? null
                            : (bool selected) {
                                setState(() {
                                  selectedActivation = 'Sólo una vez';
                                });
                              },
                        backgroundColor: const Color(0xFF616161),
                        selectedColor: const Color(0xFF424242),
                      ),
                      if (selectedCondition != AlertType.PRICE)
                        ChoiceChip(
                          label: const Text('Al cierre de barra',
                              style: TextStyle(color: Colors.white)),
                          selected: selectedActivation == 'Al cierre de barra',
                          onSelected: (bool selected) {
                            setState(() {
                              selectedActivation = 'Al cierre de barra';
                            });
                          },
                          backgroundColor: const Color(0xFF616161),
                          selectedColor: const Color(0xFF424242),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  String getCurrentPrice(String symbol) {
    // Aquí puedes agregar la lógica para obtener el precio actual del símbolo seleccionado.
    // Por ahora, devolveremos un valor ficticio.
    return '50000.00';
  }
}
