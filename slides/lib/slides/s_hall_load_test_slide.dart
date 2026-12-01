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
                "- Görev 2'de rozetini aklında tutanlar: kimde 'Yerel JSON Şeması' yazdı? Salonda 850 telefon tek NAT IP'den çıkınca bu kural devreye girer.\n"
                r'- Klasik örnekler `$binary_remote_addr` kullanır; oysa salonda herkes dışarı tek IP ile çıkar. '
                "Nginx'te bu yüzden `map "
                r'"" $gemini_bucket` ile sabit kova kurduk.'
                '\n'
                "- Gerçek kanıt Konya'dan: Cloud Logging üzerinde doğrulanmış 3.581 canlı çağrı, 21 Kasım 11:54Z zirvede dakikada 341 istek ve 0 HTTP hatası.\n"
                'NEXT  "Konya\'daki 3.581 çağrı bizi iki ekonomik soruyla baş başa bıraktı: AI faturası ve tarayıcı paketi. Önce token:"',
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
