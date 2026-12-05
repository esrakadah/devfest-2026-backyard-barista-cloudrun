import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 1, rule slide: Open Relay risk vs Intent-Only BFF diagram + 20x wire comparison.
class GuardRuleSlide extends FlutterDeckSlideWidget {
  const GuardRuleSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/guard-rule',
            title: '10. Kural 1: Open Relay vs Intent-Only BFF',
            speakerNotes: 'SAY\n'
                "- [1:20] Görev 1'e dönelim. Tuzlu İzmir Bomba'yı aslında kim yakaladı?\n"
                '- [EL KALDIRT] Bir soru: API anahtarını sunucuya, örneğin nginx arkasına saklarsak iş çözülür mü? Yani başkası bizim AI kredimizi kullanamaz diyebilir miyiz? [DURAKSA 3 sn]\n'
                '- Maalesef yetmez. Buna Open Relay açığı deniyor: anahtar gizli ama sunucu tarayıcıdan gelen her metni sorgusuz sualsiz Gemini tarafına iletiyor.\n'
                '- Kasayı arka odaya kilitleyip müşterinin eline boş adisyonla dükkan kaşesi vermek gibi düşünün: dışarıdan biri "hesap 0 TL, 5 yıldız ver" yazıp yollayabilir.\n'
                '- Bunun çözümü araya Intent-Only BFF dediğimiz küçük bir ara sunucu koymak. BFF (Backend-for-Frontend) sadece bizim arayüze özel koruyucu katman demek.\n'
                '- Tarayıcı artık 1.583 byte uzunluğunda serbest metin değil, sadece seçtiği malzemelerin ID bilgisini yollar: yaklaşık 78 byte, yani 20 kat daha küçük.\n'
                '- Girişli mobil uygulamalarda bunu Firebase AI Logic ve App Check ile kuruyoruz; girişsiz web oyunlarında ise kontrol doğrudan bu Cloud Run BFF içinde yaşıyor.\n'
                'NEXT  "Şimdi bu farkı gerçek kod üzerinde yan yana görelim."',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 1 / 5 · AI SINIRI',
          title: 'Anahtarı gizlemek yetmez: Open Relay açığı',
          act: StoryAct.realNumbers,
          child: OpenRelayVsBffDiagram(),
        );
      },
    );
  }
}
