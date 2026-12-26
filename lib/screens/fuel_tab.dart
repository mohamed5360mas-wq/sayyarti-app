import 'package:material_ui/material_ui.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_sheets.dart';
import '../widgets/common_widgets.dart';
import '../widgets/custom_charts.dart';

class FuelTab extends StatefulWidget {
  final StorageService store;
  const FuelTab({super.key, required this.store});

  @override
  State<FuelTab> createState() => _FuelTabState();
}

class _FuelTabState extends State<FuelTab> {
  int _section = 0; // 0: السجل والتحليل, 1: حاسبة المشوار, 2: مقارنة البنزين والغاز
  final _distCtrl = TextEditingController(text: '220');
  final _peopleCtrl = TextEditingController(text: '1');
  bool _roundTrip = true;
  final _monthlyKmCtrl = TextEditingController(text: '1500');

  @override
  void dispose() {
    _distCtrl.dispose();
    _peopleCtrl.dispose();
    _monthlyKmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 98),
      children: [
        // Top Segmented Switch
        CockpitCard(
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              _segBtn('السجل والتحليل', 0),
              _segBtn('حاسبة المشوار', 1),
              _segBtn('بنزين vs غاز', 2),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_section == 0) _buildLogsAndCharts(context, store),
        if (_section == 1) _buildTripCalculator(context, store),
        if (_section == 2) _buildFuelComparison(context, store),
      ],
    );
  }

  Widget _segBtn(String label, int index) {
    final sel = _section == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _section = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: sel ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: sel ? const Color(0xFF041C17) : AppColors.subtext(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogsAndCharts(BuildContext context, StorageService store) {
    final series = store.fuelEfficiencySeries;
    final logs = store.activeFuelLogs;
    final totalLiters = logs.fold<double>(0, (s, l) => s + l.liters);
    final totalPaid = logs.fold<double>(0, (s, l) => s + l.totalCost);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: StatMiniTile(
                label: 'كم / لتر',
                value: store.averageKmPerLiter.toStringAsFixed(1),
                icon: Icons.speed_rounded,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatMiniTile(
                label: 'لتر / 100 كم',
                value: store.averageLitersPer100Km.toStringAsFixed(1),
                icon: Icons.water_drop_rounded,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatMiniTile(
                label: 'ج.م / كم',
                value: store.fuelCostPerKm.toStringAsFixed(2),
                icon: Icons.payments_rounded,
                color: AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        CockpitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('تطور كفاءة استهلاك الوقود (كم/لتر)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 4),
              Text('كلما ارتفع الخط كانت عربيتك أكثر توفيراً', style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
              const SizedBox(height: 12),
              TrendLineChart(
                values: series.map((e) => e.kmPerL).toList(),
                labels: series.map((e) => Fmt.dateShort(e.date)).toList(),
                lineColor: AppColors.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CockpitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('تطور سعر اللتر المسجل (ج.م)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 12),
              TrendLineChart(
                values: logs.reversed.map((e) => e.pricePerLiter).toList(),
                labels: logs.reversed.map((e) => Fmt.dateShort(e.date)).toList(),
                lineColor: AppColors.warning,
                height: 140,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: CockpitCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text('إجمالي اللترات المسجلة', style: TextStyle(fontSize: 11, color: AppColors.subtext(context))),
                    Text('${totalLiters.toStringAsFixed(1)} لتر', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CockpitCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text('إجمالي الإنفاق', style: TextStyle(fontSize: 11, color: AppColors.subtext(context))),
                    Text(Fmt.money(totalPaid), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SectionHeader(
          title: 'سجل التفويلات (${logs.length})',
          actionText: '+ إضافة تفويلة',
          onAction: () => showAddFuelSheet(context, store),
        ),
        if (logs.isEmpty)
          CockpitCard(
            child: Column(
              children: [
                const Icon(Icons.local_gas_station_rounded, size: 42, color: AppColors.primary),
                const SizedBox(height: 8),
                const Text('لا توجد تفويلات مسجلة بعد', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => showAddFuelSheet(context, store),
                  child: const Text('سجّل أول تفويلة'),
                ),
              ],
            ),
          ),
        ...logs.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CockpitCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.local_gas_station_rounded, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(Fmt.money(f.totalCost), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                              const SizedBox(width: 8),
                              StatusPill(label: f.fuelType, color: AppColors.secondary),
                              if (f.isFullTank) ...[
                                const SizedBox(width: 4),
                                const StatusPill(label: 'كاملة', color: AppColors.primary),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${f.liters.toStringAsFixed(1)} لتر × ${f.pricePerLiter.toStringAsFixed(2)} ج.م • ${Fmt.km(f.odometer)}',
                            style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context)),
                          ),
                          Text(
                            '${Fmt.date(f.date)}${f.station.isNotEmpty ? ' • ${f.station}' : ''}',
                            style: TextStyle(fontSize: 11, color: AppColors.subtext(context)),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        store.deleteFuelLog(f.id);
                        showToast(context, 'تم حذف التفويلة');
                      },
                      icon: Icon(Icons.delete_outline_rounded, color: AppColors.subtext(context), size: 20),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildTripCalculator(BuildContext context, StorageService store) {
    final baseDist = double.tryParse(_distCtrl.text) ?? 0;
    final totalDist = _roundTrip ? baseDist * 2 : baseDist;
    final people = (int.tryParse(_peopleCtrl.text) ?? 1).clamp(1, 50);
    final kml = store.averageKmPerLiter;
    final litersNeeded = kml > 0 ? totalDist / kml : 0;
    final fuelCost = litersNeeded * store.currentFuelPrice;
    final perPerson = fuelCost / people;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CockpitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('حاسبة تكلفة المشوار وتقسيم البنزين', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 4),
              Text('مبنية على استهلاك سيارتك الفعلي (${kml.toStringAsFixed(1)} كم/لتر) وسعر بنزين ${store.activeVehicle.fuelType} (${store.currentFuelPrice.toStringAsFixed(2)} ج.م)',
                  style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
              const SizedBox(height: 14),
              TextField(
                controller: _distCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'المسافة (كم) — اتجاه واحد',
                  prefixIcon: Icon(Icons.route_rounded),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: [
                  ('السخنة 140كم', 140),
                  ('إسكندرية 220كم', 220),
                  ('الساحل 320كم', 320),
                  ('الغردقة 460كم', 460),
                  ('شرم 500كم', 500),
                ].map((p) => ActionChip(
                  label: Text(p.$1, style: const TextStyle(fontSize: 11)),
                  onPressed: () => setState(() => _distCtrl.text = p.$2.toString()),
                )).toList(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _peopleCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'عدد الركاب لتقسيم التكلفة',
                        prefixIcon: Icon(Icons.group_rounded),
                      ),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('ذهاب وعودة (×2)', style: TextStyle(fontWeight: FontWeight.w700)),
                value: _roundTrip,
                onChanged: (v) => setState(() => _roundTrip = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              colors: [AppColors.primary.withValues(alpha: 0.22), AppColors.card(context)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.45)),
          ),
          child: Column(
            children: [
              Text('إجمالي تكلفة الوقود للمشوار', style: TextStyle(color: AppColors.subtext(context), fontSize: 12.5)),
              const SizedBox(height: 4),
              Text(
                Fmt.money(fuelCost, store.settings.currency),
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.primary),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _calcMetric('المسافة الكلية', Fmt.km(totalDist)),
                  _calcMetric('الوقود المطلوب', '${litersNeeded.toStringAsFixed(1)} لتر'),
                  _calcMetric('نصيب الفرد', Fmt.money(perPerson)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFuelComparison(BuildContext context, StorageService store) {
    final monthlyKm = double.tryParse(_monthlyKmCtrl.text) ?? 1500;
    final kml = store.averageKmPerLiter;
    final monthlyLiters = kml > 0 ? monthlyKm / kml : 0;
    final p80 = store.settings.fuelPrices['80'] ?? 22.75;
    final p92 = store.settings.fuelPrices['92'] ?? 24.50;
    final p95 = store.settings.fuelPrices['95'] ?? 26.50;
    final pGas = store.settings.fuelPrices['غاز'] ?? 15.50;

    final c80 = monthlyLiters * p80;
    final c92 = monthlyLiters * p92;
    final c95 = monthlyLiters * p95;
    // 1 m3 CNG ≈ 1.05 L gasoline efficiency
    final cGas = (monthlyLiters / 1.05) * pGas;
    final savingsVs92 = c92 - cGas;
    final yearlySavings = savingsVs92 * 12;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CockpitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('حاسبة توفير الغاز الطبيعي ومقارنة البنزين', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 4),
              Text('احسب فرق التكلفة الشهرية والسنوية حسب ممشاك الفعلي',
                  style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
              const SizedBox(height: 12),
              TextField(
                controller: _monthlyKmCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'الممشى الشهري المتوقع (كم)',
                  prefixIcon: Icon(Icons.calendar_month_rounded),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: [1000, 1500, 2500, 4000, 6000].map((km) => ActionChip(
                  label: Text('$km كم'),
                  onPressed: () => setState(() => _monthlyKmCtrl.text = km.toString()),
                )).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...[
          ('بنزين 95', c95, AppColors.danger, '${p95.toStringAsFixed(2)} ج.م/لتر'),
          ('بنزين 92', c92, AppColors.warning, '${p92.toStringAsFixed(2)} ج.م/لتر'),
          ('بنزين 80', c80, AppColors.secondary, '${p80.toStringAsFixed(2)} ج.م/لتر'),
          ('غاز طبيعي (CNG)', cGas, AppColors.primary, '${pGas.toStringAsFixed(2)} ج.م/م³'),
        ].map((row) {
          final frac = c95 > 0 ? (row.$2 / c95).clamp(0.1, 1.0) : 0.1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CockpitCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(row.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
                      Text(Fmt.money(row.$2), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: row.$3)),
                      Text(' / شهر', style: TextStyle(fontSize: 11, color: AppColors.subtext(context))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: frac,
                      minHeight: 8,
                      backgroundColor: AppColors.cardAlt(context),
                      color: row.$3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('السعر: ${row.$4} • سنوياً: ${Fmt.money(row.$2 * 12)}',
                      style: TextStyle(fontSize: 11, color: AppColors.subtext(context))),
                ],
              ),
            ),
          );
        }),
        CockpitCard(
          borderColor: AppColors.primary.withValues(alpha: 0.45),
          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
          child: Column(
            children: [
              const Text('التوفير المتوقع بالتحويل للغاز الطبيعي (مقارنة بـ 92)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
              const SizedBox(height: 6),
              Text('${Fmt.money(savingsVs92)} / شهر  •  ${Fmt.money(yearlySavings)} / سنة',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: AppColors.primary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _calcMetric(String label, String val) {
    return Column(
      children: [
        Text(val, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.subtext(context))),
      ],
    );
  }
}
