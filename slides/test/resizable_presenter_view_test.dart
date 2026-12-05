import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/main.dart';
import 'package:backyard_barista_deck/plugins/presenter_menu_plugin.dart';
import 'package:backyard_barista_deck/plugins/resizable_presenter_view.dart';
import 'package:backyard_barista_deck/slides/slides.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/deck_fonts.dart';

final Uint8List _oneByOnePng = Uint8List.fromList(const <int>[
  137,
  80,
  78,
  71,
  13,
  10,
  26,
  10,
  0,
  0,
  0,
  13,
  73,
  72,
  68,
  82,
  0,
  0,
  0,
  1,
  0,
  0,
  0,
  1,
  8,
  6,
  0,
  0,
  0,
  31,
  21,
  196,
  137,
  0,
  0,
  0,
  11,
  73,
  68,
  65,
  84,
  120,
  156,
  99,
  96,
  0,
  2,
  0,
  0,
  5,
  0,
  1,
  122,
  94,
  171,
  63,
  0,
  0,
  0,
  0,
  73,
  69,
  78,
  68,
  174,
  66,
  96,
  130,
]);

Future<Uint8List> _fakePreviewRenderer(
  BuildContext context,
  FlutterDeck deck,
  Widget slide,
  int stepNumber,
  double scale,
) async =>
    _oneByOnePng;

