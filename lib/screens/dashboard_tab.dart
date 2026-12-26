import 'package:material_ui/material_ui.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_sheets.dart';
import '../widgets/common_widgets.dart';
import '../widgets/custom_charts.dart';

class DashboardTab extends StatelessWidget {
  final StorageService store;
  final void Function(int tab) onNavigate;
  final VoidCallback onSwitchVehicle;

  const DashboardTab({
    super.key,
    required this.store,
    required this.onNavigate,
    required this.onSwitchVehicle,
  });

  @override
  Widget build(BuildContext context) {
    final v = store.activeVehicle;
    final health = store.carHealthScore;
    final healthColor = health >= 80
        ? AppColors.primary
        : health >= 55
            ? AppColors.warning
            : AppColors.danger;
    final oilFrac = store.oilLifeFraction;
    final oilColor = oilFrac >= 0.3
        ? AppColors.primary
        : oilFrac >= 0.12
            ? AppColors.warning
            : AppColors.danger;
    final insights = store.smartInsights;
    final accent = Color(v.colorValue);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 98),
      children: [
        // Active Vehicle Hero Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                accent.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.24 : 0.16),
                AppColors.card(context),
              ],
            ),
            border: Border.all(color: accent.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.directions_car_filled_rounded, color: accent, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${v.make} ${v.model} ${v.year}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (v.plate.isNotEmpty) ...[
                              Text(
                                v.plate,
                                style: TextStyle(fontSize: 12, color: AppColors.subtext(context), fontWeight: FontWeight.w600),
                              ),
                              Text(' • ', style: TextStyle(color: AppColors.subtext(context))),
                            ],
                            Text(
                              'بنزين ${v.fuelType}',
                              style: TextStyle(fontSize: 12, color: accent, fontWeight: FontWeight.w700),
                            ),
                            Text(' • ', style: TextStyle(color: AppColors.subtext(context))),
                            Text(
                              v.oilViscosity,
                              style: TextStyle(fontSize: 12, color: AppColors.subtext(context), fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: onSwitchVehicle,
                    tooltip: 'تبديل السيارة',
                    icon: const Icon(Icons.swap_horiz_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => showUpdateOdometerSheet(context, store),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.cardAlt(context).withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.speed_rounded, color: accent, size: 22),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('قراءة العداد الحالية',
                                    style: TextStyle(fontSize: 10.5, color: AppColors.subtext(context))),
                                Text(Fmt.km(v.odometer),
                                    style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
                              ],
                            ),
                            const Spacer(),
                            Icon(Icons.edit_rounded, size: 16, color: AppColors.subtext(context)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Dual Cockpit Gauges: Car Health + Oil Life
        Row(
          children: [
            Expanded(
              child: CockpitCard(
                onTap: () => onNavigate(2),
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
                child: Column(
                  children: [
                    GaugeRing(
                      progress: health / 100.0,
                      size: 104,
                      strokeWidth: 9.5,
                      color: healthColor,
                      centerValue: '$health%',
                      centerLabel: 'صحة السيارة',
                    ),
                    const SizedBox(height: 10),
                    StatusPill(
                      label: store.overdueCount > 0
                          ? '${store.overdueCount} صيانة متأخرة'
                          : store.soonCount > 0
                              ? '${store.soonCount} قريبة الموعد'
                              : 'حالة ممتازة',
                      color: healthColor,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CockpitCard(
                onTap: () {
                  final oil = store.oilItem;
                  if (oil != null) {
                    showMarkMaintenanceDoneSheet(context, store, oil);
                  } else {
                    onNavigate(2);
                  }
                },
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
                child: Column(
                  children: [
                    GaugeRing(
                      progress: oilFrac,
                      size: 104,
                      strokeWidth: 9.5,
                      color: oilColor,
                      centerValue: '${(oilFrac * 100).round()}%',
                      centerLabel: 'عمر الزيت',
                    ),
                    const SizedBox(height: 10),
                    StatusPill(
                      label: store.oilRemainingKm <= 0
                          ? 'غيّر الزيت الآن!'
                          : 'باقي ${Fmt.km(store.oilRemainingKm)}',
                      color: oilColor,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Quick Actions Grid
        const SectionHeader(title: 'إجراءات سريعة'),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.08,
          children: [
            _QuickAction(
              icon: Icons.local_gas_station_rounded,
              label: 'تفويلة بنزين',
              color: AppColors.primary,
              onTap: () => showAddFuelSheet(context, store),
            ),
            _QuickAction(
              icon: Icons.oil_barrel_rounded,
              label: 'تغيير الزيت',
              color: AppColors.warning,
              onTap: () {
                final oil = store.oilItem;
                if (oil != null) {
                  showMarkMaintenanceDoneSheet(context, store, oil);
                } else {
                  showAddServiceRecordSheet(context, store);
                }
              },
            ),
            _QuickAction(
              icon: Icons.build_rounded,
              label: 'تسجيل صيانة',
              color: AppColors.secondary,
              onTap: () => showAddServiceRecordSheet(context, store),
            ),
            _QuickAction(
              icon: Icons.receipt_long_rounded,
              label: 'إضافة مصروف',
              color: AppColors.purple,
              onTap: () => showAddExpenseSheet(context, store),
            ),
            _QuickAction(
              icon: Icons.pin_drop_rounded,
              label: 'احفظ الركنة',
              color: const Color(0xFF14B8A6),
              onTap: () => showSaveParkingSheet(context, store),
            ),
            _QuickAction(
              icon: Icons.auto_awesome_rounded,
              label: 'المساعد الذكي',
              color: AppColors.danger,
              onTap: () => onNavigate(3),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Active Parking Spot Banner if saved
        if (store.parkingSpot != null) ...[
          CockpitCard(
            onTap: () => onNavigate(3),
            borderColor: const Color(0xFF14B8A6).withValues(alpha: 0.45),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14B8A6).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.local_parking_rounded, color: Color(0xFF14B8A6)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('عربيتك مركونة في: ${store.parkingSpot!.label}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                      Text(
                        [
                          if (store.parkingSpot!.floor.isNotEmpty) 'دور ${store.parkingSpot!.floor}',
                          if (store.parkingSpot!.pillar.isNotEmpty) 'عمود ${store.parkingSpot!.pillar}',
                          'منذ ${DateTime.now().difference(store.parkingSpot!.savedAt).inMinutes} دقيقة',
                        ].join(' • '),
                        style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left_rounded),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Monthly Stats Strip
        const SectionHeader(title: 'ملخص الأداء والشهر الحالي'),
        Row(
          children: [
            Expanded(
              child: StatMiniTile(
                label: 'مصروفات الشهر',
                value: Fmt.money(store.monthTotalSpend, store.settings.currency),
                icon: Icons.account_balance_wallet_rounded,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatMiniTile(
                label: 'متوسط الاستهلاك',
                value: '${store.averageKmPerLiter.toStringAsFixed(1)} كم/ل',
                icon: Icons.eco_rounded,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatMiniTile(
                label: 'تكلفة الكيلومتر (وقود)',
                value: '${store.fuelCostPerKm.toStringAsFixed(2)} ج.م',
                icon: Icons.route_rounded,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatMiniTile(
                label: 'المدى المتوقع للتانك',
                value: Fmt.km(store.estimatedTankRangeKm),
                icon: Icons.local_gas_station_rounded,
                color: AppColors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Smart Alerts & Insights
        SectionHeader(
          title: 'تنبيهات واقتراحات ذكية',
          actionText: '${insights.length} تنبيه',
          onAction: () => onNavigate(3),
        ),
        ...insights.take(4).map((ins) {
          final c = severityColor(ins.severity);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CockpitCard(
              borderColor: c.withValues(alpha: 0.35),
              padding: const EdgeInsets.all(14),
              onTap: ins.targetTab != 0 ? () => onNavigate(ins.targetTab) : null,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      ins.severity == 'danger'
                          ? Icons.warning_amber_rounded
                          : ins.severity == 'warning'
                              ? Icons.notifications_active_rounded
                              : ins.severity == 'good'
                                  ? Icons.verified_rounded
                                  : Icons.lightbulb_rounded,
                      color: c,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ins.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                        const SizedBox(height: 3),
                        Text(
                          ins.message,
                          style: TextStyle(fontSize: 12, color: AppColors.subtext(context), height: 1.4),
                        ),
                        if (ins.actionLabel.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            '${ins.actionLabel} ←',
                            style: TextStyle(fontSize: 11.5, color: c, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),

        // Fuel Prices Quick Reference Card (Egypt Dec 2026)
        CockpitCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.local_gas_station_rounded, color: AppColors.primary, size: 19),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('أسعار الوقود في مصر (قابلة للتعديل)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                  ),
                  TextButton(
                    onPressed: () => onNavigate(4),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                    child: const Text('تعديل', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['80', '92', '95', 'سولار', 'غاز'].map((ft) {
                  final price = store.settings.fuelPrices[ft] ?? 0;
                  final active = ft == v.fuelType;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary.withValues(alpha: 0.16) : AppColors.cardAlt(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: active ? AppColors.primary : AppColors.border(context)),
                    ),
                    child: Column(
                      children: [
                        Text(ft, style: TextStyle(fontSize: 11, color: active ? AppColors.primary : AppColors.subtext(context), fontWeight: FontWeight.w700)),
                        Text('${price.toStringAsFixed(2)} ج', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 6-Month Spending Bar Chart
        CockpitCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('تطور المصروفات (آخر 6 أشهر)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  ),
                  Text('الميزانية: ${Fmt.money(store.settings.monthlyBudget)}',
                      style: TextStyle(fontSize: 11, color: AppColors.subtext(context))),
                ],
              ),
              const SizedBox(height: 12),
              MonthlyBarChart(
                data: store.lastSixMonthsSpend,
                budget: store.settings.monthlyBudget,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CockpitCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
