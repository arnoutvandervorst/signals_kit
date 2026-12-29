import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:signals_kit/signals_kit.dart';

class _Item implements HasId {
  @override
  final String id;
  const _Item(this.id);
}

List<_Item> _items(int from, int count) => [for (var i = from; i < from + count; i++) _Item('$i')];

/// Paging with a live first page and frozen older pages, through the test seams.
void main() {
  late StreamController<List<_Item>> live;
  setUp(() => live = StreamController<List<_Item>>.broadcast());
  tearDown(() => live.close());

  PageState<_Item> page(Future<List<_Item>> Function(int index) tail) {
    final state = PageState<_Item>(
      liveness: PageLiveness.firstPageOnly,
      pages: (_) => live.stream,
      tailPages: tail,
    );
    addTearDown(state.dispose);
    return state;
  }

  Future<void> emit(List<_Item> items) async {
    live.add(items);
    await pumpEventQueue();
  }

  List<String> ids(PageState<_Item> state) => [for (final item in state.items.value) item.id];

  test('an empty older page ends the list, also after a new item', () async {
    var fetches = 0;
    final state = page((_) async {
      fetches++;
      return [];
    });
    await emit(_items(1, kPageSize));
    await state.fetchMore();
    expect(state.hasMore.value, isFalse);

    await emit(_items(0, kPageSize));
    expect(state.hasMore.value, isFalse);
    await state.fetchMore();
    expect(fetches, 1);
    expect(ids(state), [for (var i = 0; i <= kPageSize; i++) '$i'], reason: 'the item pushed out of the live page stays');
  });

  test('a removed older item stays away at the next emission', () async {
    final state = page((_) async => _items(100, 3));
    await emit(_items(1, kPageSize));
    await state.fetchMore();
    state.remove('101');
    expect(ids(state), isNot(contains('101')));

    await emit(_items(0, kPageSize));
    expect(ids(state), isNot(contains('101')));
    expect(ids(state), containsAll(['100', '102']));
  });

  test('a removed live item is not kept as an older one', () async {
    final state = page((_) async => _items(100, 3));
    await emit(_items(1, kPageSize));
    await state.fetchMore();
    state.remove('$kPageSize');
    await emit(_items(0, kPageSize));
    expect(ids(state), isNot(contains('$kPageSize')));
  });

  test('a failed older page is reported, not thrown, and can be tried again', () async {
    final reported = <Object>[];
    final before = SignalsKitLog.exception;
    SignalsKitLog.exception = (_, error, _) async => reported.add(error);
    addTearDown(() => SignalsKitLog.exception = before);

    var offline = true;
    final state = page((_) async => offline ? throw StateError('offline') : _items(100, 3));
    await emit(_items(1, kPageSize));
    await state.fetchMore();
    expect(reported, hasLength(1));
    expect(state.isFetching.value, isFalse);

    offline = false;
    await state.fetchMore();
    expect(ids(state), contains('100'));
  });
}
