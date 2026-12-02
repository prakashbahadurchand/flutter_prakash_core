import 'package:dio/dio.dart';
import 'package:flutter_prakash_core/flutter_prakash_core.dart' hide test;
import 'package:flutter_test/flutter_test.dart';

class _TestPaginatedCubit extends PaginatedCubit<String, String> {
  final Future<Result<List<String>>> Function(int pageKey, String query, String? filter) onFetch;

  _TestPaginatedCubit({
    required this.onFetch,
  }) : super(pageSize: 2);

  @override
  Future<Result<List<String>>> fetchPageData({
    required int pageKey,
    required int pageSize,
    required String searchQuery,
    String? filter,
    CancelToken? cancelToken,
  }) {
    return onFetch(pageKey, searchQuery, filter);
  }
}

void main() {
  group('PaginatedCubit', () {
    test('loads initial page and updates totalLoaded', () async {
      final cubit = _TestPaginatedCubit(
        onFetch: (pageKey, query, filter) async {
          return const Result.success(['item1', 'item2']);
        },
      );

      final items = await cubit.loadPage(1);
      expect(items, ['item1', 'item2']);
      expect(cubit.state.totalLoaded, 2);

      await cubit.close();
    });

    test('throws on failure result during loadPage', () async {
      final cubit = _TestPaginatedCubit(
        onFetch: (pageKey, query, filter) async {
          return const Result.error(NetworkFailure('Network error'));
        },
      );

      await expectLater(cubit.loadPage(1), throwsA(isA<Exception>()));

      await cubit.close();
    });
  });
}
