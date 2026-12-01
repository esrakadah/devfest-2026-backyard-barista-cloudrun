import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 3, rule slide: Zero-auth multiplayer anti-cheat enforced in Firestore Security Rules.
class ZeroAuthAnticheatSlide extends FlutterDeckSlideWidget {
  const ZeroAuthAnticheatSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/zero-auth-anticheat',
            title: '17. Kural 3: girişsiz anti-cheat',
            speakerNotes: 'SAY\n'
                '- Üçüncü kural sıfır girişli çok oyunculu güvenlik: konferansta Google ile giriş koysam katılım yarıya düşerdi.\n'
                "- Login yok ama tarayıcı DevTools'u açıp score: 99999 yazmaya kalkarsanız veritabanı sınırında 403 yersiniz.\n"
                '- Kurallar istemci saatine değil `request.time` sunucu saatine, sabit `startedAt` çıpasına ve fiziksel hız sınırına (`1 tur / 3 sn`) kilitli.\n'
                'NEXT  "İyi de tarayıcıya delete: false dedik; sahne öncesi tabloyu kim temizleyecek?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 3 / 5 · ZERO-AUTH GÜVENLİK',
          title: 'Login yok, ama DevTools ile 99.999 puan basılamaz',
          act: StoryAct.underTheHood,
          child: LessonCodeBody(
            left: LessonCodeCard(
              label: 'SUNUCU SAATİ VE ARTIŞ SINIRI',
              filePathLabel: 'firestore/firestore.rules',
              accentColor: DeckColors.googleYellow,
              lines: [
                CodeLine('request.resource.data.updatedAt == request.time'),
                CodeLine('request.resource.data.startedAt == resource.data.startedAt'),
                CodeLine('request.resource.data.score <= rounds * 100'),
                CodeLine('request.resource.data.score >= resource.data.score'),
                CodeLine.pointAt('request.resource.data.rounds == 1 // ilk kayıt kuralı'),
              ],
            ),
            right: LessonCodeCard(
              label: 'FİZİK HIZ SINIRI VE SİLME YASAĞI',
              filePathLabel: 'firestore/firestore.rules',
              accentColor: DeckColors.googleRed,
              lines: [
                CodeLine('elapsedSeconds() <= 200'),
                CodeLine.pointAt('rounds <= 1 + elapsedSeconds() / 3 // min 3 sn/tur'),
                CodeLine("hasOnly(['name','score','rounds','startedAt','updatedAt'])"),
                CodeLine('allow delete: if false;'),
                CodeLine('allow list: if request.query.limit <= 50;'),
              ],
            ),
            proof: ProofStrip(
              testName: 'firestore/firestore.rules · 59 satır, 0 istemci güveni',
              outcome: 'sahte skor ve hız hilesi DB sınırında 403',
            ),
            advanced:
                'konferans salonunda OAuth ekranı katılımı yarıya düşürür; kimlik yerine fiziksel hız ve sunucu saati kuralları koymak sıfır sürtünmeyle hileyi keser',
          ),
        );
      },
    );
  }
}
