import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 4, proof slide: compact nginx bucket + NatFunnelDiagram left, KonyaTelemetryCard right.
class HallLoadTestSlide extends FlutterDeckSlideWidget {
  const HallLoadTestSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/hall-load-test',
            title: '21. Kural 4, kanıt: Konya canlı yük testi',
            speakerNotes: 'SAY\n'
                "- [1:10] Konya'da 850 kişiyi aynı Wi-Fi'da görünce acı bir gerçekle tanıştık.\n"
                r'- 850 kişi salondan tek dış turnikeyle çıkıyor. `$binary_remote_addr` kurarsan bir kişi değil bütün salon kapıda kalır.'
                '\n'
                r'- [SOLA İŞARET ET] Bu yüzden `map "" $gemini_bucket` ile sabit kova kurduk: `10r/s` ve `burst=20`.'
                '\n'
                '- Taşan istek `429` alır, devre açılır, telefon anında "Yerel JSON Şeması" rozetine düşer.\n'
                '- [SAĞA İŞARET ET] Konya kanıtı: 3.581 canlı çağrı, dakikada 341 zirve istek ve 0 sunucu hatası.\n'
                "- Kural: Salon Wi-Fi tek IP'dir; sabit kova kur, taşanı yerel yedekle karşıla.\n"
                'NEXT  "Sistem ayakta kaldı. Peki 3.581 çağrının token faturası bizi neden cache tuzağına düşürmedi?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 4 / 5 · NAT VE CANLI KANIT',
          title: 'Salon NAT tuzağı: Konya canlı yük testi',
          act: StoryAct.underTheHood,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LessonCodeCard(
                            expandBody: false,
                            fontSize: 22,
                            label: 'NGINX NAT KOVA',
                            filePathLabel: 'nginx/default.conf.template',
                            accentColor: DeckColors.googleYellow,
                            lines: [
                              CodeLine(r'map "" $gemini_bucket { default "all"; }'),
                              CodeLine(r'limit_req_zone $gemini_bucket zone=g:1m'),
                              CodeLine('    rate=10r/s;'),
                              CodeLine.pointAt('limit_req zone=g burst=20 nodelay; // 429'),
                            ],
                          ),
                          SizedBox(height: 14),
                          Expanded(child: NatFunnelDiagram()),
                        ],
                      ),
                    ),
                    SizedBox(width: 18),
                    Expanded(child: KonyaTelemetryCard()),
                  ],
                ),
              ),
              SizedBox(height: 16),
              ProofStrip(
                testName: 'Cloud Logging · devfest-backyard-barista-2026',
                outcome: '0 HTTP hatası (%100 başarı)',
              ),
            ],
          ),
        );
      },
    );
  }
}
