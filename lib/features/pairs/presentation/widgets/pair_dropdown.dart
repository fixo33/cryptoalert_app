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
  final GlobalKey<DropdownSearchState<PairWithAssetImageDto>> _dropdownKey =
      GlobalKey();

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
    return BlocListener<PairSelectOptionsCubit, PairSelectOptionsState>(
      listener: (context, state) {
        if (state is PairSelectOptionsLoaded) {
          // Forzar actualización del popup si está abierto
          _dropdownKey.currentState?.updatePopupState();
        }
      },
      child: BlocBuilder<PairSelectOptionsCubit, PairSelectOptionsState>(
        builder: (context, state) {
          PairWithAssetImageDto? selectedItem;
          List<PairWithAssetImageDto> allPairs = [];
          bool hasReachedMax = false;
          int currentPage = 1;

          if (state is PairSelectOptionsLoaded) {
            allPairs = state.pairs;
            hasReachedMax = state.hasReachedMax;
            currentPage = state.currentPage;
            if (widget.selectedPair != null) {
              for (var option in allPairs) {
                if (option.pair.pair == widget.selectedPair) {
                  selectedItem = option;
                  break;
                }
              }
            }
          }

          return DropdownSearch<PairWithAssetImageDto>(
            key: _dropdownKey,
            items: (filter, infiniteScrollProps) => allPairs,
            // items: (filter, loadProps) async {
            //   PairSelectOptionsLoaded? internalSate;

            //   final skip = loadProps?.skip ?? 0;
            //   final take = loadProps?.take ?? 20;
            //   final page = take > 0 ? (skip ~/ take) + 1 : 1;
            //   final cubit = context.read<PairSelectOptionsCubit>();

            //   if (filter.isNotEmpty) {
            //     allPairs.clear();
            //   }

            //   // Si es la primera página, carga normalmente
            //   if (page == 1 && allPairs.length <= take) {
            //     internalSate = await cubit.loadPairs(widget.selectedBroker,
            //         filter: filter, refresh: true);
            //     currentPage = internalSate.currentPage;
            //   } else if (page == 1 && allPairs.length > take) {
            //     return allPairs;
            //   } else if (!hasReachedMax) {
            //     // Espera a que el estado cambie a la nueva página
            //     final prevPage =
            //         (state is PairSelectOptionsLoaded) ? state.currentPage : 1;
            //     internalSate = await cubit.loadMorePairs();
            //     currentPage = internalSate.currentPage;

            //     // Espera hasta que el estado tenga la nueva página cargada
            //     await Future.doWhile(() async {
            //       final currentState = cubit.state;
            //       if (currentState is PairSelectOptionsLoaded &&
            //           currentState.currentPage > prevPage) {
            //         return false; // Ya cargó la nueva página
            //       }
            //       await Future.delayed(const Duration(milliseconds: 30));
            //       return true;
            //     });
            //   }
            //   // Devuelve solo los elementos de la página solicitada
            //   if (internalSate != null) {
            //     final loaded = internalSate.pairs;
            //     final lastPage = page < currentPage ? currentPage : page;
            //     final lastPageStart = (lastPage - 1) * take;
            //     final lastPageEnd = lastPageStart + take;
            //     if (lastPageStart < loaded.length) {
            //       return loaded.sublist(
            //         lastPageStart,
            //         lastPageEnd > loaded.length ? loaded.length : lastPageEnd,
            //       );
            //     }
            //   }
            //   return [];
            //   // return allPairs;
            // },
            selectedItem: selectedItem,
            onChanged: widget.onChanged,
            dropdownBuilder: _customDropDown,
            itemAsString: (item) => item.pair.pair,
            compareFn: (item, selectedItem) =>
                item.pair.pair == selectedItem.pair.pair,
            filterFn: (item, filter) => item.pair.pair
                .toString()
                .toLowerCase()
                .contains(filter.toLowerCase()),
            decoratorProps: DropDownDecoratorProps(
              decoration: dropdownDecoration,
            ),
            popupProps: PopupProps.menu(
              showSearchBox: true,
              itemBuilder: _customPopupItemBuilder,
              // infiniteScrollProps: InfiniteScrollProps(
              //   loadProps: LoadProps(take: 20),
              // ),
              // disableFilter: true, // Obligatorio con infiniteScrollProps
              searchFieldProps: TextFieldProps(
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Buscar par",
                  hintStyle: TextStyle(color: Colors.white54),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.only(left: 8, top: 8),
                ),
              ),
            ),
          );
        },
      ),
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
          item.pair.pair.replaceAll('-', ''),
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
      title: Text(item.pair.pair.replaceAll('-', ''),
          style: const TextStyle(fontSize: 16, color: Colors.white)),
      tileColor: isSelected ? Colors.white : null,
    );
  }
}
