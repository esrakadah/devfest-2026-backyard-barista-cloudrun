import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:flutter_deck_web_client/flutter_deck_web_client.dart';
import 'package:flutter_test/flutter_test.dart';

String _formatTurkishDot(int value) {
  final raw = value.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < raw.length; index++) {
    final remaining = raw.length - index;
    if (index > 0 && remaining % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(raw[index]);
  }
  return buffer.toString();
}

void main() {
  group('DeckMotion test-binding and reduced-motion gates', () {
    testWidgets('isRunningInTest is true and ambientEnabled is false inside flutter_test', (tester) async {
      late bool shouldAnimate;
      late bool ambientEnabled;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              shouldAnimate = DeckMotion.shouldAnimate(context);
              ambientEnabled = DeckMotion.ambientEnabled(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(DeckMotion.isRunningInTest, isTrue);
      expect(shouldAnimate, isTrue);
      expect(ambientEnabled, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('every DeckMotion widget settles cleanly with zero pending timers under pumpAndSettle', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 900,
              height: 600,
              child: Stack(
                children: [
                  Column(
                    children: [
                      const DeckReveal(
                        delay: Duration(milliseconds: 120),
                        initialScale: DeckMotion.scaleEnter,
                        child: Text('revealed'),
                      ),
                      DeckProgressSweep(
                        ratio: 0.75,
                        builder: (context, animatedRatio) => Text('sweep:${animatedRatio.toStringAsFixed(2)}'),
                      ),
                      const AnimatedMetricCounter(
                        target: 3581,
                        format: _formatTurkishDot,
                        style: TextStyle(fontSize: 32),
                      ),
                      const DeckPlayfulWiggle(child: Text('wiggled')),
                      const DeckPulseHalo(
                        color: Colors.amber,
                        child: Text('pulsing'),
                      ),
                      const DeckFlowConnector(color: Colors.lightBlue, label: 'loopback'),
                    ],
                  ),
                  const Positioned.fill(
                    child: DeckCelebrationBurst(trigger: true),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('revealed'), findsOneWidget);
      expect(find.text('sweep:0.75'), findsOneWidget);
      expect(find.text('3.581'), findsOneWidget);
      expect(find.text('wiggled'), findsOneWidget);
      expect(find.text('pulsing'), findsOneWidget);
      expect(find.text('loopback'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AnimatedMetricCounter jumps to exact formatted target immediately when disableAnimations is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: AnimatedMetricCounter(
                target: 3581,
                format: _formatTurkishDot,
                style: TextStyle(fontSize: 32),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('3.581'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('DeckSlideTransitionBuilder renders cleanly both with animations enabled and disabled', (
      tester,
    ) async {
      const builder = DeckSlideTransitionBuilder();
      const animation = AlwaysStoppedAnimation<double>(1);
      const secondary = AlwaysStoppedAnimation<double>(0);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => builder.build(
              context,
              animation,
              secondary,
              const Text('slide-normal'),
            ),
          ),
        ),
      );
      expect(find.text('slide-normal'), findsOneWidget);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Builder(
              builder: (context) => builder.build(
                context,
                animation,
                secondary,
                const Text('slide-reduced'),
              ),
            ),
          ),
        ),
      );
      expect(find.text('slide-reduced'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shouldAnimate is false and DeckReveal renders fully visible on frame 1 in Presenter View', (
      tester,
    ) async {
      late bool shouldAnimate;

      await tester.pumpWidget(
        FlutterDeckApp(
          client: FlutterDeckWebClient(),
          isPresenterView: true,
          plugins: [
            _ProbeWrapPlugin(
              child: Builder(
                builder: (context) {
                  shouldAnimate = DeckMotion.shouldAnimate(context);
                  return const DeckReveal(
                    delay: Duration(milliseconds: 500),
                    child: Text('presenter-instant-reveal'),
                  );
                },
              ),
            ),
          ],
          slides: const [SizedBox.shrink()],
        ),
      );
      await tester.pump();

      expect(shouldAnimate, isFalse);
      final opacityWidget = tester.widget<Opacity>(
        find.ancestor(
          of: find.text('presenter-instant-reveal'),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacityWidget.opacity, 1.0);
      expect(tester.takeException(), isNull);
    });
  });
}

class _ProbeWrapPlugin extends FlutterDeckPlugin {
  const _ProbeWrapPlugin({required this.child});

  final Widget child;

  @override
  Widget wrap(BuildContext context, Widget child) => MaterialApp(home: Scaffold(body: this.child));
}
