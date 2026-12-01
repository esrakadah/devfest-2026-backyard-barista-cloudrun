import 'dart:async';
import 'dart:convert';

import 'package:backyard_barista_cloudrun/config/city_edition_controller.dart';
import 'package:backyard_barista_cloudrun/data/ingredients_catalog.dart';
import 'package:backyard_barista_cloudrun/models/cafe_review.dart';
import 'package:backyard_barista_cloudrun/models/judge_outcome.dart';
import 'package:backyard_barista_cloudrun/services/cafe_judge_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const bffPath = '/api/judge';
  final izmirEdition = CityEditionController(remoteConfigCityCode: 'izmir').activeEdition;
  final sweetTray = <CafeIngredient>[
    IngredientsCatalog.findById('espresso')!,
    IngredientsCatalog.findById('izmir_bomba')!,
    IngredientsCatalog.findById('sugar_jar')!,
  ];

  String validBffSuccessBody() => jsonEncode(<String, dynamic>{
        'ratingStars': maxCafeRatingStars,
        'tasteVerdict': TasteVerdict.sweetPerfection.jsonValue,
        'customerFace': CustomerFaceState.happy.jsonValue,
        'headline': 'Kordon harikası!',
        'customerReaction': 'İzmir Bomba tam kıvamında, 5 yıldız!',
        'cityBonusTip': 40,
      });

  http.Response utf8BffSuccessResponse({Map<String, String> extraHeaders = const <String, String>{}}) =>
      http.Response.bytes(
        utf8.encode(validBffSuccessBody()),
        200,
        headers: <String, String>{
          'content-type': 'application/json; charset=utf-8',
          ...extraHeaders,
        },
      );

  group('JudgeAttemptResult mapping', () {
    test('maps HTTP 200 + latency header to JudgeAttemptSuccess', () async {
      final service = CafeJudgeService(
        clock: () => DateTime.utc(2026, 12, 5, 10),
        httpClient: MockClient(
          (request) async => utf8BffSuccessResponse(
            extraHeaders: const <String, String>{'x-judge-latency-ms': '412'},
          ),
        ),
        geminiProxyPath: bffPath,
      );

      final review = await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);

      expect(review.source, JudgeSource.liveGemini);
      expect(service.lastCloudAttempt, isA<JudgeAttemptSuccess>());
      final success = service.lastCloudAttempt! as JudgeAttemptSuccess;
      expect(success.latency, const Duration(milliseconds: 412));
    });

    test('maps HTTP 429, 422, TimeoutException, and malformed JSON to distinct sealed variants', () async {
      var mode = '429';
      final service = CafeJudgeService(
        clock: () => DateTime.utc(2026, 12, 5, 10),
        circuitBreaker: JudgeCircuitBreaker(
          clock: () => DateTime.utc(2026, 12, 5, 10),
          failureThreshold: 99,
        ),
        httpClient: MockClient((request) async {
          switch (mode) {
            case '429':
              return http.Response('{"error":"upstream_rate_limited"}', 429);
            case '422':
              return http.Response('{"error":"guard_rejected"}', 422);
            case 'timeout':
              throw TimeoutException('request timed out');
            default:
              return http.Response('{not-valid-json', 200);
          }
        }),
        geminiProxyPath: bffPath,
      );

      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      expect(service.lastCloudAttempt, isA<JudgeAttemptRateLimited>());

      mode = '422';
      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      expect(service.lastCloudAttempt, isA<JudgeAttemptGuardRejected>());

      mode = 'timeout';
      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      expect(service.lastCloudAttempt, isA<JudgeAttemptTimedOut>());

      mode = 'malformed';
      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      expect(service.lastCloudAttempt, isA<JudgeAttemptSchemaInvalid>());
    });
  });

  group('JudgeCircuitBreaker', () {
    test('stays closed on first 429, opens on second 429, and short-circuits third call with 0 HTTP', () async {
      var now = DateTime.utc(2026, 12, 5, 10);
      var httpCallCount = 0;

      final service = CafeJudgeService(
        clock: () => now,
        httpClient: MockClient((request) async {
          httpCallCount++;
          return http.Response('Too Many Requests', 429);
        }),
        geminiProxyPath: bffPath,
      );

      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      expect(httpCallCount, 1);
      expect(service.circuitBreaker.state, CircuitBreakerState.closed);
      expect(service.lastCloudAttempt, isA<JudgeAttemptRateLimited>());

      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      expect(httpCallCount, 2);
      expect(service.circuitBreaker.state, CircuitBreakerState.open);
      expect(service.lastCloudAttempt, isA<JudgeAttemptRateLimited>());

      // 3rd call while open must make 0 HTTP calls.
      now = now.add(const Duration(seconds: 10));
      final thirdReview = await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      expect(httpCallCount, 2);
      expect(thirdReview.source, JudgeSource.offlineBundle);
      expect(service.lastCloudAttempt, isA<JudgeAttemptCircuitOpen>());
      final openAttempt = service.lastCloudAttempt! as JudgeAttemptCircuitOpen;
      expect(openAttempt.retryAfter, const Duration(seconds: 20));
    });

    test('probes in half-open after cooldown; success closes breaker and 429 re-opens it', () async {
      var now = DateTime.utc(2026, 12, 5, 10);
      var statusCode = 429;
      var httpCallCount = 0;

      final service = CafeJudgeService(
        clock: () => now,
        httpClient: MockClient((request) async {
          httpCallCount++;
          if (statusCode == 200) {
            return utf8BffSuccessResponse();
          }
          return http.Response('Too Many Requests', statusCode);
        }),
        geminiProxyPath: bffPath,
      );

      // Trip the breaker with 2 consecutive 429s.
      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      expect(service.circuitBreaker.state, CircuitBreakerState.open);
      expect(httpCallCount, 2);

      // Advance past 30s cooldown -> halfOpen probe still fails with 429 -> re-opens immediately.
      now = now.add(const Duration(seconds: 31));
      expect(service.circuitBreaker.state, CircuitBreakerState.halfOpen);
      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      expect(httpCallCount, 3);
      expect(service.circuitBreaker.state, CircuitBreakerState.open);

      // Advance past second 30s cooldown -> halfOpen probe returns 200 -> closes circuit.
      statusCode = 200;
      now = now.add(const Duration(seconds: 30));
      expect(service.circuitBreaker.state, CircuitBreakerState.halfOpen);
      final recoveredReview = await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      expect(httpCallCount, 4);
      expect(recoveredReview.source, JudgeSource.liveGemini);
      expect(service.circuitBreaker.state, CircuitBreakerState.closed);
    });

    test('guard rejection (422) and schema invalid never trip the availability circuit breaker', () async {
      var statusCode = 422;
      var httpCallCount = 0;

      final service = CafeJudgeService(
        clock: () => DateTime.utc(2026, 12, 5, 10),
        httpClient: MockClient((request) async {
          httpCallCount++;
          if (statusCode == 422) {
            return http.Response('{"error":"guard_rejected"}', 422);
          }
          return http.Response('{"ratingStars":"bad"}', 200);
        }),
        geminiProxyPath: bffPath,
      );

      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      statusCode = 200;
      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);
      await service.evaluateOrder(selectedIngredients: sweetTray, cityEdition: izmirEdition);

      expect(httpCallCount, 4);
      expect(service.circuitBreaker.state, CircuitBreakerState.closed);
    });
  });
}
