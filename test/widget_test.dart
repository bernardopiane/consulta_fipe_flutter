import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:consulta_fipe_flutter/data/cache/fipe_cache.dart';
import 'package:consulta_fipe_flutter/data/models/fipe_response_item.dart';
import 'package:consulta_fipe_flutter/data/models/vehicle_info.dart';
import 'package:consulta_fipe_flutter/data/repositories/fipe_repository.dart';
import 'package:consulta_fipe_flutter/data/services/fipe_api_service.dart';
import 'package:consulta_fipe_flutter/ui/features/fipe_search/view_models/fipe_search_viewmodel.dart';
import 'package:consulta_fipe_flutter/ui/features/fipe_search/views/fipe_home_page.dart';
import 'package:consulta_fipe_flutter/ui/features/fipe_search/views/widgets/fipe_dropdown.dart';

void main() {
  group('FipeCache', () {
    test('get returns null for missing key', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = FipeCache(prefs);

      expect(cache.get('nonexistent'), isNull);
    });

    test('set and get roundtrip', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = FipeCache(prefs);

      cache.set('test_key', '{"data": "hello"}');
      expect(cache.get('test_key'), '{"data": "hello"}');
    });

    test('returns null when version changes (new month)', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = FipeCache(prefs);

      final now = DateTime.now();
      final oldMonth =
          now.month == 1 ? 12 : now.month - 1;
      final oldYear = now.month == 1 ? now.year - 1 : now.year;
      final oldVersion =
          '$oldYear-${oldMonth.toString().padLeft(2, '0')}';

      await prefs.setString(
        'fipe_cache:stale_key',
        jsonEncode({'v': oldVersion, 'd': 'old data'}),
      );

      expect(cache.get('stale_key'), isNull);
    });
  });

