import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/plugins/presenter_menu_plugin.dart';
import 'package:backyard_barista_deck/slides/slides.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_backdrop.dart';
import 'package:backyard_barista_deck/widgets/demo_hiccup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:flutter_deck_web_client/flutter_deck_web_client.dart';

void main() {
  ErrorWidget.builder = (details) {
    return DemoHiccupScreen(
      ground: true,
      message: isTurkishDeck
          ? 'Sayfayı yenile ya da --dart-define=OFFLINE_MODE=true ile çalıştır.\n${details.exceptionAsString()}'
          : 'Reload or run with --dart-define=OFFLINE_MODE=true.\n${details.exceptionAsString()}',
    );
  };
  runApp(const BackyardBaristaDeckApp());
}

/// Syncs the slides with the presenter view window, where the speaker notes show.
final _presenterClient = FlutterDeckWebClient();

class BackyardBaristaDeckApp extends StatelessWidget {
  const BackyardBaristaDeckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FlutterDeckApp(
      client: _presenterClient,
      configuration: FlutterDeckConfiguration(
        slideSize: DeckCanvas.slideSize,
        transition: const FlutterDeckTransition.fade(),
        progressIndicator: PresentationTheme.progressIndicator,
        background: const FlutterDeckBackgroundConfiguration(
          light: FlutterDeckBackground.custom(child: DeckBackdrop()),
          dark: FlutterDeckBackground.custom(child: DeckBackdrop()),
        ),
        footer: const FlutterDeckFooterConfiguration(showSlideNumbers: true, showSocialHandle: true),
        // Presentation clickers (e.g. Baseus) send PageDown and PageUp rather than arrow keys.
        controls: const FlutterDeckControlsConfiguration(
          shortcuts: FlutterDeckShortcutsConfiguration(
            nextSlide: {SingleActivator(LogicalKeyboardKey.arrowRight), SingleActivator(LogicalKeyboardKey.pageDown)},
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
        socialHandle: '@esrakadah',
        imagePath: 'assets/images/esra.png',
      ),
      plugins: [PresenterMenuPlugin()],
      slides: deckSlides,
    );
  }
}
