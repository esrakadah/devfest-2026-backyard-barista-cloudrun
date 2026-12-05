import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// The hall plays the live game right after the demo, with an urgent checklist, three tasks, and giant QR.
class HallPlaysSlide extends FlutterDeckSlideWidget {
  const HallPlaysSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/hall-plays',
            title: "6. QR'ı okut, 3 görevi dene",
            speakerNotes: 'SAY\n'
                '- [3:15] [ZAMANLAYICIYI BAŞLAT 3:00] Şimdi sıra sizde! Telefonların sesini kısın, sağdaki QR kodu okutun ve kendinize bir kullanıcı adı yazın.\n'
                '- [İlk 35 sn tararken anlat] İlk üçe güzel ödüllerimiz var: birinciye Dash, ikinciye Google Cloud gözlüğü, üçüncüye M beden Dart tişörtü. Bu arada sonraki slayttaki fotoğraflarda Dash sadece konu mankenliği yapıyor, Dash oyuncağı sadece birinciye gidiyor!\n'
                '- Oynarken üç şeye dikkat edin. Bir: ${isIzmirDeck ? "İzmir Bomba'ya" : "tatlıya"} tuz atmayı deneyin. İki: ekranın altındaki "Jüri:" rozetini aklınızda tutun.\n'
                "- Üç: hızlıysanız Servis Et'e bastıktan hemen sonra sonucu beklemeden Sıradaki Müşteri'ye basın, bakalım ne olacak. [Süre bitince Slayt 7]\n"
                'NEXT  "Bakalım canlı skor tablosunda kimler öne geçti."',
          ),
        );

  static const double _gap = 18;
  static const double _qrSize = 560;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'CANLI OYUN · 3 DAKİKA',
          title: "QR'ı okut, 3 görevi dene",
          act: StoryAct.tools,
          accentColor: DeckColors.googleGreen,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 11,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DeckReveal(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                        decoration: BoxDecoration(
                          color: DeckColors.googleYellow.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: DeckColors.googleYellow, width: 1.8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.volume_off_rounded, color: DeckColors.googleYellow, size: 28),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Sesi kıs · Kullanıcı adı yaz · Süre: 3 dk',
                                style: TextStyle(
                                  fontFamily: DeckFonts.sans,
                                  fontSize: 25,
                                  fontWeight: FontWeight.w700,
                                  color: DeckColors.googleYellow,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: _gap),
                    Expanded(
                      child: DeckReveal(
                        delay: const Duration(milliseconds: 100),
                        child: _TaskStripCard(
                          badge: 'GÖREV 1',
                          title: 'Tatlıya tuz at',
                          detail: isIzmirDeck ? 'Kahve + Bomba + Tuz -> Servis Et' : 'Kahve + Tatlı + Tuz -> Servis Et',
                          accentColor: DeckColors.googleYellow,
                          trailing: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox(
                              width: 88,
                              height: 88,
                              child: Transform.scale(
                                scale: 1.24,
                                alignment: const Alignment(0, -0.35),
                                child: Image.asset('assets/cafe/salt_shaker.png', fit: BoxFit.cover),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 180),
                        child: _TaskStripCard(
                          badge: 'GÖREV 2',
                          title: 'Jüri rozetini oku',
                          detail: 'Altındaki "Jüri:" rozetini sakla',
                          accentColor: DeckColors.googleBlue,
                          trailing: PillTag(label: 'Jüri: ???', icon: Icons.verified),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: DeckReveal(
                        delay: const Duration(milliseconds: 260),
                        child: _TaskStripCard(
                          badge: 'GÖREV 3',
                          title: 'Hızlı geçiş yarışı',
                          detail: 'Servis Et -> anında Sıradaki Müşteri',
                          accentColor: DeckColors.googleGreen,
                          trailing: Container(
                            width: 84,
                            height: 84,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: DeckColors.googleGreen.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: DeckColors.googleGreen.withValues(alpha: 0.55)),
                            ),
                            child: const Icon(Icons.touch_app_rounded, color: DeckColors.googleGreen, size: 42),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 32),
              const Expanded(
                flex: 9,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: DeckReveal(
                      delay: Duration(milliseconds: 160),
                      initialScale: 0.94,
                      child: QrCodeCard(
                        assetPath: isIzmirDeck
                            ? 'assets/images/backyard_barista_cloudrun_qr.png'
                            : 'assets/images/backyard_barista_konya_qr.png',
                        caption: isIzmirDeck ? 'Canlı kafeyi oyna' : 'Konya kafesini oyna',
                        url: isIzmirDeck ? 'backyard-barista-389486729482\n.europe-west3.run.app' : '',
                        size: _qrSize,
                        accentColor: DeckColors.googleGreen,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TaskStripCard extends StatelessWidget {
  const _TaskStripCard({
    required this.badge,
    required this.title,
    required this.detail,
    required this.accentColor,
    required this.trailing,
  });

  final String badge;
  final String title;
  final String detail;
  final Color accentColor;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DeckColors.outline, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DeckBadge(label: badge, color: accentColor),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: DeckFonts.cardDisplay,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: DeckColors.offWhite,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: 26,
                    color: DeckColors.offWhite,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          trailing,
        ],
      ),
    );
  }
}
