import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 1, rule slide: hiding the API key in nginx leaves an open LLM relay; move prompt, schema,
/// allowlist, and guard into an Intent-Only BFF (and compare with 2026 Firebase AI Logic).
class GuardRuleSlide extends FlutterDeckSlideWidget {
  const GuardRuleSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/guard-rule',
            title: "11. Kural 1: API key'i saklamak yetmez, Open Relay açığını kapat",
            speakerNotes: 'SAY\n'
                '- İlk başta ben de API anahtarını tarayıcıdan çıkarıp nginx arkasına koydum; ama bir senior sorsa haklıydı: "/api/gemini/generate endpoint\'ine kendi prompt\'umu POST etsem yanıt veriyor mu?" İlk sürümde veriyordu, çünkü o bir Open LLM Relay\'di.\n'
                "- Çözüm Intent-Only BFF (/api/judge): tarayıcı artık ne prompt ne şema gönderiyor, sadece 78 byte'lık `{cityId, ingredientIds}` gidiyor.\n"
                '- Girişli mobil uygulamalarda bunun yönetilen karşılığı 2026 Firebase AI Logic Server Prompt Templates + zorunlu App Check; login olmayan QR sahne oyununda ise kontrol bizdeki Cloud Run BFF.\n'
                'NEXT  "Eski açık relay ile yeni Intent-Only BFF farkını koda bakalım."',
          ),
        );

  static const double _gap = 18;
  static const double _cardTitleSize = 32;
  static const double _cardLineSize = 27;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 1 / 5 · AI SINIRI',
          title: "API key'i nginx'e saklamak yetmez: Open Relay açığı",
          act: StoryAct.realNumbers,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NewWordCard(
                word: 'Intent BFF',
                definition:
                    "Tarayıcıdan ham prompt almaz; yalnızca izinli şehir + malzeme ID listesini (78 B) kabul edip prompt, şema ve guard'ı sunucuda kurar.",
              ),
              SizedBox(height: _gap),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'ESKİ YAKLAŞIM · OPEN LLM RELAY',
                        title: '/api/gemini/generate ham proxy',
                        talkTitleFontSize: _cardTitleSize,
                        talkBulletFontSize: _cardLineSize,
                        accentColor: DeckColors.googleRed,
                        bullets: [
                          'Anahtar gizli, ama herhangi bir curl serbest prompt atabilir.',
                          'Tarayıcı her serviste 1.583 byte prompt + JSON şeması taşır.',
                          'Kuralları ve sistem talimatını istemci belirlemiş olur.',
                        ],
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'YENİ MİMARİ · INTENT-ONLY BFF',
                        title: '/api/judge (78 B, 20x küçük)',
                        talkTitleFontSize: _cardTitleSize,
                        talkBulletFontSize: _cardLineSize,
                        accentColor: DeckColors.googleGreen,
                        bullets: [
                          'Allowlist dışı anahtar/malzeme -> anında HTTP 400.',
                          "Prompt, schema, GEMINI_API_KEY (bellek) ve tuz guard'ı sunucuda (422).",
                          '2026 alternatifi: Firebase AI Logic Server Prompt Templates + App Check.',
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: _gap),
              AdvancedNote(
                'girişli uygulamalarda Firebase AI Logic Server Templates + App Check sıfır backend sağlar; login olmayan konferans QR oyununda Cloud Run BFF zorunludur',
              ),
            ],
          ),
        );
      },
    );
  }
}
