import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:tradevigil/features/brokers/domain/dto/broker_select_option_with_image_dto.dart';
import 'package:tradevigil/features/brokers/presentation/bloc/broker_select_options_cubit.dart';
import 'package:tradevigil/core/styles/styles.dart';

class BrokerDropdown extends StatefulWidget {
  final Function(BrokerSelectOptionWithImageDto?) onChanged;
  final String? selectedBroker;

  const BrokerDropdown({
    Key? key,
    required this.onChanged,
    this.selectedBroker,
  }) : super(key: key);

  @override
  State<BrokerDropdown> createState() => _BrokerDropdownState();
}

class _BrokerDropdownState extends State<BrokerDropdown> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      child: BlocBuilder<BrokerSelectOptionsCubit, BrokerSelectOptionsState>(
        builder: (context, state) {
          if (state is BrokerSelectOptionsLoading ||
              state is BrokerSelectOptionsError) {
            // Mostrar DropdownSearch vacío si está cargando o hay error
            return DropdownSearch<BrokerSelectOptionWithImageDto>(
              items: (filter, infiniteScrollProps) => [],
              selectedItem: null,
              dropdownBuilder: _customDropDown,
              compareFn: (item, selectedItem) =>
                  item.value == selectedItem.value,
              filterFn: (item, filter) => false,
              itemAsString: (item) => item.label,
              onChanged: widget.onChanged,
              decoratorProps: DropDownDecoratorProps(
                decoration: dropdownDecoration,
              ),
              popupProps: PopupProps.menu(
                showSearchBox: true,
                itemBuilder: _customPopupItemBuilder,
                disableFilter: true,
                searchFieldProps: TextFieldProps(
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: "Search exchange",
                    hintStyle: TextStyle(color: Colors.white54),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.only(left: 8, top: 8),
                  ),
                ),
              ),
            );
          } else if (state is BrokerSelectOptionsLoaded) {
            // Busca la opción cuyo value coincida con el seleccionado (si existe)
            BrokerSelectOptionWithImageDto? selectedItem;
            if (widget.selectedBroker != null) {
              for (var option in state.brokers) {
                if (option.value == widget.selectedBroker) {
                  selectedItem = option;
                  break;
                }
              }
            }
            return DropdownSearch<BrokerSelectOptionWithImageDto>(
              items: (filter, infiniteScrollProps) => state.brokers,
              selectedItem: selectedItem,
              dropdownBuilder: _customDropDown,
              compareFn: (item, selectedItem) =>
                  item.value == selectedItem.value, // Función de comparación
              filterFn: (item, filter) => item.value
                  .toString()
                  .toLowerCase()
                  .contains(filter.toLowerCase()),
              itemAsString: (item) => item.label,
              onChanged: widget.onChanged,
              decoratorProps: DropDownDecoratorProps(
                decoration: dropdownDecoration,
              ),
              popupProps: PopupProps.menu(
                showSearchBox: true,
                itemBuilder: _customPopupItemBuilder,
                searchFieldProps: TextFieldProps(
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: "Search exchange",
                    hintStyle: TextStyle(color: Colors.white54),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.only(left: 8, top: 8),
                  ),
                ),
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _customDropDown(
      BuildContext context, BrokerSelectOptionWithImageDto? item) {
    if (item == null) {
      return const Text("Select a broker",
          style: TextStyle(color: Colors.white));
    }
    return Row(
      children: [
        if (item.imageUrl.isNotEmpty)
          Image.network(item.imageUrl, height: 24, width: 24),
        const SizedBox(width: 8),
        Text(item.label,
            style: const TextStyle(fontSize: 16, color: Colors.white)),
      ],
    );
  }

  Widget _customPopupItemBuilder(
    BuildContext context,
    BrokerSelectOptionWithImageDto item,
    bool isSelected,
    bool isDisabled, // parámetro adicional requerido por la nueva API
  ) {
    return ListTile(
      leading: item.imageUrl.isNotEmpty
          ? Image.network(item.imageUrl, height: 24, width: 24)
          : null,
      title: Text(item.label,
          style: const TextStyle(fontSize: 16, color: Colors.white)),
      tileColor: isSelected ? Colors.white : null,
    );
  }
}
