import 'package:http/http.dart' as http;

class FipeApiService {
  static const String _baseUrl = 'https://parallelum.com.br/fipe/api/v1';

  Future<http.Response> _get(String path) {
    return http.get(
      Uri.parse('$_baseUrl$path'),
      headers: {'Accept': 'application/json'},
    );
  }

  Future<String> getBrandsRaw(String vehicleType) async {
    final response = await _get('/$vehicleType/marcas');
    if (response.statusCode == 200) return response.body;
    throw Exception('Falha ao carregar marcas (${response.statusCode})');
  }

  Future<String> getModelsRaw(
      String vehicleType, String brandCode) async {
    final response =
        await _get('/$vehicleType/marcas/$brandCode/modelos');
    if (response.statusCode == 200) return response.body;
    throw Exception('Falha ao carregar modelos (${response.statusCode})');
  }

  Future<String> getYearsRaw(
      String vehicleType, String brandCode, String modelCode) async {
    final response = await _get(
        '/$vehicleType/marcas/$brandCode/modelos/$modelCode/anos');
    if (response.statusCode == 200) return response.body;
    throw Exception('Falha ao carregar anos (${response.statusCode})');
  }

  Future<String> getVehicleDetailsRaw(String vehicleType,
      String brandCode, String modelCode, String yearCode) async {
    final response = await _get(
        '/$vehicleType/marcas/$brandCode/modelos/$modelCode/anos/$yearCode');
    if (response.statusCode == 200) return response.body;
    throw Exception(
        'Falha ao carregar detalhes (${response.statusCode})');
  }
}
