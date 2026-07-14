import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/repositories/fipe_repository.dart';
import 'data/services/fipe_api_service.dart';
import 'ui/core/theme.dart';
import 'ui/features/fipe_search/view_models/fipe_search_viewmodel.dart';
import 'ui/features/fipe_search/views/fipe_home_page.dart';

void main() {
  runApp(const FipeApp());
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const FipeHomePage(),
    ),
  ],
);

class FipeApp extends StatelessWidget {
  const FipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FipeSearchViewModel(
            repository: FipeRepository(
                apiService: FipeApiService()),
          ),
        ),
      ],
      child: MaterialApp.router(
        title: 'Consulta FIPE',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}
