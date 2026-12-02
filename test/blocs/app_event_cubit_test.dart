import 'package:flutter_prakash_core/flutter_prakash_core.dart' hide test;
import 'package:flutter_test/flutter_test.dart';

class _TestEvent extends AppEvent {
  final String name;
  const _TestEvent(this.name);
}

void main() {
  group('AppEventCubit', () {
    test('initial state is null and notifyChanged emits AppEventState', () async {
      final cubit = AppEventCubit();
      expect(cubit.state, isNull);

      const event = _TestEvent('profile_updated');
      cubit.notifyChanged(event);

      expect(cubit.state, isNotNull);
      expect(cubit.state!.event, event);

      await cubit.close();
    });
  });
}
