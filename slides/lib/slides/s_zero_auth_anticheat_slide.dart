import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 3, rule slide: Zero-auth attack vectors colliding with the 59-line Firestore Security Rules wall.
class ZeroAuthAnticheatSlide extends FlutterDeckSlideWidget {
  const ZeroAuthAnticheatSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/zero-auth-anticheat',
            title: '17. Kural 3: girişsiz anti-cheat',
            speakerNotes: 'SAY\n'
                "- [1:20] [EL KALDIRT] Az önce oynarken içinizden DevTools'u açıp skoru 99.999 yapmayı geçirenler? [DURAKSA 2 sn]\n"
                '- Konferansta OAuth ekranı koysam katılım yarıya düşerdi. O yüzden giriş sormadık.\n'
                '- Ama tezgahta fizik kuralı var. Bir kahve en az 3 saniyede pişer.\n'
                '- 10 saniyede 50 kahve sattım diyen biri kasadan HTTP 403 ile döner.\n'
                '- [SAĞA İŞARET ET] 59 satırlık `firestore.rules` burada devreye girer. `request.time` sunucu saatini ve sabit `startedAt` çıpasını kontrol eder.\n'
                '- Hız sınırı `1 tur / 3 sn`, silme ise `allow delete: if false` ile tamamen kapalı.\n'
                '- Pazartesi kuralı: Giriş yoksa istemci saatine değil, sunucu zamanına ve fizik sınırına güven.\n'
                'NEXT  "İyi de tarayıcıya silme ve dondurma kapalıysa, ben sahne öncesi tabloyu nasıl sıfırladım?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 3 / 5 · ZERO-AUTH GÜVENLİK',
          title: 'Giriş yok, DevTools hilesine 403',
          act: StoryAct.underTheHood,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 6, child: ZeroAuthFirewallDiagram()),
                    SizedBox(width: 18),
                    Expanded(
                      flex: 4,
                      child: LessonCodeCard(
                        fontSize: 23,
                        label: 'FIRESTORE RULES',
                        filePathLabel: 'firestore.rules · 59 satır',
                        accentColor: DeckColors.googleYellow,
                        lines: [
                          CodeLine('updatedAt == request.time'),
                          CodeLine('startedAt == resource.data.startedAt'),
                          CodeLine('score <= rounds * 100 && score >= prev'),
                          CodeLine('elapsedSeconds() <= 200'),
                          CodeLine.pointAt('rounds <= 1 + elapsedSeconds() / 3'),
                          CodeLine('allow delete: if false;'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              ProofStrip(
                testName: 'firestore/firestore.rules · 59 satır',
                outcome: 'sahte skor DB sınırında 403',
              ),
            ],
          ),
        );
      },
    );
  }
}
