import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../view_models/fipe_search_viewmodel.dart';
import 'widgets/selection_card.dart';
import 'widgets/vehicle_info_card.dart';
import 'widgets/vehicle_type_selector.dart';

class FipeHomePage extends StatefulWidget {
  const FipeHomePage({super.key});

  @override
  State<FipeHomePage> createState() => _FipeHomePageState();
}

class _FipeHomePageState extends State<FipeHomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;
  bool _didAnimate = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 450),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<FipeSearchViewModel>();

    if (viewModel.vehicleInfo != null && !_didAnimate) {
      _didAnimate = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _animationController.forward(from: 0);
      });
    } else if (viewModel.vehicleInfo == null) {
      _didAnimate = false;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Consulta FIPE',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const VehicleTypeSelector(),
                        const SizedBox(height: 24),
                        const SelectionCard(),
                        if (viewModel.errorMessage != null) ...[
                          const SizedBox(height: 16),
                          _buildErrorCard(viewModel),
                        ],
                        if (viewModel.vehicleInfo != null) ...[
                          const SizedBox(height: 24),
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: VehicleInfoCard(
                                info: viewModel.vehicleInfo!),
                          ),
                        ],
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
              if (viewModel.isLoading)
                Container(
                  color: Colors.white.withValues(alpha: 0.6),
                  child: Center(
                    child: _buildLoadingCard(viewModel),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoadingCard(FipeSearchViewModel viewModel) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      color: colorScheme.primaryContainer.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor:
                    AlwaysStoppedAnimation<Color>(colorScheme.primary),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Consultando dados...',
              style: TextStyle(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(FipeSearchViewModel viewModel) {
    return Card(
      color: Colors.red.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.red.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade600),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                viewModel.errorMessage!,
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.close,
                  color: Colors.red.shade400, size: 18),
              onPressed: viewModel.dismissError,
            ),
          ],
        ),
      ),
    );
  }
}
