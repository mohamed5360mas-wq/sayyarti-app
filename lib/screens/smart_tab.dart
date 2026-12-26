import 'package:material_ui/material_ui.dart';
import '../data/knowledge_base.dart';
import '../models/car_models.dart';
import '../services/native_bridge.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_sheets.dart';
import '../widgets/common_widgets.dart';

class SmartTab extends StatefulWidget {
  final StorageService store;
  const SmartTab({super.key, required this.store});

  @override
  State<SmartTab> createState() => _SmartTabState();
}

class _SmartTabState extends State<SmartTab> {
  int _tool = 0; // 0: المساعد, 1: OBD2, 2: التابلوه, 3: الركنة, 4: الزيت والطوارئ
  final _chatCtrl = TextEditingController();
  final _obdSearchCtrl = TextEditingController();
  final List<ChatMessage> _messages = [];
  String _lightFilter = 'all';

  @override
  void initState() {
    super.initState();
    _messages.add(ChatMessage(
      text: 'أهلاً بيك في مساعد سيارتي الذكي! اسألني عن أي صوت، لمبة، رجة، دخان، استهلاك بنزين، أو صيانة — وبرد عليك فوراً حتى بدون إنترنت.',
      isUser: false,
      severity: 'good',
      bullets: const [
        'تقدر تختار سؤال جاهز من الأزرار السريعة تحت.',
        'أو اكتب عرض المشكلة بكلامك العادي.',
      ],
      timestamp: DateTime.now(),
    ));
  }

  @override
  void dispose() {
    _chatCtrl.dispose();
    _obdSearchCtrl.dispose();
    super.dispose();
  }

