import 'package:material_ui/material_ui.dart';
import '../models/car_models.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_sheets.dart';
import '../widgets/common_widgets.dart';

class MaintenanceTab extends StatefulWidget {
  final StorageService store;
  const MaintenanceTab({super.key, required this.store});

  @override
  State<MaintenanceTab> createState() => _MaintenanceTabState();
}

class _MaintenanceTabState extends State<MaintenanceTab> {
  int _section = 0; // 0: الجدول والتذكيرات, 1: السجل, 2: فحص السفر
  String _filterCat = 'الكل';

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 98),
      children: [
        CockpitCard(
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              _segBtn('جدول الصيانة', 0),
              _segBtn('السجل التاريخي', 1),
              _segBtn('فحص قبل السفر', 2),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_section == 0) _buildSchedule(context, store),
        if (_section == 1) _buildHistory(context, store),
        if (_section == 2) _buildChecklist(context, store),
      ],
    );
  }

  Widget _segBtn(String label, int idx) {
    final sel = _section == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _section = idx),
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

  Widget _buildSchedule(BuildContext context, StorageService store) {
    final odo = store.activeVehicle.odometer;
    final now = DateTime.now();
    final items = store.activeMaintenance;
    final overdue = items.where((m) => m.status(odo, now) == MaintenanceStatus.overdue).length;
    final soon = items.where((m) => m.status(odo, now) == MaintenanceStatus.soon).length;
    final good = items.length - overdue - soon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _countBox('متأخرة', overdue, AppColors.danger),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _countBox('قريبة', soon, AppColors.warning),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _countBox('سليمة', good, AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SectionHeader(
          title: 'تذكيرات الصيانة الدورية (${items.length})',
          actionText: '+ إضافة تذكير',
          onAction: () => showAddMaintenanceSheet(context, store),
        ),
        ...items.map((m) {
          final st = m.status(odo, now);
          final color = st == MaintenanceStatus.overdue
              ? AppColors.danger
              : st == MaintenanceStatus.soon
                  ? AppColors.warning
                  : AppColors.primary;
          final remKm = m.remainingKm(odo);
          final remDays = m.remainingDays(now);
          final prog = m.combinedProgress(odo, now);

          return Padding(
            padding: const EdgeInsets.only(bottom: 11),
            child: CockpitCard(
              borderColor: st == MaintenanceStatus.overdue
                  ? AppColors.danger.withValues(alpha: 0.5)
                  : st == MaintenanceStatus.soon
                      ? AppColors.warning.withValues(alpha: 0.4)
                      : null,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(categoryIcon(m.category), color: color, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    m.title,
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                                  ),
                                ),
                                StatusPill(
                                  label: st == MaintenanceStatus.overdue
                                      ? 'متأخر'
                                      : st == MaintenanceStatus.soon
                                          ? 'قريب'
                                          : 'سليم',
                                  color: color,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'كل ${Fmt.km(m.intervalKm)} أو ${m.intervalDays} يوم${m.estimatedCost > 0 ? ' • ~${Fmt.money(m.estimatedCost)}' : ''}',
                              style: TextStyle(fontSize: 11, color: AppColors.subtext(context)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: prog,
                      minHeight: 7,
                      backgroundColor: AppColors.cardAlt(context),
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          remKm <= 0
                              ? 'تجاوزت الموعد بـ ${Fmt.km(-remKm)}'
                              : 'باقي ${Fmt.km(remKm)} • ${remDays <= 0 ? 'انتهت المدة' : '$remDays يوم'}',
                          style: TextStyle(fontSize: 11.5, color: color, fontWeight: FontWeight.w700),
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => showMarkMaintenanceDoneSheet(context, store, m),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.check_circle_rounded, size: 16),
                        label: const Text('تم التنفيذ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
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

  Widget _countBox(String label, int count, Color color) {
    return CockpitCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      borderColor: color.withValues(alpha: 0.35),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.subtext(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(BuildContext context, StorageService store) {
    final all = store.activeServices;
    final cats = ['الكل', ...all.map((e) => e.category).toSet()];
    final filtered = _filterCat == 'الكل' ? all : all.where((e) => e.category == _filterCat).toList();
    final total = filtered.fold<double>(0, (s, r) => s + r.totalCost);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CockpitCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.history_edu_rounded, color: AppColors.primary, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('إجمالي سجل الصيانة (${filtered.length} عملية)',
                        style: TextStyle(fontSize: 12, color: AppColors.subtext(context))),
                    Text(Fmt.money(total), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => showAddServiceRecordSheet(context, store),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('إضافة'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: cats.map((c) => Padding(
              padding: const EdgeInsets.only(left: 6),
              child: ChoiceChip(
                label: Text(c, style: const TextStyle(fontSize: 12)),
                selected: _filterCat == c,
                onSelected: (_) => setState(() => _filterCat = c),
              ),
            )).toList(),
          ),
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          const CockpitCard(
            child: Center(child: Text('لا توجد عمليات مسجلة في هذا التصنيف')),
          ),
        ...filtered.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CockpitCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(categoryIcon(s.category), color: AppColors.secondary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                          const SizedBox(height: 3),
                          Text('${Fmt.km(s.odometer)} • ${Fmt.date(s.date)}${s.workshop.isNotEmpty ? ' • ${s.workshop}' : ''}',
                              style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            children: [
                              StatusPill(label: 'الإجمالي: ${Fmt.money(s.totalCost)}', color: AppColors.primary),
                              if (s.laborCost > 0)
                                StatusPill(label: 'مصنعية: ${Fmt.money(s.laborCost)}', color: AppColors.warning),
                            ],
                          ),
                          if (s.notes.isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Text(s.notes, style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        store.deleteServiceRecord(s.id);
                        showToast(context, 'تم حذف السجل');
                      },
                      icon: Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.subtext(context)),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildChecklist(BuildContext context, StorageService store) {
    final items = store.checklist;
    final done = items.where((i) => i.isChecked).length;
    final pct = items.isEmpty ? 0.0 : done / items.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CockpitCard(
          borderColor: pct == 1.0 ? AppColors.primary.withValues(alpha: 0.5) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('قائمة الفحص الذكي قبل السفر', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                        Text('مكتمل $done من ${items.length} خطوة أمان',
                            style: TextStyle(fontSize: 12, color: AppColors.subtext(context))),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => store.resetChecklist(),
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text('إعادة'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 10,
                  backgroundColor: AppColors.cardAlt(context),
                  color: pct == 1.0 ? AppColors.primary : AppColors.secondary,
                ),
              ),
              if (pct == 1.0) ...[
                const SizedBox(height: 8),
                const Text('رحلة سعيدة وآمنة! عربيتك جاهزة للسفر 🎉',
                    style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CockpitCard(
                padding: EdgeInsets.zero,
                onTap: () => store.toggleChecklist(item.id),
                child: CheckboxListTile(
                  value: item.isChecked,
                  onChanged: (_) => store.toggleChecklist(item.id),
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: AppColors.primary,
                  title: Text(
                    item.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      decoration: item.isChecked ? TextDecoration.lineThrough : null,
                      color: item.isChecked ? AppColors.subtext(context) : null,
                    ),
                  ),
                  subtitle: Text(item.subtitle, style: const TextStyle(fontSize: 11.5)),
                  secondary: StatusPill(label: item.category, color: AppColors.secondary),
                ),
              ),
            )),
      ],
    );
  }
}
