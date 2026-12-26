import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/seed_data.dart';
import '../models/car_models.dart';

class StorageService extends ChangeNotifier {
  static const _kVehicles = 'sayyarti_vehicles';
  static const _kActiveId = 'sayyarti_active_vehicle_id';
  static const _kFuelLogs = 'sayyarti_fuel_logs';
  static const _kMaintenance = 'sayyarti_maintenance';
  static const _kServices = 'sayyarti_services';
  static const _kExpenses = 'sayyarti_expenses';
  static const _kDocuments = 'sayyarti_documents';
  static const _kEarnings = 'sayyarti_earnings';
  static const _kParking = 'sayyarti_parking';
  static const _kChecklist = 'sayyarti_checklist';
  static const _kSettings = 'sayyarti_settings';
  static const _kInit = 'sayyarti_initialized';

  SharedPreferences? _prefs;
  bool isReady = false;

  List<Vehicle> vehicles = [];
  String activeVehicleId = '';
  List<FuelLog> fuelLogs = [];
  List<MaintenanceItem> maintenanceItems = [];
  List<ServiceRecord> serviceRecords = [];
  List<ExpenseRecord> expenses = [];
  List<DocumentItem> documents = [];
  List<EarningRecord> earnings = [];
  ParkingSpot? parkingSpot;
  List<ChecklistItem> checklist = [];
  AppSettings settings = AppSettings(fuelPrices: AppSettings.defaultEgyptPrices());

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final initialized = _prefs?.getBool(_kInit) ?? false;
    if (!initialized) {
      await _loadSampleData();
    } else {
      _loadFromPrefs();
    }
    isReady = true;
    notifyListeners();
  }

  Future<void> _loadSampleData() async {
    vehicles = SeedData.initialVehicles();
    activeVehicleId = vehicles.first.id;
    fuelLogs = SeedData.initialFuelLogs();
    maintenanceItems = [
      ...SeedData.defaultMaintenanceForVehicle('v1', vehicles[0].odometer, isSample: true),
      ...SeedData.defaultMaintenanceForVehicle('v2', vehicles[1].odometer, isSample: false),
    ];
    serviceRecords = SeedData.initialServiceRecords();
    expenses = SeedData.initialExpenses();
    documents = SeedData.initialDocuments();
    earnings = SeedData.initialEarnings();
    checklist = SeedData.initialChecklist();
    parkingSpot = ParkingSpot(
      label: 'جراج سيتي ستارز',
      floor: 'B2',
      pillar: 'C-14',
      zone: 'البوابة الغربية',
      notes: 'قريب من الأسانسير الأخضر',
      savedAt: DateTime.now().subtract(const Duration(minutes: 42)),
      hourlyRate: 25,
      timerMinutes: 180,
    );
    settings = AppSettings(fuelPrices: AppSettings.defaultEgyptPrices());
    await _prefs?.setBool(_kInit, true);
    await _saveAll();
  }

  void _loadFromPrefs() {
    List<T> decode<T>(String key, T Function(Map<String, dynamic>) fromJson) {
      final raw = _prefs?.getString(key);
      if (raw == null || raw.isEmpty) return [];
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list.map((e) => fromJson(e as Map<String, dynamic>)).toList();
      } catch (_) {
        return [];
      }
    }

    vehicles = decode(_kVehicles, Vehicle.fromJson);
    if (vehicles.isEmpty) {
      vehicles = SeedData.initialVehicles();
    }
    activeVehicleId = _prefs?.getString(_kActiveId) ?? vehicles.first.id;
    if (!vehicles.any((v) => v.id == activeVehicleId)) {
      activeVehicleId = vehicles.first.id;
    }
    fuelLogs = decode(_kFuelLogs, FuelLog.fromJson);
    maintenanceItems = decode(_kMaintenance, MaintenanceItem.fromJson);
    serviceRecords = decode(_kServices, ServiceRecord.fromJson);
    expenses = decode(_kExpenses, ExpenseRecord.fromJson);
    documents = decode(_kDocuments, DocumentItem.fromJson);
    earnings = decode(_kEarnings, EarningRecord.fromJson);
    checklist = decode(_kChecklist, ChecklistItem.fromJson);
    if (checklist.isEmpty) {
      checklist = SeedData.initialChecklist();
    }

    final parkRaw = _prefs?.getString(_kParking);
    if (parkRaw != null && parkRaw.isNotEmpty) {
      try {
        parkingSpot = ParkingSpot.fromJson(jsonDecode(parkRaw) as Map<String, dynamic>);
      } catch (_) {
        parkingSpot = null;
      }
    }

    final setRaw = _prefs?.getString(_kSettings);
    if (setRaw != null && setRaw.isNotEmpty) {
      try {
        settings = AppSettings.fromJson(jsonDecode(setRaw) as Map<String, dynamic>);
      } catch (_) {
        settings = AppSettings(fuelPrices: AppSettings.defaultEgyptPrices());
      }
    }
  }

  Future<void> _saveAll() async {
    await _prefs?.setString(_kVehicles, encodeList(vehicles, (x) => x.toJson()));
    await _prefs?.setString(_kActiveId, activeVehicleId);
    await _prefs?.setString(_kFuelLogs, encodeList(fuelLogs, (x) => x.toJson()));
    await _prefs?.setString(_kMaintenance, encodeList(maintenanceItems, (x) => x.toJson()));
    await _prefs?.setString(_kServices, encodeList(serviceRecords, (x) => x.toJson()));
    await _prefs?.setString(_kExpenses, encodeList(expenses, (x) => x.toJson()));
    await _prefs?.setString(_kDocuments, encodeList(documents, (x) => x.toJson()));
    await _prefs?.setString(_kEarnings, encodeList(earnings, (x) => x.toJson()));
    await _prefs?.setString(_kChecklist, encodeList(checklist, (x) => x.toJson()));
    if (parkingSpot != null) {
      await _prefs?.setString(_kParking, jsonEncode(parkingSpot!.toJson()));
    } else {
      await _prefs?.remove(_kParking);
    }
    await _prefs?.setString(_kSettings, jsonEncode(settings.toJson()));
  }

  void _commit() {
    _saveAll();
    notifyListeners();
  }

  String newId(String prefix) => '${prefix}_${DateTime.now().microsecondsSinceEpoch}';

  Vehicle get activeVehicle =>
      vehicles.firstWhere((v) => v.id == activeVehicleId, orElse: () => vehicles.first);

  List<FuelLog> get activeFuelLogs {
    final list = fuelLogs.where((f) => f.vehicleId == activeVehicle.id).toList();
    list.sort((a, b) => b.odometer.compareTo(a.odometer));
    return list;
  }

  List<MaintenanceItem> get activeMaintenance {
    final list = maintenanceItems.where((m) => m.vehicleId == activeVehicle.id).toList();
    final odo = activeVehicle.odometer;
    final now = DateTime.now();
    list.sort((a, b) => b.combinedProgress(odo, now).compareTo(a.combinedProgress(odo, now)));
    return list;
  }

  List<ServiceRecord> get activeServices {
    final list = serviceRecords.where((s) => s.vehicleId == activeVehicle.id).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<ExpenseRecord> get activeExpenses {
    final list = expenses.where((e) => e.vehicleId == activeVehicle.id).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<DocumentItem> get activeDocuments {
    final list = documents.where((d) => d.vehicleId == activeVehicle.id).toList();
    list.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    return list;
  }

  List<EarningRecord> get activeEarnings {
    final list = earnings.where((e) => e.vehicleId == activeVehicle.id).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  // --- Computed Analytics ---

  /// Returns list of fuel efficiency data points (km/L) chronologically for full tank pairs
  List<({DateTime date, double kmPerL, double pricePerL, int odometer})> get fuelEfficiencySeries {
    final logs = activeFuelLogs.toList()..sort((a, b) => a.odometer.compareTo(b.odometer));
    final result = <({DateTime date, double kmPerL, double pricePerL, int odometer})>[];
    for (int i = 1; i < logs.length; i++) {
      final prev = logs[i - 1];
      final curr = logs[i];
      final dist = curr.odometer - prev.odometer;
      if (dist > 20 && curr.liters > 0 && curr.isFullTank) {
        final eff = dist / curr.liters;
        if (eff >= 3 && eff <= 35) {
          result.add((
            date: curr.date,
            kmPerL: eff,
            pricePerL: curr.pricePerLiter,
            odometer: curr.odometer,
          ));
        }
      }
    }
    return result;
  }

  double get averageKmPerLiter {
    final series = fuelEfficiencySeries;
    if (series.isEmpty) return 11.8;
    return series.map((e) => e.kmPerL).reduce((a, b) => a + b) / series.length;
  }

  double get averageLitersPer100Km {
    final kml = averageKmPerLiter;
    if (kml <= 0) return 0;
    return 100 / kml;
  }

  double get currentFuelPrice =>
      settings.fuelPrices[activeVehicle.fuelType] ?? 24.50;

  double get fuelCostPerKm =>
      averageKmPerLiter > 0 ? currentFuelPrice / averageKmPerLiter : 0;

  double get estimatedTankRangeKm =>
      activeVehicle.tankLiters * averageKmPerLiter;

  double get monthFuelTotal => _monthTotal(
      activeFuelLogs.map((e) => (date: e.date, amount: e.totalCost)));

  double get monthMaintenanceTotal => _monthTotal(
      activeServices.map((e) => (date: e.date, amount: e.totalCost)));

  double get monthOtherExpenseTotal => _monthTotal(
      activeExpenses.map((e) => (date: e.date, amount: e.amount)));

  double get monthTotalSpend =>
      monthFuelTotal + monthMaintenanceTotal + monthOtherExpenseTotal;

  double get monthEarningsTotal => _monthTotal(
      activeEarnings.map((e) => (date: e.date, amount: e.amount)));

  double get monthNetProfit => monthEarningsTotal - monthTotalSpend;

  double _monthTotal(Iterable<({DateTime date, double amount})> entries) {
    final now = DateTime.now();
    double sum = 0;
    for (final e in entries) {
      if (e.date.year == now.year && e.date.month == now.month) {
        sum += e.amount;
      }
    }
    return sum;
  }

  /// Spending for the last 6 months (oldest -> newest)
  List<({String label, double total})> get lastSixMonthsSpend {
    const months = ['ينا', 'فبر', 'مار', 'أبر', 'ماي', 'يون', 'يول', 'أغس', 'سبت', 'أكت', 'نوف', 'ديس'];
    final now = DateTime.now();
    final out = <({String label, double total})>[];
    for (int i = 5; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i, 1);
      double total = 0;
      for (final f in activeFuelLogs) {
        if (f.date.year == d.year && f.date.month == d.month) total += f.totalCost;
      }
      for (final s in activeServices) {
        if (s.date.year == d.year && s.date.month == d.month) total += s.totalCost;
      }
      for (final e in activeExpenses) {
        if (e.date.year == d.year && e.date.month == d.month) total += e.amount;
      }
      out.add((label: months[d.month - 1], total: total));
    }
    return out;
  }

  Map<String, double> get expenseBreakdownByCategory {
    final map = <String, double>{};
    if (monthFuelTotal > 0) map['وقود'] = monthFuelTotal;
    if (monthMaintenanceTotal > 0) map['صيانة'] = monthMaintenanceTotal;
    for (final e in activeExpenses) {
      final now = DateTime.now();
      if (e.date.year == now.year && e.date.month == now.month) {
        map[e.category] = (map[e.category] ?? 0) + e.amount;
      }
    }
    return map;
  }

  MaintenanceItem? get oilItem {
    final items = activeMaintenance;
    for (final m in items) {
      if (m.category == 'زيت' && m.title.contains('زيت الموتور')) return m;
    }
    for (final m in items) {
      if (m.category == 'زيت') return m;
    }
    return null;
  }

  /// Remaining life from 0.0 (overdue) to 1.0 (freshly changed)
  double get oilLifeFraction {
    final oil = oilItem;
    if (oil == null) return 1.0;
    final used = oil.combinedProgress(activeVehicle.odometer, DateTime.now());
    return (1.0 - used).clamp(0.0, 1.0);
  }

  int get oilRemainingKm {
    final oil = oilItem;
    if (oil == null) return activeVehicle.oilIntervalKm;
    return oil.remainingKm(activeVehicle.odometer);
  }

  int get carHealthScore {
    final items = activeMaintenance;
    if (items.isEmpty) return 96;
    final odo = activeVehicle.odometer;
    final now = DateTime.now();
    double score = 100;
    for (final m in items) {
      final st = m.status(odo, now);
      if (st == MaintenanceStatus.overdue) {
        score -= m.isCritical ? 16 : 9;
      } else if (st == MaintenanceStatus.soon) {
        score -= m.isCritical ? 7 : 3;
      }
    }
    for (final d in activeDocuments) {
      final left = d.daysLeft(now);
      if (left < 0) {
        score -= 10;
      } else if (left <= d.reminderDays) {
        score -= 4;
      }
    }
    return score.round().clamp(15, 100);
  }

  int get overdueCount {
    final odo = activeVehicle.odometer;
    final now = DateTime.now();
    return activeMaintenance.where((m) => m.status(odo, now) == MaintenanceStatus.overdue).length;
  }

  int get soonCount {
    final odo = activeVehicle.odometer;
    final now = DateTime.now();
    return activeMaintenance.where((m) => m.status(odo, now) == MaintenanceStatus.soon).length;
  }

  List<SmartInsight> get smartInsights {
    final list = <SmartInsight>[];
    final odo = activeVehicle.odometer;
    final now = DateTime.now();

    for (final m in activeMaintenance) {
      final st = m.status(odo, now);
      if (st == MaintenanceStatus.overdue) {
        final overKm = -m.remainingKm(odo);
        list.add(SmartInsight(
          title: 'صيانة متأخرة: ${m.title}',
          message: overKm > 0
              ? 'تجاوزت الموعد بـ $overKm كم. ينصح بإنجازها قريباً لتجنب أعطال مكلفة.'
              : 'تجاوزت المدة الزمنية الموصى بها. يُنصح بالفحص والتغيير الآن.',
          severity: 'danger',
          actionLabel: 'فتح الصيانة',
          targetTab: 2,
        ));
      }
    }

    for (final d in activeDocuments) {
      final left = d.daysLeft(now);
      if (left <= d.reminderDays) {
        list.add(SmartInsight(
          title: left < 0 ? 'مستند منتهي: ${d.title}' : 'موعد تجديد: ${d.title}',
          message: left < 0
              ? 'انتهى منذ ${-left} يوم — يرجى التجديد لتفادي الغرامات.'
              : 'متبقي $left يوم فقط على الانتهاء. جهّز الأوراق المطلوبة مبكراً.',
          severity: left < 7 ? 'danger' : 'warning',
          actionLabel: 'الأوراق',
          targetTab: 4,
        ));
      }
    }

    final oil = oilItem;
    if (oil != null && oil.status(odo, now) == MaintenanceStatus.soon) {
      list.add(SmartInsight(
        title: 'تغيير زيت الموتور قرب',
        message: 'متبقي ${oilRemainingKm.clamp(0, 999999)} كم على التغيير القادم (${activeVehicle.oilViscosity}). احرص على تغيير الفلتر معه.',
        severity: 'warning',
        actionLabel: 'سجّل التغيير',
        targetTab: 2,
      ));
    }

    // Efficiency drop check
    final series = fuelEfficiencySeries;
    if (series.length >= 3) {
      final latest = series.last.kmPerL;
      final avg = averageKmPerLiter;
      if (latest < avg * 0.88) {
        list.add(SmartInsight(
          title: 'ملاحظة ذكية على استهلاك البنزين',
          message: 'آخر تفويلة سجلت ${latest.toStringAsFixed(1)} كم/لتر مقارنة بمتوسط ${avg.toStringAsFixed(1)}. راجع ضغط الكاوتش وفلتر الهواء.',
          severity: 'warning',
          actionLabel: 'تحليل الوقود',
          targetTab: 1,
        ));
      }
    }

    // Budget alert
    if (settings.monthlyBudget > 0 && monthTotalSpend > settings.monthlyBudget * 0.85) {
      final pct = ((monthTotalSpend / settings.monthlyBudget) * 100).round();
      list.add(SmartInsight(
        title: 'تنبيه الميزانية الشهرية ($pct%)',
        message: 'مصروفات الشهر وصلت ${monthTotalSpend.round()} ${settings.currency} من ميزانية ${settings.monthlyBudget.round()} ${settings.currency}.',
        severity: monthTotalSpend >= settings.monthlyBudget ? 'danger' : 'warning',
        actionLabel: 'المصاريف',
        targetTab: 4,
      ));
    }

    // Seasonal Egypt smart tip
    final month = now.month;
    if (month == 12 || month <= 2) {
      list.add(const SmartInsight(
        title: 'نصيحة شتاء مصر والشبورة',
        message: 'افحص كفاءة المساحات، كشافات الشبورة، والبطارية صباحاً — البرد يضعف البطارية الضعيفة بنسبة 30%.',
        severity: 'info',
        actionLabel: 'فحص السفر',
        targetTab: 2,
      ));
    } else if (month >= 6 && month <= 8) {
      list.add(const SmartInsight(
        title: 'نصيحة صيف مصر والحرارة',
        message: 'راقب مياه الردياتير وضغط الكاوتش بارداً قبل السفر، ونظّف فلتر التكييف لكفاءة تبريد أعلى.',
        severity: 'info',
        actionLabel: 'المساعد الذكي',
        targetTab: 3,
      ));
    }

    if (list.isEmpty) {
      list.add(const SmartInsight(
        title: 'سيارتك في حالة ممتازة!',
        message: 'كل الصيانات والأوراق في وضع آمن. استمر على التسجيل المنتظم لرفع قيمة إعادة البيع.',
        severity: 'good',
      ));
    }

    return list;
  }

  // --- Mutations ---

  void setActiveVehicle(String id) {
    if (vehicles.any((v) => v.id == id)) {
      activeVehicleId = id;
      _commit();
    }
  }

  void addVehicle(Vehicle v) {
    vehicles = [...vehicles, v];
    activeVehicleId = v.id;
    maintenanceItems = [
      ...maintenanceItems,
      ...SeedData.defaultMaintenanceForVehicle(v.id, v.odometer, isSample: false),
    ];
    _commit();
  }

  void updateVehicle(Vehicle updated) {
    vehicles = vehicles.map((v) => v.id == updated.id ? updated : v).toList();
    _commit();
  }

  void deleteVehicle(String id) {
    if (vehicles.length <= 1) return;
    vehicles = vehicles.where((v) => v.id != id).toList();
    fuelLogs = fuelLogs.where((f) => f.vehicleId != id).toList();
    maintenanceItems = maintenanceItems.where((m) => m.vehicleId != id).toList();
    serviceRecords = serviceRecords.where((s) => s.vehicleId != id).toList();
    expenses = expenses.where((e) => e.vehicleId != id).toList();
    documents = documents.where((d) => d.vehicleId != id).toList();
    earnings = earnings.where((e) => e.vehicleId != id).toList();
    if (activeVehicleId == id) activeVehicleId = vehicles.first.id;
    _commit();
  }

  void updateOdometer(int newOdo) {
    if (newOdo <= 0) return;
    updateVehicle(activeVehicle.copyWith(odometer: newOdo));
  }

  void addFuelLog(FuelLog log) {
    fuelLogs = [...fuelLogs, log];
    if (log.odometer > activeVehicle.odometer) {
      vehicles = vehicles
          .map((v) => v.id == activeVehicle.id ? v.copyWith(odometer: log.odometer) : v)
          .toList();
    }
    _commit();
  }

  void deleteFuelLog(String id) {
    fuelLogs = fuelLogs.where((f) => f.id != id).toList();
    _commit();
  }

  void addMaintenanceItem(MaintenanceItem item) {
    maintenanceItems = [...maintenanceItems, item];
    _commit();
  }

  void deleteMaintenanceItem(String id) {
    maintenanceItems = maintenanceItems.where((m) => m.id != id).toList();
    _commit();
  }

  void markMaintenanceDone({
    required MaintenanceItem item,
    required int odometer,
    required double partsCost,
    required double laborCost,
    required String workshop,
    required String notes,
  }) {
    final now = DateTime.now();
    maintenanceItems = maintenanceItems
        .map((m) => m.id == item.id
            ? m.copyWith(lastDoneKm: odometer, lastDoneDate: now)
            : m)
        .toList();
    serviceRecords = [
      ...serviceRecords,
      ServiceRecord(
        id: newId('s'),
        vehicleId: item.vehicleId,
        maintenanceItemId: item.id,
        title: item.title,
        category: item.category,
        date: now,
        odometer: odometer,
        partsCost: partsCost,
        laborCost: laborCost,
        workshop: workshop,
        notes: notes,
      ),
    ];
    if (odometer > activeVehicle.odometer) {
      vehicles = vehicles
          .map((v) => v.id == item.vehicleId ? v.copyWith(odometer: odometer) : v)
          .toList();
    }
    _commit();
  }

  void addServiceRecord(ServiceRecord record) {
    serviceRecords = [...serviceRecords, record];
    if (record.odometer > activeVehicle.odometer) {
      vehicles = vehicles
          .map((v) => v.id == record.vehicleId ? v.copyWith(odometer: record.odometer) : v)
          .toList();
    }
    _commit();
  }

  void deleteServiceRecord(String id) {
    serviceRecords = serviceRecords.where((s) => s.id != id).toList();
    _commit();
  }

  void addExpense(ExpenseRecord e) {
    expenses = [...expenses, e];
    _commit();
  }

  void deleteExpense(String id) {
    expenses = expenses.where((e) => e.id != id).toList();
    _commit();
  }

  void addDocument(DocumentItem d) {
    documents = [...documents, d];
    _commit();
  }

  void renewDocument(DocumentItem doc, DateTime newExpiry) {
    documents = documents
        .map((d) => d.id == doc.id ? d.copyWith(expiryDate: newExpiry) : d)
        .toList();
    _commit();
  }

  void deleteDocument(String id) {
    documents = documents.where((d) => d.id != id).toList();
    _commit();
  }

  void addEarning(EarningRecord e) {
    earnings = [...earnings, e];
    _commit();
  }

  void deleteEarning(String id) {
    earnings = earnings.where((e) => e.id != id).toList();
    _commit();
  }

  void saveParkingSpot(ParkingSpot? spot) {
    parkingSpot = spot;
    _commit();
  }

  void toggleChecklist(String id) {
    checklist = checklist
        .map((c) => c.id == id ? c.copyWith(isChecked: !c.isChecked) : c)
        .toList();
    _commit();
  }

  void resetChecklist() {
    checklist = checklist.map((c) => c.copyWith(isChecked: false)).toList();
    _commit();
  }

  void updateSettings(AppSettings updated) {
    settings = updated;
    _commit();
  }

  void toggleTheme() {
    settings = settings.copyWith(isDarkMode: !settings.isDarkMode);
    _commit();
  }

  Future<void> clearAllDataAndStartFresh(Vehicle userCar) async {
    vehicles = [userCar];
    activeVehicleId = userCar.id;
    fuelLogs = [];
    maintenanceItems = SeedData.defaultMaintenanceForVehicle(
      userCar.id,
      userCar.odometer,
      isSample: false,
    );
    serviceRecords = [];
    expenses = [];
    documents = [];
    earnings = [];
    parkingSpot = null;
    checklist = SeedData.initialChecklist().map((c) => c.copyWith(isChecked: false)).toList();
    await _saveAll();
    notifyListeners();
  }

  Future<void> restoreSampleData() async {
    await _loadSampleData();
    notifyListeners();
  }

  String exportSummaryReport() {
    final v = activeVehicle;
    final buf = StringBuffer();
    buf.writeln('📋 تقرير سيارتي — ${v.make} ${v.model} (${v.year})');
    buf.writeln('اللوحة: ${v.plate} | العداد: ${v.odometer} كم | الوقود: بنزين ${v.fuelType} | الزيت: ${v.oilViscosity}');
    buf.writeln('مؤشر صحة السيارة: $carHealthScore%');
    buf.writeln('متوسط الاستهلاك: ${averageKmPerLiter.toStringAsFixed(1)} كم/لتر (${averageLitersPer100Km.toStringAsFixed(1)} لتر/100كم)');
    buf.writeln('تكلفة الكيلومتر (وقود): ${fuelCostPerKm.toStringAsFixed(2)} ${settings.currency}/كم');
    buf.writeln('إجمالي مصروفات الشهر الحالي: ${monthTotalSpend.toStringAsFixed(0)} ${settings.currency}');
    buf.writeln('');
    buf.writeln('🔧 آخر الصيانات المسجلة:');
    for (final s in activeServices.take(10)) {
      buf.writeln('- ${s.title} | ${s.odometer} كم | ${s.totalCost.toStringAsFixed(0)} ${settings.currency} | ${s.workshop}');
    }
    buf.writeln('');
    buf.writeln('⛽ آخر التفويلات:');
    for (final f in activeFuelLogs.take(8)) {
      buf.writeln('- ${f.odometer} كم | ${f.liters.toStringAsFixed(1)} لتر | ${f.totalCost.toStringAsFixed(0)} ${settings.currency} | ${f.station}');
    }
    buf.writeln('');
    buf.writeln('تم إنشاء التقرير بواسطة تطبيق سيارتي');
    return buf.toString();
  }

  String exportBackupJson() {
    return jsonEncode({
      'app': 'sayyarti',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'vehicles': vehicles.map((x) => x.toJson()).toList(),
      'activeVehicleId': activeVehicleId,
      'fuelLogs': fuelLogs.map((x) => x.toJson()).toList(),
      'maintenanceItems': maintenanceItems.map((x) => x.toJson()).toList(),
      'serviceRecords': serviceRecords.map((x) => x.toJson()).toList(),
      'expenses': expenses.map((x) => x.toJson()).toList(),
      'documents': documents.map((x) => x.toJson()).toList(),
      'earnings': earnings.map((x) => x.toJson()).toList(),
      'settings': settings.toJson(),
    });
  }

  Future<bool> importBackupJson(String raw) async {
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      if (data['vehicles'] == null) return false;
      vehicles = (data['vehicles'] as List<dynamic>)
          .map((e) => Vehicle.fromJson(e as Map<String, dynamic>))
          .toList();
      if (vehicles.isEmpty) return false;
      activeVehicleId = data['activeVehicleId'] as String? ?? vehicles.first.id;
      fuelLogs = ((data['fuelLogs'] as List<dynamic>?) ?? [])
          .map((e) => FuelLog.fromJson(e as Map<String, dynamic>))
          .toList();
      maintenanceItems = ((data['maintenanceItems'] as List<dynamic>?) ?? [])
          .map((e) => MaintenanceItem.fromJson(e as Map<String, dynamic>))
          .toList();
      serviceRecords = ((data['serviceRecords'] as List<dynamic>?) ?? [])
          .map((e) => ServiceRecord.fromJson(e as Map<String, dynamic>))
          .toList();
      expenses = ((data['expenses'] as List<dynamic>?) ?? [])
          .map((e) => ExpenseRecord.fromJson(e as Map<String, dynamic>))
          .toList();
      documents = ((data['documents'] as List<dynamic>?) ?? [])
          .map((e) => DocumentItem.fromJson(e as Map<String, dynamic>))
          .toList();
      earnings = ((data['earnings'] as List<dynamic>?) ?? [])
          .map((e) => EarningRecord.fromJson(e as Map<String, dynamic>))
          .toList();
      if (data['settings'] != null) {
        settings = AppSettings.fromJson(data['settings'] as Map<String, dynamic>);
      }
      await _saveAll();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
}
