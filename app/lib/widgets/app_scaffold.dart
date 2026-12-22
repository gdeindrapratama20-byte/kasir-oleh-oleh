import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/store_providers.dart';

class AppScaffold extends ConsumerWidget {
  const AppScaffold({
    required this.title,
    required this.selectedIndex,
    required this.body,
    this.action,
    super.key,
  });

  final String title;
  final int selectedIndex;
  final Widget body;
  final Widget? action;

  static const _routes = [
    '/kasir',
    '/produk',
    '/member',
    '/riwayat',
    '/laporan',
  ];
  static const _labels = ['Kasir', 'Produk', 'Member', 'Riwayat', 'Laporan'];
  static const _icons = [
    Icons.point_of_sale_outlined,
    Icons.inventory_2_outlined,
    Icons.people_outline,
    Icons.receipt_long_outlined,
    Icons.bar_chart_rounded,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RASA NUSANTARA',
            style: TextStyle(fontSize: 11, letterSpacing: 1.2),
          ),
          Text(title, style: const TextStyle(fontSize: 20)),
        ],
      ),
      actions: [
        if (action != null) action!,
        PopupMenuButton<ThemeMode>(
          tooltip: 'Tampilan tema',
          icon: Icon(switch (ref.watch(themeModeProvider)) {
            ThemeMode.dark => Icons.dark_mode_outlined,
            ThemeMode.light => Icons.light_mode_outlined,
            ThemeMode.system => Icons.brightness_auto_outlined,
          }),
          onSelected: (mode) async {
            ref.read(themeModeProvider.notifier).state = mode;
            final preferences = await SharedPreferences.getInstance();
            await preferences.setString('theme_mode', mode.name);
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: ThemeMode.system, child: Text('Ikuti sistem')),
            PopupMenuItem(value: ThemeMode.light, child: Text('Mode terang')),
            PopupMenuItem(value: ThemeMode.dark, child: Text('Mode gelap')),
          ],
        ),
      ],
    ),
    body: SafeArea(child: body),
    bottomNavigationBar: NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) => context.go(_routes[index]),
      destinations: List.generate(
        _labels.length,
        (index) => NavigationDestination(
          key: Key('nav-${_labels[index].toLowerCase()}'),
          icon: Icon(_icons[index]),
          label: _labels[index],
        ),
      ),
    ),
  );
}
