import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/cache/fipe_cache.dart';
import 'data/repositories/fipe_repository.dart';
import 'data/services/fipe_api_service.dart';
import 'ui/core/theme.dart';
import 'ui/features/fipe_search/view_models/fipe_search_viewmodel.dart';
import 'ui/features/fipe_search/views/fipe_home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(FipeApp(prefs: prefs));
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
  final SharedPreferences prefs;

  const FipeApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final cache = FipeCache(prefs);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FipeSearchViewModel(
            repository: FipeRepository(
              apiService: FipeApiService(),
              cache: cache,
            ),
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
