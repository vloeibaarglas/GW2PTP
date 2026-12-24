/// Home shell: bottom navigation over the three screens, wallet coins in
/// the app bar, the stale-data banner, and refresh-on-resume for passive
/// mode.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../api/permissions.dart';
import '../../state/app_state.dart';
import '../../state/app_update_state.dart';
import '../widgets/coins_text.dart';
import '../widgets/notice_banner.dart';
import '../widgets/stale_banner.dart';
import 'held_screen.dart';
import 'inventory_screen.dart';
import 'orders_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _tab = 0;

  static const _titles = ['Listings', 'Deliveries', 'Holdings'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Auto-check for app updates on open when the toggle is on and a
    // check is due (3 days); a no-op otherwise.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppUpdateState>().maybeAutoCheck();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // ignore: discarded_futures
      context.read<AppState>().onResumed();
      // ignore: discarded_futures
      context.read<AppUpdateState>().maybeAutoCheck();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    // Dot on the Settings gear while an update is waiting: auto-check
    // only *finds* a release, so without this there is no prompt at all
    // outside the Settings menu.
    final updates = context.watch<AppUpdateState>();
    final updateWaiting = updates.status == UpdateStatus.available;
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tab]),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: CoinsText(
                app.walletCoins,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.settings_outlined),
                if (updateWaiting)
                  Positioned(
                    right: -1,
                    top: -1,
                    child: Container(
                      key: const Key('update-available-dot'),
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).colorScheme.surface,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            tooltip: updateWaiting
                ? 'Settings — update available'
                : 'Settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const StaleBanner(),
            if (app.hasMissingPermissions)
              NoticeBanner(
                icon: Icons.key_off_outlined,
                text:
                    'API key is missing: ${app.missingPermissions.map(displayPermissionName).join(', ')}. '
                    'Some sections will stay empty — tap for details.',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: const [
                  OrdersScreen(),
                  HeldScreen(),
                  InventoryScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Color(0xFFEEE3C6)),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (i) => setState(() => _tab = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.swap_horiz_outlined),
              activeIcon: Icon(Icons.swap_horiz),
              label: 'Listings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inbox_outlined),
              activeIcon: Icon(Icons.inbox),
              label: 'Deliveries',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              activeIcon: Icon(Icons.inventory_2),
              label: 'Holdings',
            ),
          ],
        ),
      ),
    );
  }
}
