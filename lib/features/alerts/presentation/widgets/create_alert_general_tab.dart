import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/styles/styles.dart';
import 'package:crypto_alert/core/widgets/custom_dropdown_button_form_field.dart';
import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';
import 'package:crypto_alert/core/widgets/custom_text_field.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alert_form_bloc/alert_form_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreateAlertGeneralTab extends StatefulWidget {
  const CreateAlertGeneralTab({super.key});

  @override
  State<CreateAlertGeneralTab> createState() => _CreateAlertGeneralTabState();
}

class _CreateAlertGeneralTabState extends State<CreateAlertGeneralTab> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AlertFormBloc, AlertFormState>(
      builder: (context, state) {
        final selectedType = state.selectedType;
        print('Selected type: $selectedType');

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            _buildBrokerSection(),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSymbolsSection(selectedType),
                    const SizedBox(height: 10),
                    BlocSelector<AlertFormBloc, AlertFormState, String?>(
                      selector: (state) => state.selectedSymbol,
                      builder: (context, selectedSymbol) {
                        return Text(
                          'Precio actual: \$${getCurrentPrice(selectedSymbol ?? 'BTCUSD')}',
                          style: const TextStyle(color: Colors.white),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildAlertTypeSection(selectedType),
                    const SizedBox(height: 20),
                    _buildConditionSection(selectedType),
                    const SizedBox(height: 20),
                    if (selectedType == AlertType.PERCENTAGE)
                      _buildPercentageInputSection(),
                    if (selectedType != AlertType.PERCENTAGE &&
                        selectedType != AlertType.EMA &&
                        selectedType != AlertType.VOLUME)
                      _buildDefaultInputField(),
                    const SizedBox(height: 20),
                    _buildActivationSection(selectedType),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  Widget _buildBrokerSection() {
    return BlocSelector<AlertFormBloc, AlertFormState, String>(
        selector: (state) => state.selectedBroker,
        builder: (context, selectedBroker) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Broker', style: TextStyle(color: Colors.white)),
              const SizedBox(height: 5),
              CustomDropdownButtonFormField<String>(
                decoration: dropdownDecoration,
                dropdownColor: const Color(0xFF424242),
                value: selectedBroker,
                items: ['Binance', 'Coinbase', 'Kraken', 'Bitfinex']
                    .map((String value) => DropdownMenuItem<String>(
                          value: value,
                          child: Text(value,
                              style: const TextStyle(color: Colors.white)),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    context
                        .read<AlertFormBloc>()
                        .add(BrokerChangedEvent(value));
                  }
                },
              ),
            ],
          );
        });
  }

  Widget _buildSymbolsSection(AlertType? selectedType) {
    final List<Map<String, String>> simbolos = [
      {'symbol': 'BTCUSD', 'image': 'assets/images/btc.png'},
      {'symbol': 'ETHUSD', 'image': 'assets/images/eth.png'},
    ];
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Símbolos', style: TextStyle(color: Colors.white)),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: BlocSelector<AlertFormBloc, AlertFormState, String?>(
                  selector: (state) => state.selectedSymbol,
                  builder: (context, selectedSymbol) {
                    return CustomDropdownButtonFormField<String>(
                      decoration: dropdownDecoration,
                      dropdownColor: const Color(0xFF424242),
                      value: selectedSymbol,
                      items: simbolos.map((Map<String, String> value) {
                        return DropdownMenuItem<String>(
                          value: value['symbol']!,
                          child: Row(
                            children: [
                              Image.asset(
                                value['image']!,
                                width: 24,
                                height: 24,
                              ),
                              const SizedBox(width: 10),
                              Text(value['symbol']!,
                                  style: const TextStyle(color: Colors.white)),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          context
                              .read<AlertFormBloc>()
                              .add(SymbolChangedEvent(value));
                        }
                      },
                    );
                  }),
            ),
            if (selectedType != AlertType.PRICE) ...[
              const SizedBox(width: 10),
              SizedBox(
                width: 90,
                child: BlocSelector<AlertFormBloc, AlertFormState, String?>(
                    selector: (state) => state.selectedInterval,
                    builder: (context, selectedInterval) {
                      return CustomDropdownButtonFormField<String>(
                        decoration: dropdownDecoration,
                        dropdownColor: const Color(0xFF424242),
                        value: selectedInterval,
                        items: timeIntervals.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value,
                                style: const TextStyle(color: Colors.white)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          // Puede despachar otro evento de intervalo si lo requiere
                          context
                              .read<AlertFormBloc>()
                              .add(IntervalChangedEvent(value ?? '1h'));
                        },
                      );
                    }),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildAlertTypeSection(AlertType? selectedType) {
    final List<AlertType> tipos = [
      AlertType.PRICE,
      AlertType.PERCENTAGE,
      AlertType.VOLUME,
      AlertType.RSI,
      AlertType.EMA,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tipo', style: TextStyle(color: Colors.white)),
        const SizedBox(height: 5),
        CustomDropdownButtonFormField<AlertType>(
          decoration: dropdownDecoration,
          dropdownColor: const Color(0xFF424242),
          value: selectedType,
          items: tipos.map((AlertType value) {
            return DropdownMenuItem<AlertType>(
              value: value,
              child: Text(value.label,
                  style: const TextStyle(color: Colors.white)),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              context.read<AlertFormBloc>().add(AlertTypeChangedEvent(value));
            }
          },
        ),
        if (selectedType == AlertType.EMA || selectedType == AlertType.RSI)
          BlocSelector<AlertFormBloc, AlertFormState, TextEditingController?>(
              selector: (state) => state.indicatorValueController,
              builder: (context, controller) {
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Periodos',
                          style: TextStyle(color: Colors.white)),
                      const SizedBox(height: 5),
                      CustomTextField(
                        controller: controller ?? TextEditingController(),
                        hintText: 'Ingrese los periodos',
                      ),
                    ],
                  ),
                );
              }),
      ],
    );
  }

  Widget _buildConditionSection(AlertType? selectedType) {
    final List<int> volumeIncrements = [
      ...List<int>.generate(9, (index) => index + 2),
      ...List<int>.generate(5, (index) => (index + 3) * 5)
    ];

    final List<AlertConditionType> availableConditions =
        alertTypeConditionMap[selectedType] ?? AlertConditionType.values;

    if (selectedType == AlertType.VOLUME) {
      return BlocSelector<AlertFormBloc, AlertFormState, String?>(
        selector: (state) => state.selectedVolume,
        builder: (context, selectedVolumeIncrement) {
          return CustomDropdownButtonFormField<String>(
            decoration: dropdownDecoration,
            dropdownColor: const Color(0xFF424242),
            value: selectedVolumeIncrement,
            items: volumeIncrements.map((int value) {
              return DropdownMenuItem<String>(
                value: '${value}x',
                child: Text('${value}x',
                    style: const TextStyle(color: Colors.white)),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                context.read<AlertFormBloc>().add(VolumeChangedEvent(value));
              }
            },
          );
        },
      );
    } else if (selectedType == AlertType.PERCENTAGE) {
      return BlocSelector<AlertFormBloc, AlertFormState, AlertConditionType?>(
        selector: (state) => state.selectedCondition,
        builder: (context, selectedAlertCondition) {
          return CustomDropdownButtonFormField<AlertConditionType>(
            decoration: dropdownDecoration,
            dropdownColor: const Color(0xFF424242),
            value: selectedAlertCondition ?? availableConditions.first,
            items: availableConditions.map((AlertConditionType value) {
              return DropdownMenuItem<AlertConditionType>(
                value: value,
                child: Text(value.label,
                    style: const TextStyle(color: Colors.white)),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                context.read<AlertFormBloc>().add(ConditionChangedEvent(value));
              }
            },
          );
        },
      );
    } else {
      return BlocSelector<AlertFormBloc, AlertFormState, AlertConditionType?>(
        selector: (state) => state.selectedCondition,
        builder: (context, selectedAlertCondition) {
          return CustomDropdownButtonFormField<AlertConditionType>(
            decoration: dropdownDecoration,
            dropdownColor: const Color(0xFF424242),
            value: selectedAlertCondition ?? availableConditions.first,
            items: availableConditions.map((AlertConditionType value) {
              return DropdownMenuItem<AlertConditionType>(
                value: value,
                child: Text(value.label,
                    style: const TextStyle(color: Colors.white)),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                context.read<AlertFormBloc>().add(ConditionChangedEvent(value));
              }
            },
          );
        },
      );
    }
  }

  Widget _buildPercentageInputSection() {
    return Row(
      children: [
        Expanded(
          child: BlocSelector<AlertFormBloc, AlertFormState,
              TextEditingController?>(
            selector: (state) => state.conditionValueController,
            builder: (context, controller) {
              return CustomTextField(
                controller: controller ?? TextEditingController(),
                hintText: '1.00',
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        const Text('% en', style: TextStyle(color: Colors.white)),
        const SizedBox(width: 10),
        Expanded(
          child: BlocSelector<AlertFormBloc, AlertFormState,
              TextEditingController?>(
            selector: (state) => state.conditionValue2Controller,
            builder: (context, controller) {
              return CustomTextField(
                controller: controller ?? TextEditingController(),
                hintText: '1',
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        const Text('barra', style: TextStyle(color: Colors.white)),
      ],
    );
  }

  Widget _buildDefaultInputField() {
    return BlocSelector<AlertFormBloc, AlertFormState, TextEditingController?>(
        selector: (state) => state.conditionValueController,
        builder: (context, controller) {
          return CustomTextField(
            controller: controller ?? TextEditingController(),
            hintText: 'Ingrese el valor',
          );
        });
  }

  Widget _buildActivationSection(AlertType? selectedType) {
    return BlocSelector<AlertFormBloc, AlertFormState, String?>(
        selector: (state) => state.selectedActivation,
        builder: (context, selectedActivation) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Activación', style: TextStyle(color: Colors.white)),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ChoiceChip(
                    label: const Text('Sólo una vez',
                        style: TextStyle(color: Colors.white)),
                    selected: selectedActivation == 'Once',
                    onSelected: selectedType == AlertType.PRICE
                        ? null
                        : (bool selected) {
                            if (selected) {
                              context
                                  .read<AlertFormBloc>()
                                  .add(ActivationChangedEvent('Once'));
                            }
                          },
                    backgroundColor: const Color(0xFF616161),
                    selectedColor: const Color(0xFF424242),
                  ),
                  if (selectedType != AlertType.PRICE)
                    ChoiceChip(
                      label: const Text('Al cierre de barra',
                          style: TextStyle(color: Colors.white)),
                      selected: selectedActivation == 'CloseBar',
                      onSelected: (bool selected) {
                        if (selected) {
                          context
                              .read<AlertFormBloc>()
                              .add(ActivationChangedEvent('CloseBar'));
                        }
                      },
                      backgroundColor: const Color(0xFF616161),
                      selectedColor: const Color(0xFF424242),
                    ),
                ],
              ),
            ],
          );
        });
  }

  String getCurrentPrice(String symbol) {
    // Aquí puedes agregar la lógica para obtener el precio actual del símbolo seleccionado.
    // Por ahora, devolveremos un valor ficticio.
    return '50000.00';
  }
}