Widget createTestApp({FipeSearchViewModel? viewModel}) {
  return MaterialApp(
    home: MultiProvider(
      providers: [
        ChangeNotifierProvider.value(
          value: viewModel ?? FipeSearchViewModel(
            repository: FipeRepository(apiService: FipeApiService()),
          ),
        ),
      ],
      child: const FipeHomePage(),
    ),
  );
}

  group('FipeResponseItem', () {
    test('fromJson parses correctly with string codigo', () {
      final json = {'codigo': '001', 'nome': 'Test Brand'};
      final item = FipeResponseItem.fromJson(json);
      expect(item.codigo, '001');
      expect(item.nome, 'Test Brand');
    });

    test('fromJson parses correctly with int codigo', () {
      final json = {'codigo': 59, 'nome': 'Test Brand'};
      final item = FipeResponseItem.fromJson(json);
      expect(item.codigo, '59');
      expect(item.nome, 'Test Brand');
    });

    test('toJson returns correct map', () {
      final item = FipeResponseItem(codigo: '001', nome: 'Test');
      expect(item.toJson(), {'codigo': '001', 'nome': 'Test'});
    });

    test('equality works by codigo', () {
      final a = FipeResponseItem(codigo: '001', nome: 'A');
      final b = FipeResponseItem(codigo: '001', nome: 'B');
      final c = FipeResponseItem(codigo: '002', nome: 'A');
      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });
  });

  group('VehicleInfo', () {
    test('fromJson parses correctly', () {
      final json = {
        'Valor': r'R$ 50.000,00',
        'Marca': 'VW',
        'Modelo': 'Gol',
        'AnoModelo': 2020,
        'Combustivel': 'Gasolina',
        'CodigoFipe': '001234-5',
        'MesReferencia': 'janeiro de 2024',
        'TipoVeiculo': 1,
        'SiglaCombustivel': 'G',
      };
      final info = VehicleInfo.fromJson(json);
      expect(info.valor, r'R$ 50.000,00');
      expect(info.marca, 'VW');
      expect(info.modelo, 'Gol');
      expect(info.anoModelo, 2020);
      expect(info.combustivel, 'Gasolina');
    });

    test('toJson returns correct map', () {
      final info = VehicleInfo(
        valor: r'R$ 50.000,00',
        marca: 'VW',
        modelo: 'Gol',
        anoModelo: 2020,
        combustivel: 'Gasolina',
        codigoFipe: '001234-5',
        mesReferencia: 'janeiro de 2024',
        tipoVeiculo: 1,
        siglaCombustivel: 'G',
      );
      final json = info.toJson();
      expect(json['Valor'], r'R$ 50.000,00');
      expect(json['Marca'], 'VW');
      expect(json['AnoModelo'], 2020);
    });
  });

  group('FipeDropdown', () {
    testWidgets('renders label and hint', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: FipeDropdown(
            label: 'Marca',
            hint: 'Selecione a marca',
            icon: Icons.branding_watermark_outlined,
            items: [],
            selectedItem: null,
            onChanged: (_) {},
            enabled: true,
          ),
        ),
      ));

      expect(find.text('Marca'), findsOneWidget);
      expect(find.text('Selecione a marca'), findsOneWidget);
    });

    testWidgets('opens search sheet on tap with items', (tester) async {
      final items = [
        FipeResponseItem(codigo: '001', nome: 'Volkswagen'),
        FipeResponseItem(codigo: '002', nome: 'Fiat'),
        FipeResponseItem(codigo: '003', nome: 'Ford'),
      ];

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: FipeDropdown(
            label: 'Marca',
            hint: 'Selecione',
            icon: Icons.branding_watermark_outlined,
            items: items,
            selectedItem: null,
            onChanged: (_) {},
            enabled: true,
          ),
        ),
      ));

      await tester.tap(find.byType(TextFormField));
      await tester.pumpAndSettle();

      expect(find.text('Volkswagen'), findsOneWidget);
      expect(find.text('Fiat'), findsOneWidget);
      expect(find.text('Ford'), findsOneWidget);
    });

    testWidgets('filters items when typing in search', (tester) async {
      final items = [
        FipeResponseItem(codigo: '001', nome: 'Volkswagen'),
        FipeResponseItem(codigo: '002', nome: 'Fiat'),
        FipeResponseItem(codigo: '003', nome: 'Ford'),
      ];

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: FipeDropdown(
            label: 'Marca',
            hint: 'Selecione',
            icon: Icons.branding_watermark_outlined,
            items: items,
            selectedItem: null,
            onChanged: (_) {},
            enabled: true,
          ),
        ),
      ));

      await tester.tap(find.byType(TextFormField));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).last, 'Ford');
      await tester.pumpAndSettle();

      expect(find.text('Volkswagen'), findsNothing);
      expect(find.text('Fiat'), findsNothing);
      expect(find.widgetWithText(ListTile, 'Ford'), findsOneWidget);
    });

    testWidgets('shows selected item text in field', (tester) async {
      final items = [
        FipeResponseItem(codigo: '001', nome: 'Volkswagen'),
      ];
      final selected = FipeResponseItem(codigo: '001', nome: 'Volkswagen');

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: FipeDropdown(
            label: 'Marca',
            hint: 'Selecione',
            icon: Icons.branding_watermark_outlined,
            items: items,
            selectedItem: selected,
            onChanged: (_) {},
            enabled: true,
          ),
        ),
      ));

      expect(find.text('Volkswagen'), findsOneWidget);
    });
  });

  group('VehicleTypeSelector', () {
    testWidgets('renders three vehicle type options', (tester) async {
      await tester.pumpWidget(createTestApp());

      expect(find.text('Carros'), findsOneWidget);
      expect(find.text('Motos'), findsOneWidget);
      expect(find.text('Caminhões'), findsOneWidget);
    });
  });

  group('FipeHomePage', () {
    testWidgets('renders title and vehicle types', (tester) async {
      await tester.pumpWidget(createTestApp());

      expect(find.text('Consulta FIPE'), findsOneWidget);
      expect(find.text('Tipo de veículo'), findsOneWidget);
      expect(find.text('Especificações'), findsOneWidget);
    });
  });
}
