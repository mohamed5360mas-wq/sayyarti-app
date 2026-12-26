import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/car_models.dart';
import '../services/native_bridge.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_sheets.dart';
import '../widgets/common_widgets.dart';
import '../widgets/custom_charts.dart';

class MoreTab extends StatefulWidget {
  final StorageService store;
  const MoreTab({super.key, required this.store});

  @override
  State<MoreTab> createState() => _MoreTabState();
}

class _MoreTabState extends State<MoreTab> {
  int _section = 0; // 0: المصاريف, 1: الأوراق, 2: الدخل والأرباح, 3: الجراج والإعدادات

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 98),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _chip('المصاريف والميزانية', Icons.pie_chart_rounded, 0),
              _chip('أوراق السيارة', Icons.folder_special_rounded, 1),
              _chip('الدخل والأرباح', Icons.trending_up_rounded, 2),
              _chip('الجراج والإعدادات', Icons.settings_rounded, 3),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_section == 0) _buildExpenses(context),
        if (_section == 1) _buildDocuments(context),
        if (_section == 2) _buildEarnings(context),
        if (_section == 3) _buildGarageAndSettings(context),
      ],
    );
  }

  Widget _chip(String label, IconData icon, int idx) {
    final sel = _section == idx;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: ChoiceChip(
        avatar: Icon(icon, size: 17, color: sel ? const Color(0xFF041C17) : AppColors.primary),
        label: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.2, color: sel ? const Color(0xFF041C17) : null)),
        selected: sel,
        selectedColor: AppColors.primary,
        onSelected: (_) => setState(() => _section = idx),
      ),
    );
  }

  Widget _buildExpenses(BuildContext context) {
    final store = widget.store;
    final budget = store.settings.monthlyBudget;
    final spend = store.monthTotalSpend;
    final frac = budget > 0 ? (spend / budget).clamp(0.0, 1.0) : 0.0;
    final over = budget > 0 && spend > budget;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CockpitCard(
          borderColor: over ? AppColors.danger.withValues(alpha: 0.5) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('ميزانية السيارة لهذا الشهر', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  ),
                  TextButton(
                    onPressed: () => _editBudgetDialog(context, store),
                    child: const Text('تعديل'),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Fmt.money(spend),
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: over ? AppColors.danger : AppColors.primary),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text('من ${Fmt.money(budget)}', style: TextStyle(color: AppColors.subtext(context), fontSize: 12.5)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: frac,
                  minHeight: 10,
                  backgroundColor: AppColors.cardAlt(context),
                  color: over ? AppColors.danger : AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('وقود: ${Fmt.money(store.monthFuelTotal)}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                  Text('صيانة: ${Fmt.money(store.monthMaintenanceTotal)}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                  Text('أخرى: ${Fmt.money(store.monthOtherExpenseTotal)}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CockpitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('توزيع مصروفات الشهر حسب الفئة', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 12),
              DonutChart(slices: store.expenseBreakdownByCategory),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionHeader(
          title: 'سجل المصاريف الأخرى (${store.activeExpenses.length})',
          actionText: '+ إضافة مصروف',
          onAction: () => showAddExpenseSheet(context, store),
        ),
        ...store.activeExpenses.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CockpitCard(
                padding: const EdgeInsets.all(13),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.purple.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(categoryIcon(e.category), color: AppColors.purple, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                          Text('${e.category} • ${Fmt.date(e.date)}',
                              style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
                        ],
                      ),
                    ),
                    Text(Fmt.money(e.amount), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    IconButton(
                      onPressed: () {
                        store.deleteExpense(e.id);
                        showToast(context, 'تم حذف المصروف');
                      },
                      icon: Icon(Icons.delete_outline_rounded, size: 19, color: AppColors.subtext(context)),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildDocuments(BuildContext context) {
    final store = widget.store;
    final now = DateTime.now();
    final docs = store.activeDocuments;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'محفظة أوراق العربية والتنبيهات (${docs.length})',
          actionText: '+ إضافة مستند',
          onAction: () => showAddDocumentSheet(context, store),
        ),
        if (docs.isEmpty)
          CockpitCard(
            child: Column(
              children: [
                const Icon(Icons.folder_open_rounded, size: 42, color: AppColors.primary),
                const SizedBox(height: 8),
                const Text('احفظ مواعيد رخصة السيارة، القيادة، والتأمين'),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () => showAddDocumentSheet(context, store),
                  child: const Text('إضافة أول مستند'),
                ),
              ],
            ),
          ),
        ...docs.map((d) {
          final left = d.daysLeft(now);
          final color = left < 0
              ? AppColors.danger
              : left <= d.reminderDays
                  ? AppColors.warning
                  : AppColors.primary;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CockpitCard(
              borderColor: color.withValues(alpha: 0.4),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.verified_user_rounded, color: color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                            Text('${d.type}${d.docNumber.isNotEmpty ? ' • ${d.docNumber}' : ''}',
                                style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
                          ],
                        ),
                      ),
                      StatusPill(
                        label: left < 0 ? 'منتهي (${-left}ي)' : 'باقي $left يوم',
                        color: color,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (d.notes.isNotEmpty)
                    Text(d.notes, style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('ينتهي في: ${Fmt.date(d.expiryDate)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () {
                          store.renewDocument(d, DateTime.now().add(const Duration(days: 365)));
                          showToast(context, 'تم تجديد المستند لمدة سنة جديدة!');
                        },
                        icon: const Icon(Icons.autorenew_rounded, size: 17),
                        label: const Text('تجديد +سنة'),
                      ),
                      IconButton(
                        onPressed: () => store.deleteDocument(d.id),
                        icon: Icon(Icons.delete_outline_rounded, size: 19, color: AppColors.subtext(context)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildEarnings(BuildContext context) {
    final store = widget.store;
    final list = store.activeEarnings;
    final earn = store.monthEarningsTotal;
    final spend = store.monthTotalSpend;
    final net = store.monthNetProfit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CockpitCard(
          borderColor: (net >= 0 ? AppColors.primary : AppColors.danger).withValues(alpha: 0.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('حاسبة صافي الربح (للسائقين وأوبر / إن درايف)',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _profitStat('دخل الشهر', Fmt.money(earn), AppColors.primary)),
                  Expanded(child: _profitStat('مصاريف الشهر', Fmt.money(spend), AppColors.warning)),
                  Expanded(child: _profitStat('الصافي', Fmt.money(net), net >= 0 ? AppColors.primary : AppColors.danger)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionHeader(
          title: 'سجل الدخل (${list.length})',
          actionText: '+ تسجيل دخل',
          onAction: () => showAddEarningSheet(context, store),
        ),
        if (list.isEmpty)
          const CockpitCard(child: Center(child: Text('لا يوجد دخل مسجل بعد — أضف وردية أو رحلاتك لحساب صافي الربح'))),
        ...list.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CockpitCard(
                padding: const EdgeInsets.all(13),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.savings_rounded, color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.platform, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                          Text('${Fmt.date(e.date)} • ${e.trips} رحلة • ${e.hours} ساعة',
                              style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
                        ],
                      ),
                    ),
                    Text('+${Fmt.money(e.amount)}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
                    IconButton(
                      onPressed: () => store.deleteEarning(e.id),
                      icon: Icon(Icons.delete_outline_rounded, size: 19, color: AppColors.subtext(context)),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _profitStat(String label, String val, Color c) {
    return Column(
      children: [
        FittedBox(
          child: Text(val, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: c)),
        ),
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.subtext(context))),
      ],
    );
  }

  Widget _buildGarageAndSettings(BuildContext context) {
    final store = widget.store;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'جراج سياراتي (${store.vehicles.length})',
          actionText: '+ إضافة سيارة',
          onAction: () => showAddVehicleSheet(context, store),
        ),
        ...store.vehicles.map((v) {
          final isAct = v.id == store.activeVehicle.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: CockpitCard(
              borderColor: isAct ? Color(v.colorValue) : null,
              padding: const EdgeInsets.all(13),
              onTap: () => store.setActiveVehicle(v.id),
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
                        Row(
                          children: [
                            Text('${v.make} ${v.model} ${v.year}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                            if (isAct) ...[
                              const SizedBox(width: 6),
                              const StatusPill(label: 'نشطة', color: AppColors.primary),
                            ],
                          ],
                        ),
                        Text('${Fmt.km(v.odometer)} • بنزين ${v.fuelType} • زيت ${v.oilViscosity}',
                            style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => showAddVehicleSheet(context, store, edit: v),
                    icon: const Icon(Icons.edit_rounded, size: 19),
                  ),
                  if (store.vehicles.length > 1)
                    IconButton(
                      onPressed: () => store.deleteVehicle(v.id),
                      icon: const Icon(Icons.delete_outline_rounded, size: 19, color: AppColors.danger),
                    ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        const SectionHeader(title: 'التقارير والنسخ الاحتياطي'),
        CockpitCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.share_rounded, color: AppColors.primary),
                title: const Text('مشاركة تقرير السيارة الكامل', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('مثالي عند بيع العربية لإثبات تاريخ الصيانة', style: TextStyle(fontSize: 11.5)),
                onTap: () async {
                  final text = store.exportSummaryReport();
                  final ok = await NativeBridge.shareText(text, subject: 'تقرير ${store.activeVehicle.name}');
                  if (!ok && context.mounted) {
                    await Clipboard.setData(ClipboardData(text: text));
                    if (context.mounted) showToast(context, 'تم نسخ التقرير للحافظة');
                  }
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.backup_rounded, color: AppColors.secondary),
                title: const Text('نسخ احتياطي JSON للحافظة', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('احفظ نسخة من كل بياناتك في أي مكان آمن', style: TextStyle(fontSize: 11.5)),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: store.exportBackupJson()));
                  if (context.mounted) showToast(context, 'تم نسخ النسخة الاحتياطية JSON للحافظة!');
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.restore_rounded, color: AppColors.warning),
                title: const Text('استعادة من نسخة احتياطية JSON', style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () => _restoreBackupDialog(context, store),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SectionHeader(title: 'الإعدادات وأسعار الوقود'),
        CockpitCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_rounded, color: AppColors.primary),
                title: const Text('الوضع الليلي (Cockpit Dark)', style: TextStyle(fontWeight: FontWeight.w700)),
                value: store.settings.isDarkMode,
                onChanged: (_) => store.toggleTheme(),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.local_gas_station_rounded, color: AppColors.warning),
                title: const Text('تحديث أسعار الوقود في مصر', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('بنزين 80 / 92 / 95 / سولار / غاز', style: TextStyle(fontSize: 11.5)),
                onTap: () => _editFuelPricesDialog(context, store),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.cleaning_services_rounded, color: AppColors.danger),
                title: const Text('مسح البيانات التجريبية والبدء بعربيتي', style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () => _startFreshDialog(context, store),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.auto_fix_high_rounded, color: AppColors.secondary),
                title: const Text('إعادة تحميل البيانات التجريبية', style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () async {
                  await store.restoreSampleData();
                  if (context.mounted) showToast(context, 'تم تحميل البيانات التجريبية');
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            'سيارتي v1.0.0 — يعمل بالكامل أوفلاين • بياناتك محفوظة على جهازك فقط',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.subtext(context)),
          ),
        ),
      ],
    );
  }

  void _editBudgetDialog(BuildContext context, StorageService store) {
    final ctrl = TextEditingController(text: store.settings.monthlyBudget.round().toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعديل الميزانية الشهرية', style: TextStyle(fontWeight: FontWeight.w800)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'الميزانية (${store.settings.currency})'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text) ?? 5500;
              store.updateSettings(store.settings.copyWith(monthlyBudget: val));
              Navigator.pop(ctx);
              showToast(context, 'تم تحديث الميزانية الشهرية');
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _editFuelPricesDialog(BuildContext context, StorageService store) {
    final controllers = <String, TextEditingController>{};
    for (final k in ['80', '92', '95', 'سولار', 'غاز', 'كهرباء']) {
      controllers[k] = TextEditingController(text: (store.settings.fuelPrices[k] ?? 0).toStringAsFixed(2));
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعديل أسعار الوقود', style: TextStyle(fontWeight: FontWeight.w800)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: controllers.entries
                .map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TextField(
                        controller: e.value,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: '${e.key} (ج.م)'),
                      ),
                    ))
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              final defaults = AppSettings.defaultEgyptPrices();
              store.updateSettings(store.settings.copyWith(fuelPrices: defaults));
              Navigator.pop(ctx);
              showToast(context, 'تم استعادة تسعيرة مصر ديسمبر 2026');
            },
            child: const Text('تسعيرة مصر 2026'),
          ),
          FilledButton(
            onPressed: () {
              final updated = <String, double>{};
              controllers.forEach((k, c) => updated[k] = double.tryParse(c.text) ?? 0);
              store.updateSettings(store.settings.copyWith(fuelPrices: updated));
              Navigator.pop(ctx);
              showToast(context, 'تم حفظ أسعار الوقود الجديدة');
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _restoreBackupDialog(BuildContext context, StorageService store) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('استعادة نسخة احتياطية', style: TextStyle(fontWeight: FontWeight.w800)),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          decoration: const InputDecoration(hintText: 'الصق نص JSON الاحتياطي هنا...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              final ok = await store.importBackupJson(ctrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                showToast(context, ok ? 'تمت استعادة البيانات بنجاح!' : 'صيغة JSON غير صحيحة', isError: !ok);
              }
            },
            child: const Text('استعادة'),
          ),
        ],
      ),
    );
  }

  void _startFreshDialog(BuildContext context, StorageService store) {
    final makeCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final odoCtrl = TextEditingController(text: '0');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ابدأ بسجل عربيتك الحقيقي', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('سيتم مسح البيانات التجريبية وإضافة سيارتك مع جدول صيانة افتراضي جاهز.',
                style: TextStyle(fontSize: 12.5)),
            const SizedBox(height: 10),
            TextField(controller: makeCtrl, decoration: const InputDecoration(labelText: 'الماركة')),
            const SizedBox(height: 8),
            TextField(controller: modelCtrl, decoration: const InputDecoration(labelText: 'الموديل')),
            const SizedBox(height: 8),
            TextField(controller: odoCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'العداد الحالي (كم)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              final car = Vehicle(
                id: store.newId('v'),
                name: modelCtrl.text.trim().isEmpty ? 'سيارتي' : modelCtrl.text.trim(),
                make: makeCtrl.text.trim(),
                model: modelCtrl.text.trim().isEmpty ? 'سيارتي' : modelCtrl.text.trim(),
                year: DateTime.now().year,
                plate: '',
                colorValue: 0xFF00D4AA,
                odometer: int.tryParse(odoCtrl.text) ?? 0,
                fuelType: '92',
                tankLiters: 50,
                oilViscosity: '5W-30',
              );
              await store.clearAllDataAndStartFresh(car);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) showToast(context, 'أهلاً بعربيتك الجديدة في سيارتي!');
            },
            child: const Text('بدء جديد'),
          ),
        ],
      ),
    );
  }
}
