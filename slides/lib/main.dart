import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/plugins/presenter_menu_plugin.dart';
import 'package:backyard_barista_deck/plugins/resizable_presenter_view.dart';
import 'package:backyard_barista_deck/slides/slides.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_backdrop.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:backyard_barista_deck/widgets/demo_hiccup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:flutter_deck_web_client/flutter_deck_web_client.dart';

void main() {
  ErrorWidget.builder = (details) {
    debugPrint('Deck ErrorWidget: ${details.exceptionAsString()}');
    return const DemoHiccupScreen(
      ground: true,
      message: isTurkishDeck
          ? 'Slayt yüklenemedi. Yedek PDF hazır.'
          : 'Slide failed to render. Offline PDF backup is ready.',
    );
  };
  runApp(const BackyardBaristaDeckApp());
}

/// Syncs the slides with the presenter view window, where the speaker notes show.
final _presenterClient = FlutterDeckWebClient();

class BackyardBaristaDeckApp extends StatelessWidget {
  const BackyardBaristaDeckApp({super.key, this.isPresenterView, this.slidePreviewRenderer});

  final bool? isPresenterView;
  final SlidePreviewRenderer? slidePreviewRenderer;

  @override
  Widget build(BuildContext context) {
    return FlutterDeckApp(
      client: _presenterClient,
      isPresenterView: isPresenterView,
      configuration: FlutterDeckConfiguration(
        slideSize: DeckCanvas.slideSize,
        transition: const FlutterDeckTransition.custom(transitionBuilder: DeckSlideTransitionBuilder()),
        progressIndicator: PresentationTheme.progressIndicator,
        background: const FlutterDeckBackgroundConfiguration(
          light: FlutterDeckBackground.custom(child: DeckBackdrop()),
          dark: FlutterDeckBackground.custom(child: DeckBackdrop()),
        ),
        footer: const FlutterDeckFooterConfiguration(showSlideNumbers: true, showSocialHandle: true),
        // Presentation clickers (e.g. Baseus) send PageDown and PageUp rather than arrow keys.
        // In the Turkish deck, PresenterMenuPlugin owns nextSlide + B across both main and Presenter View,
        // so PageDown stops cleanly on Slide 25 and tap gestures cannot spill into /demo-hiccup.
        controls: const FlutterDeckControlsConfiguration(
          gestures: isTurkishDeck ? FlutterDeckGesturesConfiguration.disabled() : FlutterDeckGesturesConfiguration(),
          shortcuts: FlutterDeckShortcutsConfiguration(
            nextSlide: isTurkishDeck
                ? <ShortcutActivator>{}
                : {SingleActivator(LogicalKeyboardKey.arrowRight), SingleActivator(LogicalKeyboardKey.pageDown)},
            previousSlide: {SingleActivator(LogicalKeyboardKey.arrowLeft), SingleActivator(LogicalKeyboardKey.pageUp)},
          ),
        ),
      ),
      themeMode: ThemeMode.dark,
      lightTheme: PresentationTheme.lightTheme,
      darkTheme: PresentationTheme.darkTheme,
      speakerInfo: const FlutterDeckSpeakerInfo(
        name: 'Esra Kadah',
        description: 'Google Developer Expert, Flutter & Dart · Tech Lead, Senior Flutter & AI Engineer',
        socialHandle: '@esratech',
        imagePath: 'assets/images/esra.png',
      ),
      plugins: [
        ResizablePresenterPlugin(slidePreviewRenderer: slidePreviewRenderer),
        PresenterMenuPlugin(),
      ],
      slides: deckSlides,
    );
  }
}
