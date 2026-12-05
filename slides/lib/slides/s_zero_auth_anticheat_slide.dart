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
            title: '16. Kural 3: girişsiz anti-cheat',
            speakerNotes: 'SAY\n'
                "- [1:20] [EL KALDIRT] Aramızda az önce oynarken tarayıcıdan DevTools'u açıp \"şuradan kendime 99.999 puan yazsam\" diye düşünen oldu mu? [DURAKSA 2 sn]\n"
                '- Sahne oyununda giriş ve şifre ekranı koyarsam katılım yarıya düşer. Buna zero-auth diyoruz: kimseyi giriş ekranında bekletmiyoruz.\n'
                '- Ama giriş sormuyoruz diye kuralsız değiliz. Tezgahta basit bir fizik kuralı var: bir kahvenin hazırlanıp servis edilmesi en az 3 saniye sürer.\n'
                '- Biri bana 10 saniyede 50 kahve sattım diyorsa veritabanı kapısında HTTP 403 yer, yani "buna yetkin yok" cevabıyla reddedilir.\n'
                '- [SAĞA İŞARET ET] Sağdaki 59 satırlık `firestore.rules` bunu doğrudan veritabanı sınırında tutuyor. İstemcinin saatine değil `request.time` ile sunucu saatine ve değişmeyen `startedAt` zamanına bakıyor.\n'
                '- Saniyede bir turu aşan hıza izin yok, `allow delete: if false` ile tarayıcıdan kayıt silmek de tamamen kapalı.\n'
                'NEXT  "İyi de tarayıcıya silme tamamen kapalıysa, ben sahne öncesi skor tablosunu nasıl sıfırladım?"',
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
