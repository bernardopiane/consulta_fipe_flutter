import 'dart:convert';

import '../models/fipe_response_item.dart';
import '../models/vehicle_info.dart';
import '../services/fipe_api_service.dart';

class FipeRepository {
  final FipeApiService apiService;

  FipeRepository({required this.apiService});

  Future<List<FipeResponseItem>> getBrands(String vehicleType) async {
    final raw = await apiService.getBrandsRaw(vehicleType);
    final list =
        (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
    return list.map(FipeResponseItem.fromJson).toList();
  }

  Future<List<FipeResponseItem>> getModels(
      String vehicleType, String brandCode) async {
    final raw = await apiService.getModelsRaw(vehicleType, brandCode);
    final Map<String, dynamic> decoded =
        jsonDecode(raw) as Map<String, dynamic>;
    final list =
        (decoded['modelos'] as List<dynamic>).cast<Map<String, dynamic>>();
    return list.map(FipeResponseItem.fromJson).toList();
  }

  Future<List<FipeResponseItem>> getYears(
      String vehicleType, String brandCode, String modelCode) async {
    final raw =
        await apiService.getYearsRaw(vehicleType, brandCode, modelCode);
    final list =
        (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
    return list.map(FipeResponseItem.fromJson).toList();
  }

  Future<VehicleInfo> getVehicleDetails(String vehicleType,
      String brandCode, String modelCode, String yearCode) async {
    final raw = await apiService.getVehicleDetailsRaw(
        vehicleType, brandCode, modelCode, yearCode);
    final Map<String, dynamic> decoded =
        jsonDecode(raw) as Map<String, dynamic>;
    return VehicleInfo.fromJson(decoded);
  }
}