void main() {
  setUpAll(loadDeckFonts);

  Future<FlutterDeck> pumpPresenterView(
    WidgetTester tester, {
    Size size = const Size(1280, 720),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const BackyardBaristaDeckApp(
        isPresenterView: true,
        slidePreviewRenderer: _fakePreviewRenderer,
      ),
    );
    await tester.pumpAndSettle();

    return tester.element(find.byKey(ResizablePresenterView.splitHandleKey)).flutterDeck;
  }

  double availableSplitHeight(WidgetTester tester) {
    final slideHeight = tester.getSize(find.byKey(ResizablePresenterView.slidePaneKey)).height;
    final notesHeight = tester.getSize(find.byKey(ResizablePresenterView.notesPaneKey)).height;
    return slideHeight + notesHeight;
  }

  group('ResizablePresenterView', () {
    testWidgets('dragging the split handle down enlarges slide preview and shrinks speaker notes', (tester) async {
      await pumpPresenterView(tester);

      final initialSlideHeight = tester.getSize(find.byKey(ResizablePresenterView.slidePaneKey)).height;
      final initialNotesHeight = tester.getSize(find.byKey(ResizablePresenterView.notesPaneKey)).height;

      await tester.drag(find.byKey(ResizablePresenterView.splitHandleKey), const Offset(0, 140));
      await tester.pumpAndSettle();

      final updatedSlideHeight = tester.getSize(find.byKey(ResizablePresenterView.slidePaneKey)).height;
      final updatedNotesHeight = tester.getSize(find.byKey(ResizablePresenterView.notesPaneKey)).height;

      expect(updatedSlideHeight, greaterThan(initialSlideHeight));
      expect(updatedNotesHeight, lessThan(initialNotesHeight));
      expect(tester.takeException(), isNull);
    });

    testWidgets('dragging the split handle up shrinks slide preview and enlarges speaker notes', (tester) async {
      await pumpPresenterView(tester);

      final initialSlideHeight = tester.getSize(find.byKey(ResizablePresenterView.slidePaneKey)).height;
      final initialNotesHeight = tester.getSize(find.byKey(ResizablePresenterView.notesPaneKey)).height;

      await tester.drag(find.byKey(ResizablePresenterView.splitHandleKey), const Offset(0, -140));
      await tester.pumpAndSettle();

      final updatedSlideHeight = tester.getSize(find.byKey(ResizablePresenterView.slidePaneKey)).height;
      final updatedNotesHeight = tester.getSize(find.byKey(ResizablePresenterView.notesPaneKey)).height;

      expect(updatedSlideHeight, lessThan(initialSlideHeight));
      expect(updatedNotesHeight, greaterThan(initialNotesHeight));
      expect(tester.takeException(), isNull);
    });

    for (final viewport in const [Size(1280, 720), Size(900, 600)]) {
      testWidgets('extreme drags clamp cleanly within [0.20, 0.80] with zero overflow at $viewport', (tester) async {
        await pumpPresenterView(tester, size: viewport);
        final totalAvailable = availableSplitHeight(tester);

        await tester.drag(find.byKey(ResizablePresenterView.splitHandleKey), const Offset(0, 2000));
        await tester.pumpAndSettle();
        final maxSlideHeight = tester.getSize(find.byKey(ResizablePresenterView.slidePaneKey)).height;
        expect(maxSlideHeight, closeTo(totalAvailable * ResizablePresenterView.maxSlidePaneFraction, 1.0));
        expect(tester.takeException(), isNull);

        await tester.drag(find.byKey(ResizablePresenterView.splitHandleKey), const Offset(0, -2000));
        await tester.pumpAndSettle();
        final minSlideHeight = tester.getSize(find.byKey(ResizablePresenterView.slidePaneKey)).height;
        expect(minSlideHeight, closeTo(totalAvailable * ResizablePresenterView.minSlidePaneFraction, 1.0));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('double-tapping the handle resets the split ratio to default 0.45', (tester) async {
      await pumpPresenterView(tester);
      final totalAvailable = availableSplitHeight(tester);

      await tester.drag(find.byKey(ResizablePresenterView.splitHandleKey), const Offset(0, 160));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(ResizablePresenterView.slidePaneKey)).height,
        greaterThan(totalAvailable * ResizablePresenterView.defaultSlidePaneFraction + 50),
      );

      final handleCenter = tester.getCenter(find.byKey(ResizablePresenterView.splitHandleKey));
      await tester.tapAt(handleCenter);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(handleCenter);
      await tester.pumpAndSettle();

      final resetSlideHeight = tester.getSize(find.byKey(ResizablePresenterView.slidePaneKey)).height;
      expect(resetSlideHeight, closeTo(totalAvailable * ResizablePresenterView.defaultSlidePaneFraction, 1.0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('changing slides updates speaker notes, resets scroll position, and preserves split ratio & font size',
        (
      tester,
    ) async {
      final deck = await pumpPresenterView(tester);

      // Shrink notes pane and increase font size so the first slide's notes become scrollable.
      await tester.drag(find.byKey(ResizablePresenterView.splitHandleKey), const Offset(0, 180));
      await tester.pumpAndSettle();
      final draggedSlideHeight = tester.getSize(find.byKey(ResizablePresenterView.slidePaneKey)).height;

      await tester.tap(find.byKey(ResizablePresenterView.notesFontIncreaseKey));
      await tester.tap(find.byKey(ResizablePresenterView.notesFontIncreaseKey));
      await tester.pumpAndSettle();
      expect(find.text('32'), findsOneWidget);

      final scrollView = tester.widget<SingleChildScrollView>(find.byKey(ResizablePresenterView.notesScrollViewKey));
      final scrollController = scrollView.controller!;
      expect(scrollController.position.maxScrollExtent, greaterThan(0));

      scrollController.jumpTo(scrollController.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(scrollController.offset, greaterThan(0));

      deck.next();
      await tester.pumpAndSettle();

      expect(deck.slideNumber, 2);
      expect(find.textContaining(deck.router.currentSlideConfiguration.speakerNotes), findsOneWidget);
      expect(scrollController.offset, 0.0);
      expect(tester.getSize(find.byKey(ResizablePresenterView.slidePaneKey)).height, closeTo(draggedSlideHeight, 0.1));
      expect(find.text('32'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('next slide toggle, notes font size clamping, and Stage Navigator dialog work', (tester) async {
      await pumpPresenterView(tester);

      expect(find.byKey(ResizablePresenterView.nextSlidePreviewKey), findsOneWidget);
      await tester.tap(find.byKey(ResizablePresenterView.nextSlideToggleKey));
      await tester.pumpAndSettle();
      expect(find.byKey(ResizablePresenterView.nextSlidePreviewKey), findsNothing);

      await tester.tap(find.byKey(ResizablePresenterView.nextSlideToggleKey));
      await tester.pumpAndSettle();
      expect(find.byKey(ResizablePresenterView.nextSlidePreviewKey), findsOneWidget);

      for (var step = 0; step < 5; step++) {
        await tester.tap(find.byKey(ResizablePresenterView.notesFontDecreaseKey));
      }
      await tester.pumpAndSettle();
      expect(find.text('${ResizablePresenterView.minNotesFontSize.round()}'), findsOneWidget);

      for (var step = 0; step < 12; step++) {
        await tester.tap(find.byKey(ResizablePresenterView.notesFontIncreaseKey));
      }
      await tester.pumpAndSettle();
      expect(find.text('${ResizablePresenterView.maxNotesFontSize.round()}'), findsOneWidget);

      await tester.tap(find.byKey(ResizablePresenterView.stageNavigatorButtonKey));
      await tester.pumpAndSettle();
      expect(find.byType(PresenterHelpDialog), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.byType(PresenterHelpDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });

    if (isTurkishDeck) {
      testWidgets('Turkish Presenter View keeps Slide 25 PageDown/ArrowRight stop guard and B backup toggle', (
        tester,
      ) async {
        final deck = await pumpPresenterView(tester);

        deck.goToSlide(mainSlides.length);
        await tester.pumpAndSettle();
        expect(deck.slideNumber, mainSlides.length);

        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pumpAndSettle();
        expect(deck.slideNumber, mainSlides.length);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(deck.slideNumber, mainSlides.length);

        await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
        await tester.pumpAndSettle();
        expect(deck.slideNumber, slideNumberForRoute('/demo-hiccup'));

        await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
        await tester.pumpAndSettle();
        expect(deck.slideNumber, mainSlides.length);

        await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
        await tester.pumpAndSettle();
        expect(deck.slideNumber, mainSlides.length - 1);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(deck.slideNumber, mainSlides.length - 2);
        expect(tester.takeException(), isNull);
      });
    } else {
      testWidgets('English Presenter View navigates forward and backward with PageDown/PageUp and arrows', (
        tester,
      ) async {
        final deck = await pumpPresenterView(tester);
        expect(deck.slideNumber, 1);

        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pumpAndSettle();
        expect(deck.slideNumber, 2);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(deck.slideNumber, 3);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(deck.slideNumber, 2);

        await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
        await tester.pumpAndSettle();
        expect(deck.slideNumber, 1);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('main deck paints deck background color behind slide transitions', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const BackyardBaristaDeckApp());
      await tester.pumpAndSettle();

      final backdrop = tester.widget<ColoredBox>(find.byKey(ResizablePresenterPlugin.deckTransitionBackdropKey));
      expect(backdrop.color, isKonyaTheme ? DeckColors.parchment : DeckColors.navy);
      expect(tester.takeException(), isNull);
    });
  });
}
