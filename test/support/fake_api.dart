import 'dart:convert';

import 'package:estatement_app/core/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// two months of realistic data shared by every test
// october is an overspent month so both delta directions get exercised
const summaryFixture = {
  '2025-10': {'allowance': 800.0, 'reimbursements': 15.2, 'outgoing': -846.69, 'nett_cashflow': -31.49},
  '2025-11': {'allowance': 800.0, 'reimbursements': 42.5, 'outgoing': -650.0, 'nett_cashflow': 192.5},
};

const candleFixture = {
  '2025-10': {
    '2025-10-01': {'open': 7400.0, 'high': 7400.0, 'low': 7350.0, 'close': 7360.0, 'has_transactions': true},
    '2025-10-02': {'open': 7360.0, 'high': 7360.0, 'low': 7360.0, 'close': 7360.0, 'has_transactions': false},
  },
  '2025-11': {
    '2025-11-01': {'open': 7387.3, 'high': 7587.3, 'low': 7387.3, 'close': 7508.15, 'has_transactions': true},
    '2025-11-02': {'open': 7508.15, 'high': 7508.15, 'low': 7479.8, 'close': 7479.8, 'has_transactions': true},
  },
};

// 1 nov 2025 is a saturday, 1 oct 2025 is a wednesday
const heatFixture = {
  '2025-10': {
    '2025-09-29/2025-10-05': {'Monday': 0.0, 'Tuesday': 0.0, 'Wednesday': -60.0, 'Thursday': 0.0, 'Friday': 0.0, 'Saturday': 0.0, 'Sunday': 0.0},
  },
  '2025-11': {
    '2025-10-27/2025-11-02': {'Monday': 0.0, 'Tuesday': 0.0, 'Wednesday': 0.0, 'Thursday': 0.0, 'Friday': 0.0, 'Saturday': -45.0, 'Sunday': 800.0},
    '2025-11-03/2025-11-09': {'Monday': -120.0, 'Tuesday': -30.0, 'Wednesday': 0.0, 'Thursday': 0.0, 'Friday': 0.0, 'Saturday': 0.0, 'Sunday': 0.0},
  },
};

const categoryFixture = {
  '2025-10': {
    'food': {'amount': -100.0, 'count': 10},
    'leisure': {'amount': 0.0, 'count': 0},
    'drinks': {'amount': -50.0, 'count': 5},
    'necessities': {'amount': -10.0, 'count': 1},
  },
  '2025-11': {
    'leisure': {'amount': -131.8, 'count': 4},
    'drinks': {'amount': -89.45, 'count': 24},
    'food': {'amount': -351.45, 'count': 40},
    'necessities': {'amount': -22.0, 'count': 3},
  },
};

http.Response _json(Object body) => http.Response(jsonEncode(body), 200);

ApiClient fakeApi({int summaryStatus = 200, Set<String> failPaths = const {}}) {
  final client = MockClient((req) async {
    final path = req.url.path;
    final q = req.url.queryParameters;
    if (failPaths.contains(path)) return http.Response('{"detail":"boom"}', 500);
    switch (path) {
      case '/summary':
        return summaryStatus == 200
            ? _json(summaryFixture)
            : http.Response('{"detail":"no data found for session_id"}', summaryStatus);
      case '/candlestick':
        final months = q['months']!.split(',');
        return _json({for (final m in months) if (candleFixture[m] != null) m: candleFixture[m]});
      case '/heatmap':
        return _json(heatFixture[q['month']] ?? {});
      case '/categories':
        return _json(categoryFixture[q['month']] ?? {});
      case '/upload':
        return _json({'status': 'ok', 'session_id': 's1', 'rows': 12, 'month': '2025-12'});
    }
    return http.Response('not found', 404);
  });
  return ApiClient(baseUrl: 'http://test', sessionId: 's1', client: client);
}
