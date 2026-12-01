import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_diagrams.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 5, first slide: the API key stays on the server, and two checks prove it.
class KeyRuleSlide extends FlutterDeckSlideWidget {
  const KeyRuleSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/key-rule',
            title: '22. Kural 5: anahtar sunucuda kalır',
            speakerNotes: 'SAY\n'
                '- Beşinci kural: API anahtarı tarayıcıya inerse herkes okur ve sizin kotanızdan harcar.\n'
                "- İstemci Cloud Run'daki nginx proxy'ye gider; `proxy_set_header` anahtarı sunucu tarafında ekler.\n"
                '- İki kanıt: widget testi giden istekte anahtar olmadığını doğrular, CI ise `build/web` paketini `AIza` kalıbı için tarar. Üretimde buna App Check eklenir.\n'
                'NEXT  "Anahtar sunucuda güvende. Peki modeli ne sıklıkla çağırıyoruz?"',
          ),
        );

  static const double _gap = 18;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 5 / 5',
          title: 'Anahtar sunucuda kalır',
          act: StoryAct.underTheHood,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NewWordCard(
                word: 'Proxy',
                definition: 'Tarayıcı ile Gemini arasındaki aracı sunucu. API anahtarını isteğe o ekler.',
              ),
              SizedBox(height: _gap),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: KeyProxyDiagram()),
                    SizedBox(width: _gap),
                    Expanded(
                      child: LessonCodeCard(
                        label: 'SUNUCU · ANAHTARI BURASI EKLER',
                        filePathLabel: 'nginx/default.conf.template · sadeleştirildi',
                        accentColor: DeckColors.googleGreen,
                        lines: [
                          CodeLine('location = /api/gemini/generate {'),
                          CodeLine('  limit_req zone=gemini_all burst=20;'),
                          CodeLine('  proxy_pass https://...googleapis.com/...;'),
                          CodeLine.pointAt('  proxy_set_header x-goog-api-key'),
                          CodeLine(r'      "${GEMINI_API_KEY}";'),
                          CodeLine('}'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: _gap),
              Row(
                children: [
                  Expanded(child: ProofChip(label: 'TEST', text: 'Tarayıcıdan giden istekte anahtar yok.')),
                  SizedBox(width: _gap),
                  Expanded(child: ProofChip(label: 'CI', text: 'Pakette anahtar kalıbı arar; bulursa build kırmızı.')),
                ],
              ),
              SizedBox(height: _gap),
              AdvancedNote(
                "proxy'de kimlik kontrolü yok, isteyen bu adrese istek atabilir; üretimde yol App Check, bu demoda yok",
              ),
            ],
          ),
        );
      },
    );
  }
}
