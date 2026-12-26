import 'package:flutter_test/flutter_test.dart';
import 'package:sayyarti/data/knowledge_base.dart';
import 'package:sayyarti/main.dart';
import 'package:sayyarti/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Sayyarti dashboard loads cleanly with sample Egyptian vehicle', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = StorageService();
    await store.init();

    expect(store.vehicles.isNotEmpty, true);
    expect(store.averageKmPerLiter, greaterThan(5));
    expect(store.carHealthScore, inInclusiveRange(15, 100));
    expect(KnowledgeBase.obdCodes.length, greaterThanOrEqualTo(20));

    final ai = KnowledgeBase.analyzeQuery('استهلاك البنزين زاد فجأة', 'إلنترا MD', '5W-30');
    expect(ai.bullets.isNotEmpty, true);

    await tester.pumpWidget(SayyartiApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('سيارتي'), findsOneWidget);
    expect(find.text('إجراءات سريعة'), findsOneWidget);
    expect(find.text('صحة السيارة'), findsOneWidget);
    expect(find.text('عمر الزيت'), findsOneWidget);
  });
}
