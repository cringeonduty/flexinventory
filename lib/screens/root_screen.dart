import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'inventory_screen.dart';
import 'purchases_screen.dart';
import 'history_screen.dart';
import 'add_edit_item_screen.dart';
import '../services/inventory_store.dart';
import '../services/app_settings.dart';
import '../theme/app_theme.dart';
import '../l10n/strings.dart';
import '../utils/responsive.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;
  final _store = InventoryStore.instance;

  final List<Widget> _screens = const [
    HomeScreen(),
    InventoryScreen(),
    PurchasesScreen(),
    HistoryScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() => setState(() {});

  Future<void> _openAddItem() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditItemScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lowStockCount =
        AppSettings.instance.lowStockNotificationsEnabled ? _store.lowStockItems.length : 0;

    if (isWide(context)) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              backgroundColor: AppColors.surface,
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: FloatingActionButton.small(
                  onPressed: _openAddItem,
                  backgroundColor: AppColors.accent,
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ),
              destinations: [
                NavigationRailDestination(icon: const Icon(Icons.home_outlined), label: Text(Strings.navHome)),
                NavigationRailDestination(icon: const Icon(Icons.inventory_2_outlined), label: Text(Strings.navInventory)),
                NavigationRailDestination(
                  icon: Badge(
                    isLabelVisible: lowStockCount > 0,
                    label: Text('$lowStockCount'),
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                  label: Text(Strings.navPurchases),
                ),
                NavigationRailDestination(icon: const Icon(Icons.history), label: Text(Strings.navHistory)),
              ],
              selectedIconTheme: const IconThemeData(color: AppColors.accent),
              unselectedIconTheme:  IconThemeData(color: AppColors.textMuted),
              selectedLabelTextStyle: const TextStyle(color: AppColors.accent),
              unselectedLabelTextStyle:  TextStyle(color: AppColors.textMuted),
            ),
             VerticalDivider(width: 1, color: AppColors.divider),
            Expanded(child: IndexedStack(index: _index, children: _screens)),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 60,
          decoration:  BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavButton(
                icon: Icons.home_outlined,
                label: Strings.navHome,
                selected: _index == 0,
                onTap: () => setState(() => _index = 0),
              ),
              _NavButton(
                icon: Icons.inventory_2_outlined,
                label: Strings.navInventory,
                selected: _index == 1,
                onTap: () => setState(() => _index = 1),
              ),
              _NavButton(
                icon: Icons.add_circle_outline,
                label: Strings.navAdd,
                selected: false,
                onTap: _openAddItem,
              ),
              _NavButton(
                icon: Icons.shopping_cart_outlined,
                label: Strings.navPurchases,
                selected: _index == 2,
                onTap: () => setState(() => _index = 2),
                badgeCount: lowStockCount,
              ),
              _NavButton(
                icon: Icons.history,
                label: Strings.navHistory,
                selected: _index == 3,
                onTap: () => setState(() => _index = 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accent : AppColors.textMuted;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, color: color, size: 24),
              if (badgeCount > 0)
                Positioned(
                  top: -2,
                  right: -6,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: AppColors.statusEmpty,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                    child: Text(
                      '$badgeCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: color, fontSize: 11)),
        ],
      ),
    );
  }
}
