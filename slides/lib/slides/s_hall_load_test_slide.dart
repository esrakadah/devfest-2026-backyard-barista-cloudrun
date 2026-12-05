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
            title: '20. Kural 4, kanıt: Konya canlı yük testi',
            speakerNotes: 'SAY\n'
                "- [1:10] Geçen ay Konya'da 850 kişiyle oynarken canlıda çok gerçek bir ağ tuzağıyla tanıştık: NAT tuzağı.\n"
                '- NAT şu demek: salondaki 850 farklı telefonun her biri farklı IP gibi görünse de, dış internete salonun tek bir ortak modeminden ve tek bir IP adresiyle çıkar.\n'
                '- Eğer hız sınırını geleneksel şekilde kullanıcı IP adresine göre koyarsanız, 850 kişi tek turnikede sıkışır ve bütün salon birbirini engeller.\n'
                '- [SOLA İŞARET ET] Biz bu yüzden nginx tarafında tüm salona ortak sabit bir hız kovası kurduk: saniyede 10 istek ve ani patlamalar için 20 esneklik.\n'
                '- Kovadan taşan istek hızlıca HTTP 429 alıyor, telefon bunu hata olarak göstermek yerine anında "Yerel JSON" yedeğine düşüp oyunu akıcı sürdürüyor.\n'
                '- [SAĞA İŞARET ET] Sağdaki canlı log sonucu: 3.581 çağrı, dakikada 341 zirve istek ve 0 sunucu hatası.\n'
                'NEXT  "Sistem kesintisiz ayakta kaldı. Peki bu 3.581 çağrının yapay zeka faturası neden korktuğumuz kadar yüksek gelmedi?"',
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
