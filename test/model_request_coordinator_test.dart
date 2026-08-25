import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/simulation/model_request_coordinator.dart';

void main() {
  test(
    'central coordinator tracks and cancels every active operation',
    () async {
      final coordinator = ModelRequestCoordinator();
      addTearDown(coordinator.dispose);
      final snapshots = <List<ModelOperation>>[];
      final subscription = coordinator.watchOperations().listen(snapshots.add);
      addTearDown(subscription.cancel);

      final first = coordinator.begin('手动席位');
      final second = coordinator.begin('连接测试');
      var firstCancelled = 0;
      var secondCancelled = 0;
      first.cancellation.register('first-request', () => firstCancelled++);
      second.cancellation.register('second-request', () => secondCancelled++);

      expect(coordinator.activeOperations.map((item) => item.label), [
        '手动席位',
        '连接测试',
      ]);
      expect(coordinator.cancelAll(), 2);
      expect(firstCancelled, 1);
      expect(secondCancelled, 1);
      expect(first.cancellation.isCancelled, isTrue);
      expect(second.cancellation.isCancelled, isTrue);
      expect(coordinator.cancelAll(), 2);
      expect(firstCancelled, 1);
      expect(secondCancelled, 1);

      first.complete();
      second.complete();
      await Future<void>.delayed(Duration.zero);
      expect(coordinator.activeOperations, isEmpty);
      expect(snapshots.last, isEmpty);
    },
  );

  test('completing one operation does not cancel another', () {
    final coordinator = ModelRequestCoordinator();
    addTearDown(coordinator.dispose);
    final first = coordinator.begin('共创助手');
    final second = coordinator.begin('自动推演');
    var cancelled = false;
    second.cancellation.register('request', () => cancelled = true);

    first.complete();

    expect(coordinator.activeOperations.single.id, second.id);
    expect(cancelled, isFalse);
    expect(coordinator.cancel(first.id), isFalse);
  });

  test('active operation can be recovered by its stable scope', () {
    final coordinator = ModelRequestCoordinator();
    addTearDown(coordinator.dispose);
    final operation = coordinator.begin(
      '批量判词',
      scopeKey: 'simulation-verdicts:world:run',
    );

    expect(
      coordinator.operationForScope('simulation-verdicts:world:run')?.id,
      operation.id,
    );
    operation.complete();
    expect(
      coordinator.operationForScope('simulation-verdicts:world:run'),
      isNull,
    );
  });
}
