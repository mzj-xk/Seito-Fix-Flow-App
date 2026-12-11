import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:seito_fix_flow/features/work_order/data/stores/parts_checklist_store.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/parts_checklist_draft.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/parts_checklist_store.dart';

PartsChecklistDraft _draft({
  String userId = 'u-1',
  String orderId = 'wo-1',
  Set<String> ids = const {'p-1'},
  DateTime? updatedAt,
}) => PartsChecklistDraft(
  userId: userId,
  orderId: orderId,
  confirmedPartIds: ids,
  fingerprint: 'p-1:1',
  updatedAt: updatedAt ?? DateTime.utc(2026, 12, 11),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saves and reads a draft', () async {
    final store = SharedPreferencesPartsChecklistStore(
      now: () => DateTime.utc(2026, 12, 11),
    );
    await store.save(_draft(ids: {'p-1', 'p-2'}));

    final draft = await store.read('u-1', 'wo-1');
    expect(draft?.confirmedPartIds, {'p-1', 'p-2'});
    expect(draft?.fingerprint, 'p-1:1');
  });

  test('read deletes an expired draft', () async {
    final store = SharedPreferencesPartsChecklistStore(
      now: () => DateTime.utc(2026, 12, 11),
    );
    await store.save(_draft(updatedAt: DateTime.utc(2026, 12, 1)));

    expect(await store.read('u-1', 'wo-1'), isNull);
    expect(await store.read('u-1', 'wo-1'), isNull);
  });

  test('purge removes old drafts but keeps fresh ones', () async {
    final now = DateTime.utc(2026, 12, 11);
    final store = SharedPreferencesPartsChecklistStore(now: () => now);
    await store.save(
      _draft(orderId: 'old', updatedAt: now.subtract(const Duration(days: 8))),
    );
    await store.save(_draft(orderId: 'fresh', updatedAt: now));

    expect(await store.purgeExpired(partsChecklistTtl), 1);
    expect(await store.read('u-1', 'old'), isNull);
    expect(await store.read('u-1', 'fresh'), isNotNull);
  });

  test('corrupt JSON is removed instead of crashing', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('parts_checklist.v1.u-1.wo-1', '{not-json');
    final store = SharedPreferencesPartsChecklistStore();

    expect(await store.read('u-1', 'wo-1'), isNull);
    expect(prefs.getString('parts_checklist.v1.u-1.wo-1'), isNull);
  });

  test('save and purge are serialized', () async {
    final now = DateTime.utc(2026, 12, 11);
    final store = SharedPreferencesPartsChecklistStore(now: () => now);
    await store.save(_draft(updatedAt: now.subtract(const Duration(days: 8))));

    await Future.wait([
      store.purgeExpired(partsChecklistTtl),
      store.save(_draft(updatedAt: now)),
    ]);

    expect(await store.read('u-1', 'wo-1'), isNotNull);
  });
}