  void _sendPrompt(String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final v = widget.store.activeVehicle;
    final res = KnowledgeBase.analyzeQuery(clean, '${v.make} ${v.model}', v.oilViscosity);
    setState(() {
      _messages.add(ChatMessage(text: clean, isUser: true, timestamp: DateTime.now()));
      _messages.add(ChatMessage(
        text: res.reply,
        isUser: false,
        severity: res.severity,
        bullets: res.bullets,
        estimatedCost: res.estimatedCost,
        timestamp: DateTime.now(),
      ));
      _chatCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 98),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _toolChip('المساعد الذكي', Icons.auto_awesome_rounded, 0),
              _toolChip('أكواد OBD2', Icons.memory_rounded, 1),
              _toolChip('لمبات التابلوه', Icons.warning_amber_rounded, 2),
              _toolChip('مكان الركنة', Icons.local_parking_rounded, 3),
              _toolChip('الزيت والطوارئ', Icons.sos_rounded, 4),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_tool == 0) _buildAssistant(context),
        if (_tool == 1) _buildObdLookup(context),
        if (_tool == 2) _buildDashLights(context),
        if (_tool == 3) _buildParking(context),
        if (_tool == 4) _buildOilAndEmergency(context),
      ],
    );
  }

  Widget _toolChip(String label, IconData icon, int idx) {
    final sel = _tool == idx;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: ChoiceChip(
        avatar: Icon(icon, size: 17, color: sel ? const Color(0xFF041C17) : AppColors.primary),
        label: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: sel ? const Color(0xFF041C17) : null)),
        selected: sel,
        selectedColor: AppColors.primary,
        onSelected: (_) => setState(() => _tool = idx),
      ),
    );
  }

  Widget _buildAssistant(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CockpitCard(
          padding: const EdgeInsets.all(14),
          borderColor: AppColors.primary.withValues(alpha: 0.35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.psychology_rounded, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text('ميكانيكي سيارتي الذكي (يعمل أوفلاين)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: KnowledgeBase.quickAiPrompts.map((p) => ActionChip(
                  label: Text(p, style: const TextStyle(fontSize: 11)),
                  onPressed: () => _sendPrompt(p),
                )).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ..._messages.map((m) {
          final c = severityColor(m.severity ?? 'info');
          return Align(
            alignment: m.isUser ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.86),
              decoration: BoxDecoration(
                color: m.isUser ? AppColors.primary : AppColors.card(context),
                borderRadius: BorderRadius.circular(18),
                border: m.isUser ? null : Border.all(color: c.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.text,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: m.isUser ? const Color(0xFF041C17) : AppColors.text(context),
                    ),
                  ),
                  if (m.bullets.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ...m.bullets.map((b) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ', style: TextStyle(color: c, fontWeight: FontWeight.w900)),
                          Expanded(child: Text(b, style: TextStyle(fontSize: 12.2, color: AppColors.subtext(context), height: 1.4))),
                        ],
                      ),
                    )),
                  ],
                  if (m.estimatedCost != null) ...[
                    const SizedBox(height: 6),
                    StatusPill(label: 'التقدير التقريبي: ${m.estimatedCost}', color: c, icon: Icons.payments_rounded),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _chatCtrl,
                onSubmitted: _sendPrompt,
                decoration: const InputDecoration(
                  hintText: 'اكتب العَرَض أو سؤالك هنا...',
                  prefixIcon: Icon(Icons.chat_bubble_outline_rounded),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: () => _sendPrompt(_chatCtrl.text),
              icon: const Icon(Icons.send_rounded),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: const Color(0xFF041C17),
                padding: const EdgeInsets.all(14),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildObdLookup(BuildContext context) {
    final q = _obdSearchCtrl.text.trim().toUpperCase();
    final filtered = q.isEmpty
        ? KnowledgeBase.obdCodes
        : KnowledgeBase.obdCodes
            .where((c) =>
                c.code.contains(q) ||
                c.titleAr.contains(_obdSearchCtrl.text.trim()) ||
                c.category.contains(_obdSearchCtrl.text.trim()))
            .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _obdSearchCtrl,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'ابحث بكود العطل أو الكلمة (مثال: P0300 أو حرارة أو زيت)',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        Text('عدد الأكواد المتاحة أوفلاين: ${filtered.length}',
            style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
        const SizedBox(height: 10),
        ...filtered.map((code) {
          final c = severityColor(code.severity);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CockpitCard(
              borderColor: c.withValues(alpha: 0.35),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: c.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(code.code, style: TextStyle(color: c, fontWeight: FontWeight.w900, fontSize: 14)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(code.titleAr, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(code.explanation, style: TextStyle(fontSize: 12.2, color: AppColors.subtext(context))),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: code.causes
                        .map((cause) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.cardAlt(context),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(cause, style: const TextStyle(fontSize: 11)),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  Text('✅ التصرف الصحيح: ${code.action}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('تكلفة الإصلاح التقريبية في مصر: ${code.estCostEgp}',
                      style: TextStyle(fontSize: 11.5, color: c, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDashLights(BuildContext context) {
    final list = _lightFilter == 'all'
        ? KnowledgeBase.dashLights
        : KnowledgeBase.dashLights.where((l) => l.color == _lightFilter).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _filterBtn('الكل', 'all', AppColors.secondary),
            const SizedBox(width: 6),
            _filterBtn('أحمر (خطر)', 'red', AppColors.danger),
            const SizedBox(width: 6),
            _filterBtn('أصفر (تحذير)', 'amber', AppColors.warning),
            const SizedBox(width: 6),
            _filterBtn('أخضر', 'green', AppColors.primary),
          ],
        ),
        const SizedBox(height: 12),
        ...list.map((l) {
          final c = severityColor(l.color);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CockpitCard(
              borderColor: c.withValues(alpha: 0.4),
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_dashIcon(l.iconType), color: c, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(l.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
                            StatusPill(
                              label: l.color == 'red' ? 'قف فوراً' : l.color == 'amber' ? 'تحذير' : 'معلومة',
                              color: c,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(l.meaning, style: TextStyle(fontSize: 12.2, color: AppColors.subtext(context))),
                        const SizedBox(height: 5),
                        Text('التصرف: ${l.action}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _filterBtn(String label, String key, Color color) {
    final sel = _lightFilter == key;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _lightFilter = key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: sel ? color.withValues(alpha: 0.22) : AppColors.card(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: sel ? color : AppColors.border(context)),
          ),
          child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: sel ? color : null)),
        ),
      ),
    );
  }

  IconData _dashIcon(String type) {
    switch (type) {
      case 'oil':
        return Icons.oil_barrel_rounded;
      case 'temp':
        return Icons.thermostat_rounded;
      case 'battery':
        return Icons.battery_alert_rounded;
      case 'brake':
        return Icons.disc_full_rounded;
      case 'airbag':
        return Icons.airline_seat_recline_normal_rounded;
      case 'engine':
        return Icons.engineering_rounded;
      case 'abs':
        return Icons.do_not_disturb_on_rounded;
      case 'tire':
        return Icons.tire_repair_rounded;
      case 'esp':
        return Icons.waves_rounded;
      case 'fuel':
        return Icons.local_gas_station_rounded;
      case 'washer':
        return Icons.water_drop_rounded;
      case 'light':
        return Icons.highlight_rounded;
      case 'cruise':
        return Icons.speed_rounded;
      default:
        return Icons.eco_rounded;
    }
  }

  Widget _buildParking(BuildContext context) {
    final spot = widget.store.parkingSpot;
    if (spot == null) {
      return CockpitCard(
        child: Column(
          children: [
            const Icon(Icons.local_parking_rounded, size: 54, color: AppColors.primary),
            const SizedBox(height: 10),
            const Text('لا يوجد مكان ركنة محفوظ حالياً', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 4),
            Text('احفظ الدور ورقم العمود وابدأ عداد رسوم الجراج بضغطة واحدة',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: AppColors.subtext(context))),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => showSaveParkingSheet(context, widget.store),
              icon: const Icon(Icons.pin_drop_rounded),
              label: const Text('احفظ مكان عربيتي الآن'),
            ),
          ],
        ),
      );
    }

    final elapsedMin = DateTime.now().difference(spot.savedAt).inMinutes.clamp(0, 99999);
    final hrs = elapsedMin ~/ 60;
    final mins = elapsedMin % 60;
    final estFee = ((elapsedMin / 60).ceil().clamp(1, 999)) * spot.hourlyRate;
    final remainMin = spot.timerMinutes - elapsedMin;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [const Color(0xFF14B8A6).withValues(alpha: 0.25), AppColors.card(context)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            border: Border.all(color: const Color(0xFF14B8A6).withValues(alpha: 0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.local_parking_rounded, color: Color(0xFF14B8A6), size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(spot.label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                        Text('تم الحفظ: ${spot.savedAt.hour}:${spot.savedAt.minute.toString().padLeft(2, '0')}',
                            style: TextStyle(fontSize: 12, color: AppColors.subtext(context))),
                      ],
                    ),
                  ),
                  StatusPill(
                    label: remainMin >= 0 ? 'باقي $remainMin د' : 'تجاوزت المدة!',
                    color: remainMin >= 0 ? AppColors.primary : AppColors.danger,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _parkBox('الدور', spot.floor.isEmpty ? '-' : spot.floor)),
                  const SizedBox(width: 8),
                  Expanded(child: _parkBox('العمود', spot.pillar.isEmpty ? '-' : spot.pillar)),
                  const SizedBox(width: 8),
                  Expanded(child: _parkBox('المدة', '$hrsس $minsد')),
                ],
              ),
              if (spot.zone.isNotEmpty || spot.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text([spot.zone, spot.notes].where((s) => s.isNotEmpty).join(' • '),
                    style: TextStyle(fontSize: 12.5, color: AppColors.subtext(context))),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text('التكلفة التقديرية للجراج: ${Fmt.money(estFee)}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.primary)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => showSaveParkingSheet(context, widget.store),
                icon: const Icon(Icons.edit_location_alt_rounded),
                label: const Text('تحديث الركنة'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  widget.store.addExpense(ExpenseRecord(
                    id: widget.store.newId('e'),
                    vehicleId: widget.store.activeVehicle.id,
                    title: 'ركنة: ${spot.label}',
                    category: 'ركنة',
                    amount: estFee,
                    date: DateTime.now(),
                  ));
                  widget.store.saveParkingSpot(null);
                  showToast(context, 'تم تسجيل رسوم الركنة في المصاريف ومسح المكان');
                },
                icon: const Icon(Icons.check_rounded),
                label: const Text('خروج وتسجيل الرسوم'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _parkBox(String label, String val) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.cardAlt(context).withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: AppColors.subtext(context))),
          Text(val, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
        ],
      ),
    );
  }

  Widget _buildOilAndEmergency(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'أرقام الطوارئ والإغاثة في مصر'),
        ...KnowledgeBase.egyptEmergency.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CockpitCard(
                padding: const EdgeInsets.all(13),
                onTap: () => NativeBridge.dialNumber(e.number),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (e.category == 'طوارئ' ? AppColors.danger : AppColors.warning).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.call_rounded,
                        color: e.category == 'طوارئ' ? AppColors.danger : AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                          Text(e.subtitle, style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
                        ],
                      ),
                    ),
                    StatusPill(
                      label: e.number,
                      color: e.category == 'طوارئ' ? AppColors.danger : AppColors.warning,
                    ),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 12),
        const SectionHeader(title: 'دليل التصرف عند أعطال الطريق'),
        ...KnowledgeBase.breakdownGuides.map((g) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CockpitCard(
                padding: const EdgeInsets.all(14),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(top: 6),
                  shape: const Border(),
                  title: Text(g.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  subtitle: Text('الأهمية: ${g.urgency}', style: const TextStyle(fontSize: 11.5, color: AppColors.warning)),
                  children: g.steps.asMap().entries.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 10,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.18),
                          child: Text('${s.key + 1}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(s.value, style: TextStyle(fontSize: 12.5, color: AppColors.subtext(context), height: 1.4))),
                      ],
                    ),
                  )).toList(),
                ),
              ),
            )),
        const SizedBox(height: 12),
        const SectionHeader(title: 'دليل لزوجة الزيت لمناخ مصر'),
        ...KnowledgeBase.oilGuide.map((o) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CockpitCard(
                padding: const EdgeInsets.all(13),
                borderColor: o['grade'] == widget.store.activeVehicle.oilViscosity
                    ? AppColors.primary.withValues(alpha: 0.55)
                    : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusPill(label: o['grade']!, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(o['interval']!, style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context), fontWeight: FontWeight.w700)),
                        ),
                        if (o['grade'] == widget.store.activeVehicle.oilViscosity)
                          const StatusPill(label: 'سيارتك', color: AppColors.secondary),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(o['bestFor']!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                    Text(o['benefit']!, style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context))),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}
