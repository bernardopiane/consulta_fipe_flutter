import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../data/models/fipe_response_item.dart';
import '../../../fipe_search/view_models/fipe_search_viewmodel.dart';

class VehicleTypeSelector extends StatelessWidget {
  const VehicleTypeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<FipeSearchViewModel>();
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tipo de veículo',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Escolha a categoria para começar',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: FipeSearchViewModel.vehicleTypeData.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final type = FipeSearchViewModel.vehicleTypeData[index];
              final isSelected =
                  viewModel.selectedVehicleType?.codigo == type['code'];

              return GestureDetector(
                onTap: () => _onSelect(viewModel, index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 100,
                  decoration: BoxDecoration(
                    color: isSelected ? cs.primary : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color:
                          isSelected ? cs.primary : Colors.grey.shade200,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        type['icon'] as IconData,
                        color:
                            isSelected ? Colors.white : cs.primary,
                        size: 32,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        type['name'] as String,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Colors.grey.shade800,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _onSelect(FipeSearchViewModel viewModel, int index) {
    final type = FipeSearchViewModel.vehicleTypeData[index];
    viewModel.onVehicleTypeChanged(
      FipeResponseItem(
          codigo: type['code'] as String, nome: type['name'] as String),
    );
  }
}
