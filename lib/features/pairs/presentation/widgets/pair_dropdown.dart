import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:tradevigil/features/pairs/domain/dto/pair_with_asset_image_dto.dart';
import 'package:tradevigil/features/pairs/presentation/bloc/pair_select_options_cubit.dart';
import 'package:tradevigil/core/styles/styles.dart'; // Si usas estilos personalizados

class PairDropdown extends StatefulWidget {
  final Function(PairWithAssetImageDto?) onChanged;
  final String? selectedPair;
  final String selectedBroker;

  const PairDropdown(
      {Key? key,
      required this.onChanged,
      this.selectedPair,
      required this.selectedBroker})
      : super(key: key);

  @override
  State<PairDropdown> createState() => _PairDropdownState();
}

class _PairDropdownState extends State<PairDropdown> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void didUpdateWidget(covariant PairDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedBroker != widget.selectedBroker) {
      context.read<PairSelectOptionsCubit>().loadPairs(widget.selectedBroker);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PairSelectOptionsCubit, PairSelectOptionsState>(
      builder: (context, state) {
        if (state is PairSelectOptionsLoading ||
            state is PairSelectOptionsError) {
          // Mostrar DropdownSearch vacío si está cargando o hay error
          return DropdownSearch<PairWithAssetImageDto>(
            items: (filter, infiniteScrollProps) => [],
            selectedItem: null,
            onChanged: widget.onChanged,
            dropdownBuilder: _customDropDown,
            itemAsString: (item) => item.pair.pair,
            compareFn: (item, selectedItem) =>
                item.pair.pair == selectedItem.pair.pair,
            decoratorProps: DropDownDecoratorProps(
              decoration: dropdownDecoration,
            ),
            popupProps: PopupProps.menu(
              showSearchBox: false,
              itemBuilder: _customPopupItemBuilder,
            ),
          );
        } else if (state is PairSelectOptionsLoaded) {
          // Busca la opción cuyo "pair" coincida con el seleccionado (si existe)
          PairWithAssetImageDto? selectedItem;
          if (widget.selectedPair != null) {
            for (var option in state.pairs) {
              if (option.pair.pair == widget.selectedPair) {
                selectedItem = option;
                break;
              }
            }
          }
          return DropdownSearch<PairWithAssetImageDto>(
            items: (filter, infiniteScrollProps) => state.pairs,
            selectedItem: selectedItem,
            onChanged: widget.onChanged,
            dropdownBuilder: _customDropDown,
            itemAsString: (item) => item.pair.pair,
            compareFn: (item, selectedItem) =>
                item.pair.pair == selectedItem.pair.pair,
            decoratorProps: DropDownDecoratorProps(
              decoration: dropdownDecoration,
            ),
            popupProps: PopupProps.menu(
              showSearchBox: true,
              itemBuilder: _customPopupItemBuilder,
            ),
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _customDropDown(BuildContext context, PairWithAssetImageDto? item) {
    if (item == null) {
      return const Text(
        "Seleccione un par",
        style: TextStyle(color: Colors.white),
      );
    }
    return Row(
      children: [
        if (item.baseAssetImageUrl.isNotEmpty)
          Image.network(item.baseAssetImageUrl, height: 24, width: 24),
        const SizedBox(width: 8),
        Text(
          item.pair.pair,
          style: const TextStyle(fontSize: 16, color: Colors.white),
        ),
      ],
    );
  }

  Widget _customPopupItemBuilder(
    BuildContext context,
    PairWithAssetImageDto item,
    bool isSelected,
    bool isDisabled, // parámetro requerido por la API
  ) {
    return ListTile(
      leading: item.baseAssetImageUrl.isNotEmpty
          ? Image.network(item.baseAssetImageUrl, height: 24, width: 24)
          : null,
      title: Text(item.pair.pair),
      tileColor: isSelected ? Colors.white : null,
    );
  }
}
