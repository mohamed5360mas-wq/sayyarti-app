import 'package:material_ui/material_ui.dart';
import '../models/car_models.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

Widget _sheetFrame(BuildContext context, String title, Widget child) {
  return Padding(
    padding: EdgeInsets.only(
      bottom: MediaQuery.of(context).viewInsets.bottom + 18,
      left: 18,
      right: 18,
      top: 12,
    ),
    child: SingleChildScrollView(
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
                color: AppColors.border(context),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    ),
  );
}

Future<void> showAddFuelSheet(BuildContext context, StorageService store) async {
  final v = store.activeVehicle;
  String selectedFuel = v.fuelType;
  bool isFull = true;
  final odoCtrl = TextEditingController(text: v.odometer.toString());
  final priceCtrl = TextEditingController(
      text: (store.settings.fuelPrices[selectedFuel] ?? 24.50).toStringAsFixed(2));
  final totalCtrl = TextEditingController();
  final litersCtrl = TextEditingController();
  final stationCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  bool editingTotal = false;

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        void recalcFromTotal() {
          if (editingTotal) return;
          final price = double.tryParse(priceCtrl.text) ?? 0;
          final total = double.tryParse(totalCtrl.text) ?? 0;
          if (price > 0 && total > 0) {
            editingTotal = true;
            litersCtrl.text = (total / price).toStringAsFixed(2);
            editingTotal = false;
          }
        }

        void recalcFromLiters() {
          if (editingTotal) return;
          final price = double.tryParse(priceCtrl.text) ?? 0;
          final liters = double.tryParse(litersCtrl.text) ?? 0;
          if (price > 0 && liters > 0) {
            editingTotal = true;
            totalCtrl.text = (liters * price).toStringAsFixed(2);
            editingTotal = false;
          }
        }

        return _sheetFrame(
          ctx,
          'تسجيل تمويل بنزين جديد',
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['80', '92', '95', 'سولار', 'غاز', 'كهرباء'].map((ft) {
                  final sel = selectedFuel == ft;
                  return ChoiceChip(
                    label: Text(ft),
                    selected: sel,
                    selectedColor: AppColors.primary.withValues(alpha: 0.22),
                    onSelected: (_) {
                      setState(() {
                        selectedFuel = ft;
                        priceCtrl.text = (store.settings.fuelPrices[ft] ?? 24.50).toStringAsFixed(2);
                        recalcFromLiters();
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: odoCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'قراءة العداد (كم)',
                        prefixIcon: Icon(Icons.speed_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => recalcFromLiters(),
                      decoration: InputDecoration(
                        labelText: 'سعر الوحدة (${store.settings.currency})',
                        prefixIcon: const Icon(Icons.price_change_rounded),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: totalCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => recalcFromTotal(),
                      decoration: InputDecoration(
                        labelText: 'الإجمالي (${store.settings.currency})',
                        prefixIcon: const Icon(Icons.payments_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: litersCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => recalcFromLiters(),
                      decoration: const InputDecoration(
                        labelText: 'الكمية (لتر / م³)',
                        prefixIcon: Icon(Icons.local_gas_station_rounded),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: stationCtrl,
                decoration: const InputDecoration(
                  labelText: 'اسم المحطة (اختياري)',
                  hintText: 'مثال: شل أوت، توتال، وطنية، موبيل',
                  prefixIcon: Icon(Icons.location_on_rounded),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات (اختياري)',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تفويلة كاملة (Full Tank)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                subtitle: const Text('لحساب معدل الاستهلاك كم/لتر بدقة', style: TextStyle(fontSize: 11.5)),
                value: isFull,
                onChanged: (val) => setState(() => isFull = val),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  final odo = int.tryParse(odoCtrl.text) ?? v.odometer;
                  final price = double.tryParse(priceCtrl.text) ?? 0;
                  double liters = double.tryParse(litersCtrl.text) ?? 0;
                  double total = double.tryParse(totalCtrl.text) ?? 0;
                  if (liters <= 0 && total > 0 && price > 0) liters = total / price;
                  if (total <= 0 && liters > 0 && price > 0) total = liters * price;
                  if (liters <= 0 || total <= 0) {
                    showToast(ctx, 'أدخل الإجمالي أو عدد اللترات أولاً', isError: true);
                    return;
                  }
                  store.addFuelLog(FuelLog(
                    id: store.newId('f'),
                    vehicleId: v.id,
                    date: DateTime.now(),
                    odometer: odo,
                    liters: liters,
                    pricePerLiter: price > 0 ? price : total / liters,
                    totalCost: total,
                    fuelType: selectedFuel,
                    isFullTank: isFull,
                    station: stationCtrl.text.trim(),
                    notes: notesCtrl.text.trim(),
                  ));
                  Navigator.pop(ctx);
                  showToast(context, 'تم تسجيل التفويلة وتحديث العداد بنجاح');
                },
                icon: const Icon(Icons.check_rounded),
                label: const Text('حفظ التفويلة', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        );
      },
    ),
  );
}

Future<void> showUpdateOdometerSheet(BuildContext context, StorageService store) async {
  final ctrl = TextEditingController(text: store.activeVehicle.odometer.toString());
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _sheetFrame(
      ctx,
      'تحديث قراءة العداد',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'القراءة الحالية لـ ${store.activeVehicle.name}: ${Fmt.km(store.activeVehicle.odometer)}',
            style: TextStyle(color: AppColors.subtext(ctx), fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'قراءة العداد الجديدة (كم)',
              prefixIcon: Icon(Icons.speed_rounded),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [100, 250, 500, 1000].map((add) {
              return ActionChip(
                label: Text('+$add كم'),
                onPressed: () {
                  final curr = int.tryParse(ctrl.text) ?? store.activeVehicle.odometer;
                  ctrl.text = (curr + add).toString();
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              final val = int.tryParse(ctrl.text);
              if (val == null || val <= 0) {
                showToast(ctx, 'أدخل رقم عداد صحيح', isError: true);
                return;
              }
              store.updateOdometer(val);
              Navigator.pop(ctx);
              showToast(context, 'تم تحديث العداد إلى ${Fmt.km(val)}');
            },
            icon: const Icon(Icons.update_rounded),
            label: const Text('تحديث العداد', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    ),
  );
}

Future<void> showMarkMaintenanceDoneSheet(
  BuildContext context,
  StorageService store,
  MaintenanceItem item,
) async {
  final odoCtrl = TextEditingController(text: store.activeVehicle.odometer.toString());
  final partsCtrl = TextEditingController(text: item.estimatedCost > 0 ? item.estimatedCost.round().toString() : '');
  final laborCtrl = TextEditingController(text: '0');
  final shopCtrl = TextEditingController();
  final notesCtrl = TextEditingController();

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _sheetFrame(
      ctx,
      'إتمام: ${item.title}',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: odoCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'العداد عند الصيانة (كم)',
              prefixIcon: Icon(Icons.speed_rounded),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: partsCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'تكلفة القطع (${store.settings.currency})',
                    prefixIcon: const Icon(Icons.inventory_2_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: laborCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'المصنعية (${store.settings.currency})',
                    prefixIcon: const Icon(Icons.handyman_rounded),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: shopCtrl,
            decoration: const InputDecoration(
              labelText: 'الورشة / مركز الخدمة',
              prefixIcon: Icon(Icons.store_rounded),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: notesCtrl,
            decoration: const InputDecoration(
              labelText: 'ملاحظات (نوع الزيت / الماركة)',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              final odo = int.tryParse(odoCtrl.text) ?? store.activeVehicle.odometer;
              final parts = double.tryParse(partsCtrl.text) ?? 0;
              final labor = double.tryParse(laborCtrl.text) ?? 0;
              store.markMaintenanceDone(
                item: item,
                odometer: odo,
                partsCost: parts,
                laborCost: labor,
                workshop: shopCtrl.text.trim(),
                notes: notesCtrl.text.trim(),
              );
              Navigator.pop(ctx);
              showToast(context, 'تم تسجيل الصيانة وتصفير الموعد القادم!');
            },
            icon: const Icon(Icons.verified_rounded),
            label: const Text('تسجيل وتصفير العداد القادم', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    ),
  );
}

Future<void> showAddMaintenanceSheet(BuildContext context, StorageService store) async {
  final titleCtrl = TextEditingController();
  final kmCtrl = TextEditingController(text: '10000');
  final daysCtrl = TextEditingController(text: '180');
  final costCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  String category = 'زيت';
  bool critical = false;
  const cats = ['زيت', 'فلاتر', 'فرامل', 'محرك', 'إطارات', 'كهرباء', 'سوائل', 'أخرى'];

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => _sheetFrame(
        ctx,
        'إضافة تذكير صيانة جديد',
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'اسم الصيانة',
                hintText: 'مثال: تغيير كاوتش، تظبيط عفشة',
                prefixIcon: Icon(Icons.build_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: cats.map((c) => ChoiceChip(
                label: Text(c, style: const TextStyle(fontSize: 12)),
                selected: category == c,
                onSelected: (_) => setState(() => category = c),
              )).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: kmCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'كل كام كم؟'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: daysCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'كل كام يوم؟'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: costCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'التكلفة المتوقعة (${store.settings.currency})'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('صيانة حرجة (تؤثر على أمان السيارة)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              value: critical,
              onChanged: (v) => setState(() => critical = v),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) {
                  showToast(ctx, 'اكتب اسم الصيانة أولاً', isError: true);
                  return;
                }
                store.addMaintenanceItem(MaintenanceItem(
                  id: store.newId('m'),
                  vehicleId: store.activeVehicle.id,
                  title: titleCtrl.text.trim(),
                  category: category,
                  intervalKm: int.tryParse(kmCtrl.text) ?? 10000,
                  intervalDays: int.tryParse(daysCtrl.text) ?? 180,
                  lastDoneKm: store.activeVehicle.odometer,
                  lastDoneDate: DateTime.now(),
                  estimatedCost: double.tryParse(costCtrl.text) ?? 0,
                  notes: notesCtrl.text.trim(),
                  isCritical: critical,
                ));
                Navigator.pop(ctx);
                showToast(context, 'تمت إضافة تذكير الصيانة');
              },
              icon: const Icon(Icons.add_task_rounded),
              label: const Text('حفظ التذكير', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showAddServiceRecordSheet(BuildContext context, StorageService store) async {
  final titleCtrl = TextEditingController();
  final odoCtrl = TextEditingController(text: store.activeVehicle.odometer.toString());
  final partsCtrl = TextEditingController();
  final laborCtrl = TextEditingController(text: '0');
  final shopCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  String category = 'إصلاح';
  const cats = ['زيت', 'فلاتر', 'فرامل', 'محرك', 'إطارات', 'كهرباء', 'سوائل', 'إصلاح', 'أخرى'];

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => _sheetFrame(
        ctx,
        'تسجيل صيانة أو إصلاح في السجل',
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'وصف العمل',
                hintText: 'مثال: تغيير مساعدين أمامي',
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: cats.map((c) => ChoiceChip(
                label: Text(c, style: const TextStyle(fontSize: 12)),
                selected: category == c,
                onSelected: (_) => setState(() => category = c),
              )).toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: odoCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'قراءة العداد (كم)'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: partsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'القطع (ج.م)'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: laborCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'المصنعية (ج.م)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(controller: shopCtrl, decoration: const InputDecoration(labelText: 'الورشة / المركز')),
            const SizedBox(height: 10),
            TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'ملاحظات')),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) {
                  showToast(ctx, 'أدخل وصف الصيانة أولاً', isError: true);
                  return;
                }
                store.addServiceRecord(ServiceRecord(
                  id: store.newId('s'),
                  vehicleId: store.activeVehicle.id,
                  title: titleCtrl.text.trim(),
                  category: category,
                  date: DateTime.now(),
                  odometer: int.tryParse(odoCtrl.text) ?? store.activeVehicle.odometer,
                  partsCost: double.tryParse(partsCtrl.text) ?? 0,
                  laborCost: double.tryParse(laborCtrl.text) ?? 0,
                  workshop: shopCtrl.text.trim(),
                  notes: notesCtrl.text.trim(),
                ));
                Navigator.pop(ctx);
                showToast(context, 'تم الحفظ في سجل الصيانة');
              },
              icon: const Icon(Icons.save_rounded),
              label: const Text('حفظ في السجل', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showAddExpenseSheet(BuildContext context, StorageService store) async {
  final titleCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  String category = 'غسيل';
  const cats = ['غسيل', 'كارتة وبوابات', 'ركنة', 'إكسسوارات', 'إصلاح', 'ترخيص', 'تأمين', 'مخالفات', 'أخرى'];

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => _sheetFrame(
        ctx,
        'إضافة مصروف للسيارة',
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: cats.map((c) => ChoiceChip(
                label: Text(c, style: const TextStyle(fontSize: 12)),
                selected: category == c,
                onSelected: (_) => setState(() => category = c),
              )).toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'الوصف',
                hintText: 'مثال: غسيل كيماوي، كارتة، ركنة مول',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'المبلغ (${store.settings.currency})'),
            ),
            const SizedBox(height: 10),
            TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)')),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                final amount = double.tryParse(amountCtrl.text) ?? 0;
                if (amount <= 0) {
                  showToast(ctx, 'أدخل المبلغ أولاً', isError: true);
                  return;
                }
                store.addExpense(ExpenseRecord(
                  id: store.newId('e'),
                  vehicleId: store.activeVehicle.id,
                  title: titleCtrl.text.trim().isEmpty ? category : titleCtrl.text.trim(),
                  category: category,
                  amount: amount,
                  date: DateTime.now(),
                  odometer: store.activeVehicle.odometer,
                  notes: notesCtrl.text.trim(),
                ));
                Navigator.pop(ctx);
                showToast(context, 'تم تسجيل المصروف');
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('حفظ المصروف', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showAddDocumentSheet(BuildContext context, StorageService store) async {
  final titleCtrl = TextEditingController();
  final numCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  String type = 'رخصة السيارة';
  DateTime expiry = DateTime.now().add(const Duration(days: 365));
  const types = ['رخصة السيارة', 'رخصة القيادة', 'التأمين', 'الفحص الدوري', 'ضمان', 'أخرى'];

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => _sheetFrame(
        ctx,
        'إضافة مستند لمحفظة العربية',
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: types.map((t) => ChoiceChip(
                label: Text(t, style: const TextStyle(fontSize: 12)),
                selected: type == t,
                onSelected: (_) => setState(() {
                  type = t;
                  if (titleCtrl.text.trim().isEmpty) titleCtrl.text = t;
                }),
              )).toList(),
            ),
            const SizedBox(height: 10),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'عنوان المستند')),
            const SizedBox(height: 10),
            TextField(controller: numCtrl, decoration: const InputDecoration(labelText: 'رقم الوثيقة / الرخصة')),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: ctx,
                  initialDate: expiry,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2040),
                );
                if (picked != null) setState(() => expiry = picked);
              },
              icon: const Icon(Icons.calendar_month_rounded),
              label: Text('تاريخ الانتهاء: ${Fmt.date(expiry)}'),
            ),
            const SizedBox(height: 10),
            TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'ملاحظات (المرور / الشركة)')),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                store.addDocument(DocumentItem(
                  id: store.newId('d'),
                  vehicleId: store.activeVehicle.id,
                  title: titleCtrl.text.trim().isEmpty ? type : titleCtrl.text.trim(),
                  type: type,
                  docNumber: numCtrl.text.trim(),
                  expiryDate: expiry,
                  notes: notesCtrl.text.trim(),
                ));
                Navigator.pop(ctx);
                showToast(context, 'تم حفظ المستند وتفعيل التنبيه');
              },
              icon: const Icon(Icons.verified_user_rounded),
              label: const Text('حفظ المستند', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showAddEarningSheet(BuildContext context, StorageService store) async {
  final amountCtrl = TextEditingController();
  final hoursCtrl = TextEditingController();
  final tripsCtrl = TextEditingController();
  String platform = 'أوبر';
  const platforms = ['أوبر', 'إن درايف', 'ديدي', 'توصيل', 'مشوار خاص'];

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => _sheetFrame(
        ctx,
        'تسجيل دخل رحلات / عمل بالسيارة',
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 6,
              children: platforms.map((p) => ChoiceChip(
                label: Text(p),
                selected: platform == p,
                onSelected: (_) => setState(() => platform = p),
              )).toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'صافي الدخل (${store.settings.currency})'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: hoursCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'ساعات العمل'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: tripsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'عدد الرحلات'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                final amount = double.tryParse(amountCtrl.text) ?? 0;
                if (amount <= 0) {
                  showToast(ctx, 'أدخل مبلغ الدخل', isError: true);
                  return;
                }
                store.addEarning(EarningRecord(
                  id: store.newId('er'),
                  vehicleId: store.activeVehicle.id,
                  date: DateTime.now(),
                  platform: platform,
                  amount: amount,
                  hours: double.tryParse(hoursCtrl.text) ?? 0,
                  trips: int.tryParse(tripsCtrl.text) ?? 0,
                ));
                Navigator.pop(ctx);
                showToast(context, 'تم تسجيل الدخل');
              },
              icon: const Icon(Icons.savings_rounded),
              label: const Text('حفظ الدخل', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showAddVehicleSheet(BuildContext context, StorageService store, {Vehicle? edit}) async {
  final makeCtrl = TextEditingController(text: edit?.make ?? '');
  final modelCtrl = TextEditingController(text: edit?.model ?? '');
  final yearCtrl = TextEditingController(text: (edit?.year ?? 2022).toString());
  final plateCtrl = TextEditingController(text: edit?.plate ?? '');
  final odoCtrl = TextEditingController(text: (edit?.odometer ?? 0).toString());
  final tankCtrl = TextEditingController(text: (edit?.tankLiters ?? 50).round().toString());
  String fuelType = edit?.fuelType ?? '92';
  String oilVisc = edit?.oilViscosity ?? '5W-30';
  int colorVal = edit?.colorValue ?? 0xFF00D4AA;
  const colorChoices = [0xFF00D4AA, 0xFF3B82F6, 0xFFFF9F1C, 0xFFFF4D6D, 0xFFA855F7, 0xFF22C55E];

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => _sheetFrame(
        ctx,
        edit == null ? 'إضافة سيارة جديدة للجراج' : 'تعديل بيانات السيارة',
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: makeCtrl,
                    decoration: const InputDecoration(labelText: 'الماركة', hintText: 'هيونداي، تويوتا...'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: modelCtrl,
                    decoration: const InputDecoration(labelText: 'الموديل', hintText: 'إلنترا، كورولا...'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: yearCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'سنة الصنع'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: plateCtrl,
                    decoration: const InputDecoration(labelText: 'رقم اللوحة'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: odoCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'العداد الحالي (كم)'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: tankCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'سعة التانك (لتر)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text('نوع الوقود الأساسي', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: ['80', '92', '95', 'سولار', 'غاز', 'كهرباء'].map((ft) => ChoiceChip(
                label: Text(ft, style: const TextStyle(fontSize: 12)),
                selected: fuelType == ft,
                onSelected: (_) => setState(() => fuelType = ft),
              )).toList(),
            ),
            const SizedBox(height: 10),
            const Text('لزوجة الزيت الموصى بها', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: ['0W-20', '5W-30', '5W-40', '10W-40', '20W-50'].map((o) => ChoiceChip(
                label: Text(o, style: const TextStyle(fontSize: 12)),
                selected: oilVisc == o,
                onSelected: (_) => setState(() => oilVisc = o),
              )).toList(),
            ),
            const SizedBox(height: 10),
            const Text('لون التمييز', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: colorChoices.map((cv) => GestureDetector(
                onTap: () => setState(() => colorVal = cv),
                child: Container(
                  width: 34,
                  height: 34,
                  margin: const EdgeInsets.only(left: 10),
                  decoration: BoxDecoration(
                    color: Color(cv),
                    shape: BoxShape.circle,
                    border: colorVal == cv ? Border.all(color: Colors.white, width: 3) : null,
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                if (modelCtrl.text.trim().isEmpty) {
                  showToast(ctx, 'أدخل موديل السيارة على الأقل', isError: true);
                  return;
                }
                final v = Vehicle(
                  id: edit?.id ?? store.newId('v'),
                  name: modelCtrl.text.trim(),
                  make: makeCtrl.text.trim(),
                  model: modelCtrl.text.trim(),
                  year: int.tryParse(yearCtrl.text) ?? 2022,
                  plate: plateCtrl.text.trim(),
                  colorValue: colorVal,
                  odometer: int.tryParse(odoCtrl.text) ?? 0,
                  fuelType: fuelType,
                  tankLiters: double.tryParse(tankCtrl.text) ?? 50,
                  oilViscosity: oilVisc,
                );
                if (edit == null) {
                  store.addVehicle(v);
                } else {
                  store.updateVehicle(v);
                }
                Navigator.pop(ctx);
                showToast(context, edit == null ? 'تمت إضافة السيارة بنجاح' : 'تم تحديث بيانات السيارة');
              },
              icon: const Icon(Icons.directions_car_rounded),
              label: Text(edit == null ? 'إضافة السيارة' : 'حفظ التعديلات', style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showSaveParkingSheet(BuildContext context, StorageService store) async {
  final old = store.parkingSpot;
  final labelCtrl = TextEditingController(text: old?.label ?? '');
  final floorCtrl = TextEditingController(text: old?.floor ?? '');
  final pillarCtrl = TextEditingController(text: old?.pillar ?? '');
  final zoneCtrl = TextEditingController(text: old?.zone ?? '');
  final rateCtrl = TextEditingController(text: (old?.hourlyRate ?? 20).round().toString());
  final timerCtrl = TextEditingController(text: (old?.timerMinutes ?? 120).toString());
  final notesCtrl = TextEditingController(text: old?.notes ?? '');

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _sheetFrame(
      ctx,
      'حفظ مكان الركنة الذكي',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: labelCtrl,
            decoration: const InputDecoration(
              labelText: 'اسم المكان / المول / الشارع',
              prefixIcon: Icon(Icons.local_parking_rounded),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: TextField(controller: floorCtrl, decoration: const InputDecoration(labelText: 'الدور (مثل B2)'))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: pillarCtrl, decoration: const InputDecoration(labelText: 'رقم العمود'))),
            ],
          ),
          const SizedBox(height: 10),
          TextField(controller: zoneCtrl, decoration: const InputDecoration(labelText: 'البوابة / المنطقة')),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: rateCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'سعر الساعة (ج.م)'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: timerCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'المدة المتوقعة (دقيقة)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'ملاحظة تساعدك تفتكر')),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              store.saveParkingSpot(ParkingSpot(
                label: labelCtrl.text.trim().isEmpty ? 'مكان ركنة' : labelCtrl.text.trim(),
                floor: floorCtrl.text.trim(),
                pillar: pillarCtrl.text.trim(),
                zone: zoneCtrl.text.trim(),
                notes: notesCtrl.text.trim(),
                savedAt: DateTime.now(),
                hourlyRate: double.tryParse(rateCtrl.text) ?? 20,
                timerMinutes: int.tryParse(timerCtrl.text) ?? 120,
              ));
              Navigator.pop(ctx);
              showToast(context, 'تم حفظ مكان الركنة وبدء عداد الوقت');
            },
            icon: const Icon(Icons.pin_drop_rounded),
            label: const Text('حفظ الركنة', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    ),
  );
}
