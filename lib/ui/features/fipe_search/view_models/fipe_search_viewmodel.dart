import 'package:flutter/material.dart';

import '../../../../data/models/fipe_response_item.dart';
import '../../../../data/models/vehicle_info.dart';
import '../../../../data/repositories/fipe_repository.dart';

class FipeSearchViewModel extends ChangeNotifier {
  final FipeRepository _repository;

  FipeSearchViewModel({required FipeRepository repository})
      : _repository = repository;

  FipeResponseItem? selectedVehicleType;
  FipeResponseItem? selectedBrand;
  FipeResponseItem? selectedModel;
  FipeResponseItem? selectedYear;

  List<FipeResponseItem> brands = [];
  List<FipeResponseItem> models = [];
  List<FipeResponseItem> years = [];
  VehicleInfo? vehicleInfo;

  bool isLoading = false;
  String? errorMessage;

  static const List<Map<String, dynamic>> vehicleTypeData = [
    {'code': 'carros', 'name': 'Carros', 'icon': Icons.directions_car},
    {'code': 'motos', 'name': 'Motos', 'icon': Icons.two_wheeler},
    {'code': 'caminhoes', 'name': 'Caminhões', 'icon': Icons.local_shipping},
  ];

  void onVehicleTypeChanged(FipeResponseItem? newValue) {
    if (newValue == null) return;
    selectedVehicleType = newValue;
    _resetSelections();
    errorMessage = null;
    notifyListeners();
    _loadBrands(newValue.codigo.toLowerCase());
  }

  void onBrandChanged(FipeResponseItem? newValue) {
    selectedBrand = newValue;
    selectedModel = null;
    selectedYear = null;
    models = [];
    years = [];
    vehicleInfo = null;
    errorMessage = null;
    notifyListeners();
    if (newValue != null && selectedVehicleType != null) {
      _loadModels(
          selectedVehicleType!.codigo.toLowerCase(), newValue.codigo);
    }
  }

  void onModelChanged(FipeResponseItem? newValue) {
    selectedModel = newValue;
    selectedYear = null;
    years = [];
    vehicleInfo = null;
    errorMessage = null;
    notifyListeners();
    if (newValue != null &&
        selectedVehicleType != null &&
        selectedBrand != null) {
      _loadYears(selectedVehicleType!.codigo.toLowerCase(),
          selectedBrand!.codigo, newValue.codigo);
    }
  }

  void onYearChanged(FipeResponseItem? newValue) {
    selectedYear = newValue;
    vehicleInfo = null;
    errorMessage = null;
    notifyListeners();
    if (newValue != null &&
        selectedVehicleType != null &&
        selectedBrand != null &&
        selectedModel != null) {
      _loadVehicleDetails(
        selectedVehicleType!.codigo.toLowerCase(),
        selectedBrand!.codigo,
        selectedModel!.codigo,
        newValue.codigo,
      );
    }
  }

  void _resetSelections() {
    selectedBrand = null;
    selectedModel = null;
    selectedYear = null;
    brands = [];
    models = [];
    years = [];
    vehicleInfo = null;
  }

  Future<void> _loadBrands(String vehicleType) async {
    isLoading = true;
    notifyListeners();
    try {
      brands = await _repository.getBrands(vehicleType);
      if (brands.isEmpty) {
        errorMessage =
            'Nenhuma marca encontrada para este tipo de veículo.';
      }
    } catch (e) {
      errorMessage =
          'Erro ao carregar marcas. Verifique sua conexão.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadModels(
      String vehicleType, String brandCode) async {
    isLoading = true;
    notifyListeners();
    try {
      models = await _repository.getModels(vehicleType, brandCode);
      if (models.isEmpty) {
        errorMessage = 'Nenhum modelo encontrado para esta marca.';
      }
    } catch (e) {
      errorMessage = 'Erro ao carregar modelos. Tente novamente.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadYears(
      String vehicleType, String brandCode, String modelCode) async {
    isLoading = true;
    notifyListeners();
    try {
      years = await _repository.getYears(
          vehicleType, brandCode, modelCode);
      if (years.isEmpty) {
        errorMessage = 'Nenhum ano encontrado para este modelo.';
      }
    } catch (e) {
      errorMessage = 'Erro ao carregar anos. Tente novamente.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void dismissError() {
    errorMessage = null;
    notifyListeners();
  }

  Future<void> _loadVehicleDetails(String vehicleType,
      String brandCode, String modelCode, String yearCode) async {
    isLoading = true;
    notifyListeners();
    try {
      vehicleInfo = await _repository.getVehicleDetails(
          vehicleType, brandCode, modelCode, yearCode);
    } catch (e) {
      errorMessage = 'Erro ao carregar detalhes do veículo.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
