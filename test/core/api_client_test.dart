import 'package:estatement_app/core/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/fake_api.dart';

void main() {
  test('fetchSummary parses months', () async {
    final data = await fakeApi().fetchSummary();
    expect(data.keys, ['2025-10', '2025-11']);
  });

  test('404 surfaces as ApiException with the status code', () async {
    expect(
      fakeApi(summaryStatus: 404).fetchSummary(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404)),
    );
  });

  test('error detail text is passed through', () async {
    expect(
      fakeApi(failPaths: {'/heatmap'}).fetchHeatmap('2025-11'),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'boom')),
    );
  });

  test('fetchCandles sends every month and session id', () async {
    late Uri seen;
    final api = ApiClient(
      baseUrl: 'http://test',
      sessionId: 's1',
      client: MockClient((req) async {
        seen = req.url;
        return http.Response('{}', 200);
      }),
    );
    await api.fetchCandles(['2025-10', '2025-11']);
    expect(seen.queryParameters['months'], '2025-10,2025-11');
    expect(seen.queryParameters['session_id'], 's1');
  });

  test('connection failures become ApiException', () async {
    final api = ApiClient(
      baseUrl: 'http://test',
      sessionId: 's1',
      client: MockClient((_) async => throw Exception('offline')),
    );
    expect(api.fetchSummary(), throwsA(isA<ApiException>()));
  });

  test('upload returns the derived month', () async {
    expect(await fakeApi().uploadStatement(bytes: [1, 2, 3], filename: 'a.pdf'), '2025-12');
  });

  for (final (description, body) in [
    ('invalid JSON', 'not json'),
    ('a null month', '{"month": null}'),
  ]) {
    test('upload 200 with $description surfaces as ApiException', () async {
      final api = ApiClient(
        baseUrl: 'http://test',
        sessionId: 's1',
        client: MockClient((_) async => http.Response(body, 200)),
      );
      await expectLater(
        api.uploadStatement(bytes: [1], filename: 'a.pdf'),
        throwsA(isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 200)
            .having((e) => e.message, 'message', 'Upload failed. Please try again.')),
      );
    });
  }

  test('upload 422 shows the backend detail verbatim', () async {
    final api = ApiClient(
      baseUrl: 'http://test',
      sessionId: 's1',
      client: MockClient((_) async => http.Response('{"detail":"Could not find the statement period."}', 422)),
    );
    expect(
      api.uploadStatement(bytes: [1], filename: 'a.pdf'),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Could not find the statement period.')),
    );
  });
}
