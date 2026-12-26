import 'dart:convert';

class Vehicle {
  final String id;
  final String name;
  final String make;
  final String model;
  final int year;
  final String plate;
  final int colorValue;
  final int odometer;
  final String fuelType; // '92', '95', '80', 'سولار', 'غاز', 'كهرباء'
  final double tankLiters;
  final String oilViscosity;
  final int oilIntervalKm;
  final int oilIntervalDays;
  final String engineSize;
  final String vin;
  final String notes;

  const Vehicle({
    required this.id,
    required this.name,
    required this.make,
    required this.model,
    required this.year,
    required this.plate,
    required this.colorValue,
    required this.odometer,
    required this.fuelType,
    required this.tankLiters,
    required this.oilViscosity,
    this.oilIntervalKm = 10000,
    this.oilIntervalDays = 180,
    this.engineSize = '1.6L',
    this.vin = '',
    this.notes = '',
  });

  Vehicle copyWith({
    String? id,
    String? name,
    String? make,
    String? model,
    int? year,
    String? plate,
    int? colorValue,
    int? odometer,
    String? fuelType,
    double? tankLiters,
    String? oilViscosity,
    int? oilIntervalKm,
    int? oilIntervalDays,
    String? engineSize,
    String? vin,
    String? notes,
  }) {
    return Vehicle(
      id: id ?? this.id,
      name: name ?? this.name,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      plate: plate ?? this.plate,
      colorValue: colorValue ?? this.colorValue,
      odometer: odometer ?? this.odometer,
      fuelType: fuelType ?? this.fuelType,
      tankLiters: tankLiters ?? this.tankLiters,
      oilViscosity: oilViscosity ?? this.oilViscosity,
      oilIntervalKm: oilIntervalKm ?? this.oilIntervalKm,
      oilIntervalDays: oilIntervalDays ?? this.oilIntervalDays,
      engineSize: engineSize ?? this.engineSize,
      vin: vin ?? this.vin,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'make': make,
        'model': model,
        'year': year,
        'plate': plate,
        'colorValue': colorValue,
        'odometer': odometer,
        'fuelType': fuelType,
        'tankLiters': tankLiters,
        'oilViscosity': oilViscosity,
        'oilIntervalKm': oilIntervalKm,
        'oilIntervalDays': oilIntervalDays,
        'engineSize': engineSize,
        'vin': vin,
        'notes': notes,
      };

  factory Vehicle.fromJson(Map<String, dynamic> j) => Vehicle(
        id: j['id'] as String,
        name: j['name'] as String,
        make: j['make'] as String? ?? '',
        model: j['model'] as String? ?? '',
        year: (j['year'] as num?)?.toInt() ?? 2020,
        plate: j['plate'] as String? ?? '',
        colorValue: (j['colorValue'] as num?)?.toInt() ?? 0xFF00D4AA,
        odometer: (j['odometer'] as num?)?.toInt() ?? 0,
        fuelType: j['fuelType'] as String? ?? '92',
        tankLiters: (j['tankLiters'] as num?)?.toDouble() ?? 50,
        oilViscosity: j['oilViscosity'] as String? ?? '5W-30',
        oilIntervalKm: (j['oilIntervalKm'] as num?)?.toInt() ?? 10000,
        oilIntervalDays: (j['oilIntervalDays'] as num?)?.toInt() ?? 180,
        engineSize: j['engineSize'] as String? ?? '1.6L',
        vin: j['vin'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
      );
}

class FuelLog {
  final String id;
  final String vehicleId;
  final DateTime date;
  final int odometer;
  final double liters;
  final double pricePerLiter;
  final double totalCost;
  final String fuelType;
  final bool isFullTank;
  final String station;
  final String notes;

  const FuelLog({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.odometer,
    required this.liters,
    required this.pricePerLiter,
    required this.totalCost,
    required this.fuelType,
    this.isFullTank = true,
    this.station = '',
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'date': date.toIso8601String(),
        'odometer': odometer,
        'liters': liters,
        'pricePerLiter': pricePerLiter,
        'totalCost': totalCost,
        'fuelType': fuelType,
        'isFullTank': isFullTank,
        'station': station,
        'notes': notes,
      };

  factory FuelLog.fromJson(Map<String, dynamic> j) => FuelLog(
        id: j['id'] as String,
        vehicleId: j['vehicleId'] as String,
        date: DateTime.parse(j['date'] as String),
        odometer: (j['odometer'] as num).toInt(),
        liters: (j['liters'] as num).toDouble(),
        pricePerLiter: (j['pricePerLiter'] as num).toDouble(),
        totalCost: (j['totalCost'] as num).toDouble(),
        fuelType: j['fuelType'] as String? ?? '92',
        isFullTank: j['isFullTank'] as bool? ?? true,
        station: j['station'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
      );
}

enum MaintenanceStatus { good, soon, overdue }

class MaintenanceItem {
  final String id;
  final String vehicleId;
  final String title;
  final String category; // زيت، فلاتر، فرامل، محرك، إطارات، كهرباء، سوائل، أخرى
  final int intervalKm;
  final int intervalDays;
  final int lastDoneKm;
  final DateTime lastDoneDate;
  final double estimatedCost;
  final String notes;
  final bool isCritical;

  const MaintenanceItem({
    required this.id,
    required this.vehicleId,
    required this.title,
    required this.category,
    required this.intervalKm,
    required this.intervalDays,
    required this.lastDoneKm,
    required this.lastDoneDate,
    this.estimatedCost = 0,
    this.notes = '',
    this.isCritical = false,
  });

  int get nextDueKm => lastDoneKm + intervalKm;
  DateTime get nextDueDate => lastDoneDate.add(Duration(days: intervalDays));

  int remainingKm(int currentOdometer) => nextDueKm - currentOdometer;

  int remainingDays(DateTime now) => nextDueDate.difference(now).inDays;

  double kmProgress(int currentOdometer) {
    if (intervalKm <= 0) return 0;
    return ((currentOdometer - lastDoneKm) / intervalKm).clamp(0.0, 1.3);
  }

  double timeProgress(DateTime now) {
    if (intervalDays <= 0) return 0;
    return (now.difference(lastDoneDate).inDays / intervalDays).clamp(0.0, 1.3);
  }

  double combinedProgress(int currentOdometer, DateTime now) {
    final k = kmProgress(currentOdometer);
    final t = timeProgress(now);
    return (k > t ? k : t).clamp(0.0, 1.0);
  }

  MaintenanceStatus status(int currentOdometer, DateTime now) {
    final rKm = remainingKm(currentOdometer);
    final rDays = remainingDays(now);
    if ((intervalKm > 0 && rKm <= 0) || (intervalDays > 0 && rDays <= 0)) {
      return MaintenanceStatus.overdue;
    }
    final kmRatio = intervalKm > 0 ? rKm / intervalKm : 1.0;
    final dayRatio = intervalDays > 0 ? rDays / intervalDays : 1.0;
    if (kmRatio <= 0.18 || dayRatio <= 0.15 || (intervalKm > 0 && rKm <= 1000)) {
      return MaintenanceStatus.soon;
    }
    return MaintenanceStatus.good;
  }

  MaintenanceItem copyWith({
    String? title,
    String? category,
    int? intervalKm,
    int? intervalDays,
    int? lastDoneKm,
    DateTime? lastDoneDate,
    double? estimatedCost,
    String? notes,
    bool? isCritical,
  }) {
    return MaintenanceItem(
      id: id,
      vehicleId: vehicleId,
      title: title ?? this.title,
      category: category ?? this.category,
      intervalKm: intervalKm ?? this.intervalKm,
      intervalDays: intervalDays ?? this.intervalDays,
      lastDoneKm: lastDoneKm ?? this.lastDoneKm,
      lastDoneDate: lastDoneDate ?? this.lastDoneDate,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      notes: notes ?? this.notes,
      isCritical: isCritical ?? this.isCritical,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'title': title,
        'category': category,
        'intervalKm': intervalKm,
        'intervalDays': intervalDays,
        'lastDoneKm': lastDoneKm,
        'lastDoneDate': lastDoneDate.toIso8601String(),
        'estimatedCost': estimatedCost,
        'notes': notes,
        'isCritical': isCritical,
      };

  factory MaintenanceItem.fromJson(Map<String, dynamic> j) => MaintenanceItem(
        id: j['id'] as String,
        vehicleId: j['vehicleId'] as String,
        title: j['title'] as String,
        category: j['category'] as String? ?? 'أخرى',
        intervalKm: (j['intervalKm'] as num?)?.toInt() ?? 10000,
        intervalDays: (j['intervalDays'] as num?)?.toInt() ?? 180,
        lastDoneKm: (j['lastDoneKm'] as num?)?.toInt() ?? 0,
        lastDoneDate: DateTime.parse(j['lastDoneDate'] as String),
        estimatedCost: (j['estimatedCost'] as num?)?.toDouble() ?? 0,
        notes: j['notes'] as String? ?? '',
        isCritical: j['isCritical'] as bool? ?? false,
      );
}

class ServiceRecord {
  final String id;
  final String vehicleId;
  final String? maintenanceItemId;
  final String title;
  final String category;
  final DateTime date;
  final int odometer;
  final double partsCost;
  final double laborCost;
  final String workshop;
  final String notes;

  const ServiceRecord({
    required this.id,
    required this.vehicleId,
    this.maintenanceItemId,
    required this.title,
    required this.category,
    required this.date,
    required this.odometer,
    required this.partsCost,
    required this.laborCost,
    this.workshop = '',
    this.notes = '',
  });

  double get totalCost => partsCost + laborCost;

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'maintenanceItemId': maintenanceItemId,
        'title': title,
        'category': category,
        'date': date.toIso8601String(),
        'odometer': odometer,
        'partsCost': partsCost,
        'laborCost': laborCost,
        'workshop': workshop,
        'notes': notes,
      };

  factory ServiceRecord.fromJson(Map<String, dynamic> j) => ServiceRecord(
        id: j['id'] as String,
        vehicleId: j['vehicleId'] as String,
        maintenanceItemId: j['maintenanceItemId'] as String?,
        title: j['title'] as String,
        category: j['category'] as String? ?? 'صيانة',
        date: DateTime.parse(j['date'] as String),
        odometer: (j['odometer'] as num?)?.toInt() ?? 0,
        partsCost: (j['partsCost'] as num?)?.toDouble() ?? 0,
        laborCost: (j['laborCost'] as num?)?.toDouble() ?? 0,
        workshop: j['workshop'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
      );
}

class ExpenseRecord {
  final String id;
  final String vehicleId;
  final String title;
  final String category; // غسيل، كارتة وبوابات، ركنة، ترخيص، تأمين، مخالفات، إكسسوارات، إصلاح، أخرى
  final double amount;
  final DateTime date;
  final int? odometer;
  final String notes;

  const ExpenseRecord({
    required this.id,
    required this.vehicleId,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.odometer,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'title': title,
        'category': category,
        'amount': amount,
        'date': date.toIso8601String(),
        'odometer': odometer,
        'notes': notes,
      };

  factory ExpenseRecord.fromJson(Map<String, dynamic> j) => ExpenseRecord(
        id: j['id'] as String,
        vehicleId: j['vehicleId'] as String,
        title: j['title'] as String,
        category: j['category'] as String? ?? 'أخرى',
        amount: (j['amount'] as num).toDouble(),
        date: DateTime.parse(j['date'] as String),
        odometer: (j['odometer'] as num?)?.toInt(),
        notes: j['notes'] as String? ?? '',
      );
}

class DocumentItem {
  final String id;
  final String vehicleId;
  final String title;
  final String type; // رخصة السيارة، رخصة القيادة، التأمين، الفحص الدوري، ضمان، أخرى
  final String docNumber;
  final DateTime expiryDate;
  final int reminderDays;
  final String notes;

  const DocumentItem({
    required this.id,
    required this.vehicleId,
    required this.title,
    required this.type,
    required this.docNumber,
    required this.expiryDate,
    this.reminderDays = 30,
    this.notes = '',
  });

  int daysLeft(DateTime now) => expiryDate.difference(now).inDays;

  DocumentItem copyWith({
    String? title,
    String? type,
    String? docNumber,
    DateTime? expiryDate,
    int? reminderDays,
    String? notes,
  }) =>
      DocumentItem(
        id: id,
        vehicleId: vehicleId,
        title: title ?? this.title,
        type: type ?? this.type,
        docNumber: docNumber ?? this.docNumber,
        expiryDate: expiryDate ?? this.expiryDate,
        reminderDays: reminderDays ?? this.reminderDays,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'title': title,
        'type': type,
        'docNumber': docNumber,
        'expiryDate': expiryDate.toIso8601String(),
        'reminderDays': reminderDays,
        'notes': notes,
      };

  factory DocumentItem.fromJson(Map<String, dynamic> j) => DocumentItem(
        id: j['id'] as String,
        vehicleId: j['vehicleId'] as String,
        title: j['title'] as String,
        type: j['type'] as String? ?? 'أخرى',
        docNumber: j['docNumber'] as String? ?? '',
        expiryDate: DateTime.parse(j['expiryDate'] as String),
        reminderDays: (j['reminderDays'] as num?)?.toInt() ?? 30,
        notes: j['notes'] as String? ?? '',
      );
}

class EarningRecord {
  final String id;
  final String vehicleId;
  final DateTime date;
  final String platform; // أوبر، إن درايف، ديدي، توصيل، مشوار خاص
  final double amount;
  final double hours;
  final int trips;
  final String notes;

  const EarningRecord({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.platform,
    required this.amount,
    this.hours = 0,
    this.trips = 0,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'date': date.toIso8601String(),
        'platform': platform,
        'amount': amount,
        'hours': hours,
        'trips': trips,
        'notes': notes,
      };

  factory EarningRecord.fromJson(Map<String, dynamic> j) => EarningRecord(
        id: j['id'] as String,
        vehicleId: j['vehicleId'] as String,
        date: DateTime.parse(j['date'] as String),
        platform: j['platform'] as String? ?? 'أوبر',
        amount: (j['amount'] as num).toDouble(),
        hours: (j['hours'] as num?)?.toDouble() ?? 0,
        trips: (j['trips'] as num?)?.toInt() ?? 0,
        notes: j['notes'] as String? ?? '',
      );
}

class ParkingSpot {
  final String label;
  final String floor;
  final String pillar;
  final String zone;
  final String notes;
  final DateTime savedAt;
  final double hourlyRate;
  final int timerMinutes;

  const ParkingSpot({
    required this.label,
    this.floor = '',
    this.pillar = '',
    this.zone = '',
    this.notes = '',
    required this.savedAt,
    this.hourlyRate = 20,
    this.timerMinutes = 120,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'floor': floor,
        'pillar': pillar,
        'zone': zone,
        'notes': notes,
        'savedAt': savedAt.toIso8601String(),
        'hourlyRate': hourlyRate,
        'timerMinutes': timerMinutes,
      };

  factory ParkingSpot.fromJson(Map<String, dynamic> j) => ParkingSpot(
        label: j['label'] as String? ?? 'ركنة',
        floor: j['floor'] as String? ?? '',
        pillar: j['pillar'] as String? ?? '',
        zone: j['zone'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
        savedAt: DateTime.parse(j['savedAt'] as String),
        hourlyRate: (j['hourlyRate'] as num?)?.toDouble() ?? 20,
        timerMinutes: (j['timerMinutes'] as num?)?.toInt() ?? 120,
      );
}

class ChecklistItem {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final bool isChecked;

  const ChecklistItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    this.isChecked = false,
  });

  ChecklistItem copyWith({bool? isChecked}) => ChecklistItem(
        id: id,
        title: title,
        subtitle: subtitle,
        category: category,
        isChecked: isChecked ?? this.isChecked,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'category': category,
        'isChecked': isChecked,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> j) => ChecklistItem(
        id: j['id'] as String,
        title: j['title'] as String,
        subtitle: j['subtitle'] as String? ?? '',
        category: j['category'] as String? ?? 'عام',
        isChecked: j['isChecked'] as bool? ?? false,
      );
}

class AppSettings {
  final bool isDarkMode;
  final double monthlyBudget;
  final Map<String, double> fuelPrices;
  final String currency;
  final String driverName;
  final bool enableDriverMode;

  const AppSettings({
    this.isDarkMode = true,
    this.monthlyBudget = 5500,
    required this.fuelPrices,
    this.currency = 'ج.م',
    this.driverName = 'كابتن',
    this.enableDriverMode = true,
  });

  /// Official Egypt fuel prices effective Dec 10, 2026
  static Map<String, double> defaultEgyptPrices() => {
        '80': 22.75,
        '92': 24.50,
        '95': 26.50,
        'سولار': 22.50,
        'غاز': 15.50,
        'كهرباء': 4.00,
      };

  AppSettings copyWith({
    bool? isDarkMode,
    double? monthlyBudget,
    Map<String, double>? fuelPrices,
    String? currency,
    String? driverName,
    bool? enableDriverMode,
  }) =>
      AppSettings(
        isDarkMode: isDarkMode ?? this.isDarkMode,
        monthlyBudget: monthlyBudget ?? this.monthlyBudget,
        fuelPrices: fuelPrices ?? this.fuelPrices,
        currency: currency ?? this.currency,
        driverName: driverName ?? this.driverName,
        enableDriverMode: enableDriverMode ?? this.enableDriverMode,
      );

  Map<String, dynamic> toJson() => {
        'isDarkMode': isDarkMode,
        'monthlyBudget': monthlyBudget,
        'fuelPrices': fuelPrices,
        'currency': currency,
        'driverName': driverName,
        'enableDriverMode': enableDriverMode,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    final rawPrices = j['fuelPrices'] as Map<String, dynamic>?;
    final prices = defaultEgyptPrices();
    if (rawPrices != null) {
      rawPrices.forEach((k, v) {
        if (v is num) prices[k] = v.toDouble();
      });
    }
    return AppSettings(
      isDarkMode: j['isDarkMode'] as bool? ?? true,
      monthlyBudget: (j['monthlyBudget'] as num?)?.toDouble() ?? 5500,
      fuelPrices: prices,
      currency: j['currency'] as String? ?? 'ج.م',
      driverName: j['driverName'] as String? ?? 'كابتن',
      enableDriverMode: j['enableDriverMode'] as bool? ?? true,
    );
  }
}

class SmartInsight {
  final String title;
  final String message;
  final String severity; // 'danger', 'warning', 'info', 'good'
  final String actionLabel;
  final int targetTab;

  const SmartInsight({
    required this.title,
    required this.message,
    required this.severity,
    this.actionLabel = '',
    this.targetTab = 0,
  });
}

class ChatMessage {
  final String text;
  final bool isUser;
  final String? severity;
  final List<String> bullets;
  final String? estimatedCost;
  final DateTime timestamp;

  const ChatMessage({
    required this.text,
    required this.isUser,
    this.severity,
    this.bullets = const [],
    this.estimatedCost,
    required this.timestamp,
  });
}

String encodeList<T>(List<T> items, Map<String, dynamic> Function(T) toJson) =>
    jsonEncode(items.map(toJson).toList());
