import 'package:material_ui/material_ui.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_sheets.dart';
import '../widgets/common_widgets.dart';
import 'dashboard_tab.dart';
import 'fuel_tab.dart';
import 'maintenance_tab.dart';
import 'more_tab.dart';
import 'smart_tab.dart';

class HomeShell extends StatefulWidget {
  final StorageService store;
  const HomeShell({super.key, required this.store});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  static const _titles = [
    'سيارتي',
    'الوقود والاستهلاك',
    'الصيانة والزيت',
    'الذكي والطوارئ',
    'المصاريف والأوراق',
  ];

  void _showVehicleSwitcher() {
    final store = widget.store;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: AppColors.border(ctx),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const Text('اختر السيارة النشطة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ...store.vehicles.map((v) {
              final act = v.id == store.activeVehicle.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CockpitCard(
                  borderColor: act ? Color(v.colorValue) : null,
                  padding: const EdgeInsets.all(12),
                  onTap: () {
                    store.setActiveVehicle(v.id);
                    Navigator.pop(ctx);
                  },
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(v.colorValue).withValues(alpha: 0.2),
                        child: Icon(Icons.directions_car_rounded, color: Color(v.colorValue)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${v.make} ${v.model} ${v.year}', style: const TextStyle(fontWeight: FontWeight.w800)),
                            Text('${Fmt.km(v.odometer)} • ${v.plate.isEmpty ? 'بنزين ${v.fuelType}' : v.plate}',
                                style: TextStyle(fontSize: 11.5, color: AppColors.subtext(ctx))),
                          ],
                        ),
                      ),
                      if (act) Icon(Icons.check_circle_rounded, color: Color(v.colorValue)),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                showAddVehicleSheet(context, store);
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة سيارة جديدة للجراج', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickAddMenu() {
    final store = widget.store;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: AppColors.border(ctx),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const Text('إضافة سريعة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.1,
              children: [
                _menuTile(ctx, Icons.local_gas_station_rounded, 'تفويلة بنزين', AppColors.primary, () => showAddFuelSheet(context, store)),
                _menuTile(ctx, Icons.oil_barrel_rounded, 'تغيير زيت', AppColors.warning, () {
                  final oil = store.oilItem;
                  if (oil != null) {
                    showMarkMaintenanceDoneSheet(context, store, oil);
                  } else {
                    showAddServiceRecordSheet(context, store);
                  }
                }),
                _menuTile(ctx, Icons.build_rounded, 'سجل صيانة', AppColors.secondary, () => showAddServiceRecordSheet(context, store)),
                _menuTile(ctx, Icons.receipt_long_rounded, 'مصروف', AppColors.purple, () => showAddExpenseSheet(context, store)),
                _menuTile(ctx, Icons.speed_rounded, 'تحديث عداد', const Color(0xFF22C55E), () => showUpdateOdometerSheet(context, store)),
                _menuTile(ctx, Icons.pin_drop_rounded, 'مكان ركنة', const Color(0xFF14B8A6), () => showSaveParkingSheet(context, store)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuTile(BuildContext ctx, IconData icon, String label, Color color, VoidCallback onTap) {
    return CockpitCard(
      onTap: () {
        Navigator.pop(ctx);
        onTap();
      },
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final pages = [
      DashboardTab(
        store: store,
        onNavigate: (i) => setState(() => _tabIndex = i),
        onSwitchVehicle: _showVehicleSwitcher,
      ),
      FuelTab(store: store),
      MaintenanceTab(store: store),
      SmartTab(store: store),
      MoreTab(store: store),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.electric_car_rounded, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              _titles[_tabIndex],
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => store.toggleTheme(),
            tooltip: 'تبديل الوضع الليلي/النهاري',
            icon: Icon(
              store.settings.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(index: _tabIndex, children: pages),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showQuickAddMenu,
        backgroundColor: AppColors.primary,
        foregroundColor: const Color(0xFF041C17),
        icon: const Icon(Icons.add_rounded, size: 22),
        label: const Text('تسجيل سريع', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'الرئيسية',
          ),
          const NavigationDestination(
            icon: Icon(Icons.local_gas_station_outlined),
            selectedIcon: Icon(Icons.local_gas_station_rounded),
            label: 'الوقود',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: store.overdueCount > 0,
              label: Text('${store.overdueCount}'),
              child: const Icon(Icons.build_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: store.overdueCount > 0,
              label: Text('${store.overdueCount}'),
              child: const Icon(Icons.build_rounded),
            ),
            label: 'الصيانة',
          ),
          const NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'الذكي',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'المزيد',
          ),
        ],
      ),
    );
  }
}
