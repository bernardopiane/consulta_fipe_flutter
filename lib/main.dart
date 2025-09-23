import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const FipeApp());
}

class FipeApp extends StatelessWidget {
  const FipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Consulta FIPE',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const FipeHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class FipeHomePage extends StatefulWidget {
  const FipeHomePage({super.key});

  @override
  State<FipeHomePage> createState() => _FipeHomePageState();
}

class _FipeHomePageState extends State<FipeHomePage> {
  // State management
  FipeResponseItem? selectedVehicleType;
  FipeResponseItem? selectedBrand;
  FipeResponseItem? selectedModel;
  FipeResponseItem? selectedYear;

  List<FipeResponseItem> brands = [];
  List<FipeResponseItem> models = [];
  List<FipeResponseItem> years = [];
  VehicleInfo? vehicleInfo;

  bool isLoading = false;

  // Vehicle types (predefined)
  final List<FipeResponseItem> vehicleTypes = [
    FipeResponseItem(codigo: "carros", nome: "Carros"),
    FipeResponseItem(codigo: "motos", nome: "Motos"),
    FipeResponseItem(codigo: "caminhoes", nome: "Caminhões"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.info, color: Colors.white),
            const SizedBox(width: 8),
            const Text(
              'Consulta FIPE',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).primaryColor,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSelectionCard(),
            const SizedBox(height: 16),
            if (isLoading) _buildLoadingCard(),
            if (vehicleInfo != null) ...[
              const SizedBox(height: 16),
              _buildVehicleInfoCard(vehicleInfo!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Seleção de Veículo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            _buildCustomDropdown(
              label: 'Tipo de Veículo',
              items: vehicleTypes,
              selectedItem: selectedVehicleType,
              onChanged: _onVehicleTypeChanged,
            ),
            const SizedBox(height: 12),
            _buildCustomDropdown(
              label: 'Marca',
              items: brands,
              selectedItem: selectedBrand,
              onChanged: _onBrandChanged,
              enabled: selectedVehicleType != null && brands.isNotEmpty,
            ),
            const SizedBox(height: 12),
            _buildCustomDropdown(
              label: 'Modelo',
              items: models,
              selectedItem: selectedModel,
              onChanged: _onModelChanged,
              enabled: selectedBrand != null && models.isNotEmpty,
            ),
            const SizedBox(height: 12),
            _buildCustomDropdown(
              label: 'Ano',
              items: years,
              selectedItem: selectedYear,
              onChanged: _onYearChanged,
              enabled: selectedModel != null && years.isNotEmpty,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomDropdown({
    required String label,
    required List<FipeResponseItem> items,
    required FipeResponseItem? selectedItem,
    required void Function(FipeResponseItem?) onChanged,
    bool enabled = true,
  }) {
    return DropdownButtonFormField<FipeResponseItem>(
      initialValue: selectedItem,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        enabled: enabled,
      ),
      items: enabled
          ? items.map((item) {
        return DropdownMenuItem<FipeResponseItem>(
          value: item,
          child: Text(item.nome),
        );
      }).toList()
          : [],
      onChanged: enabled ? onChanged : null,
      isExpanded: true,
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            const Text('Carregando...'),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleInfoCard(VehicleInfo info) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informações do Veículo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            // Price highlight
            Card(
              color: Theme.of(context).primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Text(
                    info.valor,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Other details
            _buildInfoRow('Marca', info.marca),
            _buildInfoRow('Modelo', info.modelo),
            _buildInfoRow('Ano Modelo', info.anoModelo.toString()),
            _buildInfoRow('Combustível', info.combustivel),
            _buildInfoRow('Código FIPE', info.codigoFipe),
            _buildInfoRow('Mês Referência', info.mesReferencia),
            _buildInfoRow('Tipo Veículo', info.tipoVeiculo.toString()),
            _buildInfoRow('Sigla Combustível', info.siglaCombustivel),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  // Event handlers
  void _onVehicleTypeChanged(FipeResponseItem? newValue) async {
    setState(() {
      selectedVehicleType = newValue;
      _resetSelections();
    });

    if (newValue != null) {
      await _loadBrands(newValue.codigo.toLowerCase());
    }
  }

  void _onBrandChanged(FipeResponseItem? newValue) async {
    setState(() {
      selectedBrand = newValue;
      selectedModel = null;
      selectedYear = null;
      models = [];
      years = [];
      vehicleInfo = null;
    });

    if (newValue != null && selectedVehicleType != null) {
      await _loadModels(selectedVehicleType!.codigo.toLowerCase(), newValue.codigo);
    }
  }

  void _onModelChanged(FipeResponseItem? newValue) async {
    setState(() {
      selectedModel = newValue;
      selectedYear = null;
      years = [];
      vehicleInfo = null;
    });

    if (newValue != null && selectedVehicleType != null && selectedBrand != null) {
      await _loadYears(
        selectedVehicleType!.codigo.toLowerCase(),
        selectedBrand!.codigo,
        newValue.codigo,
      );
    }
  }

  void _onYearChanged(FipeResponseItem? newValue) async {
    setState(() {
      selectedYear = newValue;
      vehicleInfo = null;
    });

    if (newValue != null &&
        selectedVehicleType != null &&
        selectedBrand != null &&
        selectedModel != null) {
      await _loadVehicleDetails(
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

  // API calls
  Future<void> _loadBrands(String vehicleType) async {
    setState(() => isLoading = true);
    try {
      brands = await FipeApiService.getBrands(vehicleType);
    } catch (e) {
      debugPrint('Error loading brands: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _loadModels(String vehicleType, String brandCode) async {
    setState(() => isLoading = true);
    try {
      models = await FipeApiService.getModels(vehicleType, brandCode);
    } catch (e) {
      debugPrint('Error loading models: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _loadYears(String vehicleType, String brandCode, String modelCode) async {
    setState(() => isLoading = true);
    try {
      years = await FipeApiService.getYears(vehicleType, brandCode, modelCode);
    } catch (e) {
      debugPrint('Error loading years: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _loadVehicleDetails(
      String vehicleType, String brandCode, String modelCode, String yearCode) async {
    setState(() => isLoading = true);
    try {
      vehicleInfo = await FipeApiService.getVehicleDetails(vehicleType, brandCode, modelCode, yearCode);
    } catch (e) {
      debugPrint('Error loading vehicle details: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }
}

// Data models
class FipeResponseItem {
  final String codigo;
  final String nome;

  FipeResponseItem({required this.codigo, required this.nome});

  factory FipeResponseItem.fromJson(Map<String, dynamic> json) {
    return FipeResponseItem(
      codigo: json['codigo'].toString(),
      nome: json['nome'] as String,
    );
  }
}

class VehicleInfo {
  final String valor;
  final String marca;
  final String modelo;
  final int anoModelo;
  final String combustivel;
  final String codigoFipe;
  final String mesReferencia;
  final int tipoVeiculo;
  final String siglaCombustivel;

  VehicleInfo({
    required this.valor,
    required this.marca,
    required this.modelo,
    required this.anoModelo,
    required this.combustivel,
    required this.codigoFipe,
    required this.mesReferencia,
    required this.tipoVeiculo,
    required this.siglaCombustivel,
  });

  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    return VehicleInfo(
      valor: json['Valor'] as String,
      marca: json['Marca'] as String,
      modelo: json['Modelo'] as String,
      anoModelo: json['AnoModelo'] as int,
      combustivel: json['Combustivel'] as String,
      codigoFipe: json['CodigoFipe'] as String,
      mesReferencia: json['MesReferencia'] as String,
      tipoVeiculo: json['TipoVeiculo'] as int,
      siglaCombustivel: json['SiglaCombustivel'] as String,
    );
  }
}

// API Service
class FipeApiService {
  static const String baseUrl = 'https://parallelum.com.br/fipe/api/v1';

  static Future<List<FipeResponseItem>> getBrands(String vehicleType) async {
    final response = await http.get(Uri.parse('$baseUrl/$vehicleType/marcas'));

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => FipeResponseItem.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load brands');
    }
  }

  static Future<List<FipeResponseItem>> getModels(String vehicleType, String brandCode) async {
    final response = await http.get(Uri.parse('$baseUrl/$vehicleType/marcas/$brandCode/modelos'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      final List<dynamic> modelsJson = jsonResponse['modelos'];
      return modelsJson.map((json) => FipeResponseItem.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load models');
    }
  }

  static Future<List<FipeResponseItem>> getYears(
      String vehicleType, String brandCode, String modelCode) async {
    final response = await http.get(
        Uri.parse('$baseUrl/$vehicleType/marcas/$brandCode/modelos/$modelCode/anos'));

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => FipeResponseItem.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load years');
    }
  }

  static Future<VehicleInfo?> getVehicleDetails(
      String vehicleType, String brandCode, String modelCode, String yearCode) async {
    final response = await http.get(Uri.parse(
        '$baseUrl/$vehicleType/marcas/$brandCode/modelos/$modelCode/anos/$yearCode'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      return VehicleInfo.fromJson(jsonResponse);
    } else {
      throw Exception('Failed to load vehicle details');
    }
  }
}