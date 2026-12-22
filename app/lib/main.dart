import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/store_database.dart';
import 'screens/kasir_screen.dart';
import 'screens/member_screen.dart';
import 'screens/laporan_screen.dart';
import 'screens/pembayaran_screen.dart';
import 'screens/produk_screen.dart';
import 'screens/riwayat_screen.dart';
import 'theme.dart';
import 'providers/store_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env', isOptional: true);
  final url = dotenv.env['SUPABASE_URL'] ?? '';
  final key = dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  if (url.isNotEmpty && key.isNotEmpty) {
    await Supabase.initialize(url: url, publishableKey: key);
  }
  await StoreDatabase.instance.database;
  final preferences = await SharedPreferences.getInstance();
  final savedMode = preferences.getString('theme_mode') ?? 'system';
  runApp(
    ProviderScope(
      overrides: [
        themeModeProvider.overrideWith(
          (ref) => ThemeMode.values.firstWhere(
            (mode) => mode.name == savedMode,
            orElse: () => ThemeMode.system,
          ),
        ),
      ],
      child: const KasirApp(),
    ),
  );
}

final _router = GoRouter(
  initialLocation: '/kasir',
  routes: [
    GoRoute(path: '/kasir', builder: (context, state) => const KasirScreen()),
    GoRoute(path: '/produk', builder: (context, state) => const ProdukScreen()),
    GoRoute(path: '/member', builder: (context, state) => const MemberScreen()),
    GoRoute(
      path: '/member/edit',
      builder: (context, state) =>
          MemberEditScreen(member: state.extra as Map<String, Object?>?),
    ),
    GoRoute(
      path: '/riwayat',
      builder: (context, state) => const RiwayatScreen(),
    ),
    GoRoute(
      path: '/laporan',
      builder: (context, state) => const LaporanScreen(),
    ),
    GoRoute(
      path: '/pembayaran',
      builder: (context, state) => const PembayaranScreen(),
    ),
  ],
);

class KasirApp extends ConsumerWidget {
  const KasirApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Kasir Oleh-Oleh',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    themeMode: ref.watch(themeModeProvider),
    routerConfig: _router,
  );
}
