import 'package:tradevigil/core/styles/styles.dart';
import 'package:tradevigil/core/widgets/custom_dropdown_button_form_field.dart';
import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';
import 'package:tradevigil/core/widgets/custom_text_field.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alert_form_bloc/alert_form_bloc.dart';
import 'package:tradevigil/features/brokers/presentation/widgets/broker_dropdown.dart';
import 'package:tradevigil/features/pairs/presentation/bloc/pair_select_options_cubit.dart';
import 'package:tradevigil/features/pairs/presentation/widgets/pair_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/features/alerts/domain/constants/active_alert_templates.dart';
import 'package:tradevigil/core/utils/number_format_utils.dart';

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
                    _buildAlertFormBody(selectedType),
                    const SizedBox(height: 20),
                    _buildAlertExplanation(state),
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

  Widget _buildAlertFormBody(AlertType? selectedType) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSymbolsSection(selectedType),
        const SizedBox(height: 20),
        _buildAlertTypeSection(selectedType),
        const SizedBox(height: 20),
        _buildConditionSection(selectedType),
        const SizedBox(height: 20),
        BlocSelector<AlertFormBloc, AlertFormState, TextEditingController?>(
            selector: (state) => state.indicatorValueController,
            builder: (context, idController) {
              print(
                  'DEBUG: idController hash: \\\\${idController?.hashCode}, value: \\\\${idController?.text}');
              return (selectedType == AlertType.EMA ||
                      selectedType == AlertType.RSI)
                  ? Padding(
                      padding: const EdgeInsets.only(top: 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text('Periods',
                                  style: TextStyle(color: Colors.white)),
                              const SizedBox(width: 5),
                              Tooltip(
                                message: selectedType == AlertType.EMA
                                    ? "EMA calculations are based on the closing price of each candle in the selected interval."
                                    : "RSI calculations are based on the closing price of each candle in the selected interval.",
                                child: Icon(Icons.info_outline,
                                    color: Colors.white70, size: 18),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          CustomTextField(
                            controller: idController ?? TextEditingController(),
                            hintText: 'Enter periods',
                            onlyDecimal: true,
                            onChanged: (value) {
                              context.read<AlertFormBloc>().add(
                                    IndicatorValueChangedEvent(
                                      value,
                                    ),
                                  );
                            },
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    )
                  : const SizedBox.shrink();
            }),
        if (selectedType == AlertType.PERCENTAGE)
          _buildPercentageInputSection(),
        if (selectedType != AlertType.PERCENTAGE &&
            selectedType != AlertType.EMA &&
            selectedType != AlertType.VOLUME)
          _buildDefaultInputField(),
        const SizedBox(height: 20),
        _buildPersistentSection(),
        // _buildActivationSection(selectedType),
      ],
    );
  }

  Widget _buildPersistentSection() {
    return BlocSelector<AlertFormBloc, AlertFormState, bool>(
      selector: (state) => state.persistent,
      builder: (context, persistent) {
        return SwitchListTile(
          title: const Text('Persistent alert',
              style: TextStyle(color: Colors.white)),
          value: persistent,
          onChanged: (value) {
            context.read<AlertFormBloc>().add(PersistentChangedEvent(value));
          },
          activeColor: Colors.cyanAccent,
          inactiveThumbColor: Colors.grey,
          contentPadding: EdgeInsets.zero,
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
              BrokerDropdown(
                selectedBroker: selectedBroker,
                onChanged: (broker) {
                  context
                      .read<AlertFormBloc>()
                      .add(BrokerChangedEvent(broker?.value ?? ''));
                  context
                      .read<PairSelectOptionsCubit>()
                      .loadPairs(broker?.value ?? '');
                },
              ),
            ],
          );
        });
  }

  Widget _buildSymbolsSection(AlertType? selectedType) {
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
        const Text('Symbols', style: TextStyle(color: Colors.white)),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: BlocSelector<AlertFormBloc, AlertFormState,
                  Map<String, dynamic>>(
                selector: (state) => {
                  'selectedSymbol': state.selectedSymbol,
                  'selectedBroker': state.selectedBroker,
                },
                builder: (context, data) {
                  return PairDropdown(
                    selectedPair: data['selectedSymbol'],
                    selectedBroker: data['selectedBroker'],
                    onChanged: (pairDto) {
                      context
                          .read<AlertFormBloc>()
                          .add(SymbolChangedEvent(pairDto?.pair.pair ?? ''));
                    },
                  );
                },
              ),
            ),
            if (selectedType != AlertType.PRICE) ...[
              const SizedBox(width: 10),
              SizedBox(
                width: 90,
                child: BlocSelector<AlertFormBloc, AlertFormState, String?>(
                    selector: (state) => state.selectedInterval,
                    builder: (context, selectedInterval) {
                      return CustomDropdownButtonFormField<String>(
                        height: null,
                        decoration: dropdownDecoration,
                        dropdownColor: AppColors.blendedOverlay,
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
        const Text('Condition', style: TextStyle(color: Colors.white)),
        const SizedBox(height: 5),
        CustomDropdownButtonFormField<AlertType>(
          decoration: dropdownDecoration,
          dropdownColor: AppColors.blendedOverlay,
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
              // Resetear la condición al primer valor disponible para el tipo seleccionado
              final availableConditions = (alertTypeConditionMap[value] ??
                      AlertConditionType.values)
                  .where((condition) => condition != AlertConditionType.DEFAULT)
                  .toList();
              context.read<AlertFormBloc>().add(AlertTypeChangedEvent(value));
              if (availableConditions.isNotEmpty) {
                context
                    .read<AlertFormBloc>()
                    .add(ConditionChangedEvent(availableConditions.first));
              }
            }
          },
        ),
      ],
    );
  }

  Widget _buildConditionSection(AlertType? selectedType) {
    final List<int> volumeIncrements = [
      ...List<int>.generate(9, (index) => index + 2),
      ...List<int>.generate(5, (index) => (index + 3) * 5)
    ];

    final List<AlertConditionType> availableConditions =
        (alertTypeConditionMap[selectedType] ?? AlertConditionType.values)
            .where((condition) => condition != AlertConditionType.DEFAULT)
            .toList();

    if (selectedType == AlertType.VOLUME) {
      return BlocSelector<AlertFormBloc, AlertFormState, String?>(
        selector: (state) => state.selectedVolume,
        builder: (context, selectedVolumeIncrement) {
          return CustomDropdownButtonFormField<String>(
            decoration: dropdownDecoration,
            dropdownColor: AppColors.blendedOverlay,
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
            dropdownColor: AppColors.blendedOverlay,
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
            dropdownColor: AppColors.blendedOverlay,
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
                onlyDecimal: true,
                onChanged: (value) {
                  context.read<AlertFormBloc>().add(
                        ConditionValueChangedEvent(
                          value,
                        ),
                      );
                },
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        const Text('% in', style: TextStyle(color: Colors.white)),
        const SizedBox(width: 10),
        Expanded(
          child: BlocSelector<AlertFormBloc, AlertFormState,
              TextEditingController?>(
            selector: (state) => state.conditionValue2Controller,
            builder: (context, controller) {
              return CustomTextField(
                controller: controller ?? TextEditingController(),
                hintText: '1',
                onlyDecimal: true,
                onChanged: (value) {
                  context.read<AlertFormBloc>().add(
                        ConditionValue2ChangedEvent(
                          value,
                        ),
                      );
                },
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        const Text('bars', style: TextStyle(color: Colors.white)),
      ],
    );
  }

  Widget _buildDefaultInputField() {
    return BlocSelector<AlertFormBloc, AlertFormState, TextEditingController?>(
        selector: (state) => state.conditionValueController,
        builder: (context, controller) {
          return CustomTextField(
            controller: controller ?? TextEditingController(),
            hintText: 'Enter value',
            onlyDecimal: true,
            onChanged: (value) {
              context.read<AlertFormBloc>().add(
                    ConditionValueChangedEvent(
                      value,
                    ),
                  );
            },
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
              const Text('Activation', style: TextStyle(color: Colors.white)),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ChoiceChip(
                    label: const Text('Only once',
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
                    selectedColor: Colors.black,
                  ),
                  if (selectedType != AlertType.PRICE)
                    ChoiceChip(
                      label: const Text('All the time',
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
                      selectedColor: Colors.black,
                    ),
                ],
              ),
            ],
          );
        });
  }

  Widget _buildAlertExplanation(AlertFormState state) {
    final message = _generateAlertExplanation(state);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.white70, fontSize: 15),
      ),
    );
  }

  String _generateAlertExplanation(AlertFormState state) {
    final type = state.selectedType;
    final condition = state.selectedCondition;
    final periods = state.indicatorValueController?.text ?? '';
    final value = state.conditionValueController?.text ?? '';
    final value2 = state.conditionValue2Controller?.text ?? '';
    final persistent = state.persistent;
    final interval = state.selectedInterval ?? '';
    final symbol = state.selectedSymbol;
    final volume = state.selectedVolume ?? '';
    if (type == null || condition == null) {
      return 'Configure the alert parameters to see a detailed explanation.';
    }
    // Formatear los valores numéricos
    String formatInput(String v) {
      final n = num.tryParse(v.replaceAll(RegExp(r'[^0-9\.]'), ''));
      return n != null ? formatNumberHuman(n) : v;
    }

    final params = <String, String>{
      'symbol': symbol,
      'period': formatInput(periods),
      'conditionValue': formatInput(value),
      'changePercent': formatInput(value),
      'bars': formatInput(value2),
      'volumeMultiplier': volume,
      'interval': interval,
    };
    String template = formatActiveCondition(
      alertType: type.key,
      condition: condition.key,
      params: params,
    );
    if (template.isEmpty) {
      template =
          'Configure the alert parameters to see a detailed explanation.';
    }
    if (persistent) {
      template +=
          '. Persistent alert: fires once per minute when condition is met.';
    }
    return template;
  }

  String getCurrentPrice(String symbol) {
    // Aquí puedes agregar la lógica para obtener el precio actual del símbolo seleccionado.
    // Por ahora, devolveremos un valor ficticio.
    return '50000.00';
  }
}
