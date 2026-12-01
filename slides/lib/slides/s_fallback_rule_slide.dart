import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 4, rule slide: typed error taxonomy (`sealed class JudgeAttemptResult`) and 30s client circuit breaker.
class FallbackRuleSlide extends FlutterDeckSlideWidget {
  const FallbackRuleSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/fallback-rule',
            title: '19. Kural 4: tipli JudgeAttemptResult + Circuit Breaker',
            speakerNotes: 'SAY\n'
                '- Dördüncü kural kalabalık altında dayanıklılık: eski kodda bulut çağrısı `Future<CafeReview?>` dönüyordu; 429, timeout ve bozuk JSON tek `null` altında kayboluyordu ve 429 fırtınasında her telefon 8 saniye beklemeye devam ediyordu.\n'
                '- Şimdi solda yedi dallı `sealed class JudgeAttemptResult` var: başarı, 429, timeout, guard reddi, şema hatası, ağ hatası ve devre açık atlaması ayrı tipler.\n'
                "- Sağda 30 saniyelik Circuit Breaker: ardışık 2 adet 429 veya timeout sonrası 3. istek 0 milisaniyede yerel Gemma veya hazır JSON'a atlar; önemli ayrım, HTTP 422 guard reddi altyapı arızası olmadığı için devreyi açmaz.\n"
                'NEXT  "Şimdi bulut kapalıyken B planını bu laptopta canlı görelim."',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 4 / 5 · DAYANIKLILIK',
          title: "Null dönen çağrıdan tipli hataya ve Circuit Breaker'a",
          act: StoryAct.underTheHood,
          child: LessonCodeBody(
            left: LessonCodeCard(
              label: 'TİPLİ SONUÇ · SESSİZ NULL YOK',
              filePathLabel: 'lib/models/judge_outcome.dart',
              accentColor: DeckColors.googleBlue,
              lines: [
                CodeLine('sealed class JudgeAttemptResult {}'),
                CodeLine('final class JudgeAttemptSuccess ... // + X-Judge-Latency-Ms'),
                CodeLine.pointAt('final class JudgeAttemptRateLimited ... // 429'),
                CodeLine('final class JudgeAttemptTimedOut ... // 8 sn sınır'),
                CodeLine('final class JudgeAttemptGuardRejected ... // 422'),
                CodeLine('final class JudgeAttemptSchemaInvalid / CircuitOpen ...'),
              ],
            ),
            right: LessonCodeCard(
              label: '30 SN CLIENT CIRCUIT BREAKER',
              filePathLabel: 'lib/models/judge_outcome.dart',
              accentColor: DeckColors.googleGreen,
              lines: [
                CodeLine('if (circuitBreaker.shouldShortCircuit()) {'),
                CodeLine.pointAt('  return JudgeAttemptCircuitOpen(...); // 0 ms fallback'),
                CodeLine('}'),
                CodeLine('case JudgeAttemptRateLimited() || JudgeAttemptTimedOut():'),
                CodeLine('  if (++failures >= 2) _openedAt = _clock();'),
                CodeLine('case JudgeAttemptGuardRejected() || SchemaInvalid(): break;'),
              ],
            ),
            proof: ProofStrip(
              testName: 'judge_circuit_breaker_test.dart · 5/5 + half-open probe',
              outcome: '3. istekte 0 HTTP · 30 sn sonra half-open denemesi',
            ),
            advanced:
                'altyapı arızası (429/timeout) ile deterministik reddi (422 guard) ayırmak, yanlış alarmla bulutu kapatmayı önler',
          ),
        );
      },
    );
  }
}
