import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../fipe_search/view_models/fipe_search_viewmodel.dart';
import 'fipe_dropdown.dart';

class SelectionCard extends StatelessWidget {
  const SelectionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<FipeSearchViewModel>();

    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.tune,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Especificações',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      Text(
                        'Selecione para ver o valor',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FipeDropdown(
              label: 'Marca',
              hint: 'Selecione a marca',
              icon: Icons.branding_watermark_outlined,
              items: viewModel.brands,
              selectedItem: viewModel.selectedBrand,
              onChanged: viewModel.onBrandChanged,
              enabled: viewModel.selectedVehicleType != null,
            ),
            const SizedBox(height: 16),
            FipeDropdown(
              label: 'Modelo',
              hint: 'Selecione o modelo',
              icon: Icons.directions_car_filled_outlined,
              items: viewModel.models,
              selectedItem: viewModel.selectedModel,
              onChanged: viewModel.onModelChanged,
              enabled: viewModel.selectedBrand != null &&
                  viewModel.models.isNotEmpty,
            ),
            const SizedBox(height: 16),
            FipeDropdown(
              label: 'Ano',
              hint: 'Selecione o ano',
              icon: Icons.calendar_today_outlined,
              items: viewModel.years,
              selectedItem: viewModel.selectedYear,
              onChanged: viewModel.onYearChanged,
              enabled: viewModel.selectedModel != null &&
                  viewModel.years.isNotEmpty,
            ),
          ],
        ),
      ),
    );
  }
}
