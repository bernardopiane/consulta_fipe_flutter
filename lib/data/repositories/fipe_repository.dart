import 'dart:convert';

import '../cache/fipe_cache.dart';
import '../models/fipe_response_item.dart';
import '../models/vehicle_info.dart';
import '../services/fipe_api_service.dart';

class FipeRepository {
  final FipeApiService apiService;
  final FipeCache? cache;

  FipeRepository({required this.apiService, this.cache});

  Future<List<FipeResponseItem>> getBrands(String vehicleType) async {
    final key = 'brands:$vehicleType';
    if (cache != null) {
      final cached = cache!.get(key);
      if (cached != null) {
        final list = (jsonDecode(cached) as List<dynamic>)
            .cast<Map<String, dynamic>>();
        return list.map(FipeResponseItem.fromJson).toList();
      }
    }
    final raw = await apiService.getBrandsRaw(vehicleType);
    cache?.set(key, raw);
    final list =
        (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
    return list.map(FipeResponseItem.fromJson).toList();
  }

  Future<List<FipeResponseItem>> getModels(
      String vehicleType, String brandCode) async {
    final key = 'models:$vehicleType:$brandCode';
    if (cache != null) {
      final cached = cache!.get(key);
      if (cached != null) {
        final Map<String, dynamic> decoded =
            jsonDecode(cached) as Map<String, dynamic>;
        final list =
            (decoded['modelos'] as List<dynamic>).cast<Map<String, dynamic>>();
        return list.map(FipeResponseItem.fromJson).toList();
      }
    }
    final raw = await apiService.getModelsRaw(vehicleType, brandCode);
    cache?.set(key, raw);
    final Map<String, dynamic> decoded =
        jsonDecode(raw) as Map<String, dynamic>;
    final list =
        (decoded['modelos'] as List<dynamic>).cast<Map<String, dynamic>>();
    return list.map(FipeResponseItem.fromJson).toList();
  }

  Future<List<FipeResponseItem>> getYears(
      String vehicleType, String brandCode, String modelCode) async {
    final key = 'years:$vehicleType:$brandCode:$modelCode';
    if (cache != null) {
      final cached = cache!.get(key);
      if (cached != null) {
        final list = (jsonDecode(cached) as List<dynamic>)
            .cast<Map<String, dynamic>>();
        return list.map(FipeResponseItem.fromJson).toList();
      }
    }
    final raw =
        await apiService.getYearsRaw(vehicleType, brandCode, modelCode);
    cache?.set(key, raw);
    final list =
        (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
    return list.map(FipeResponseItem.fromJson).toList();
  }

  Future<VehicleInfo> getVehicleDetails(String vehicleType, String brandCode,
      String modelCode, String yearCode) async {
    final key = 'details:$vehicleType:$brandCode:$modelCode:$yearCode';
    if (cache != null) {
      final cached = cache!.get(key);
      if (cached != null) {
        final Map<String, dynamic> decoded =
            jsonDecode(cached) as Map<String, dynamic>;
        return VehicleInfo.fromJson(decoded);
      }
    }
    final raw = await apiService.getVehicleDetailsRaw(
        vehicleType, brandCode, modelCode, yearCode);
    cache?.set(key, raw);
    final Map<String, dynamic> decoded =
        jsonDecode(raw) as Map<String, dynamic>;
    return VehicleInfo.fromJson(decoded);
  }
}
