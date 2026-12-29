import 'package:ai_social_app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The default MockAiService waits 600ms, which `pumpAndSettle` alone does not
/// advance: it drains scheduled frames, not pending timers.
Future<void> settleAiRequest(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('app renders the feed by default', (WidgetTester tester) async {
    await tester.pumpWidget(const AiSocialApp());

    expect(find.text('Sunrise over Nairobi'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('bottom navigation switches between screens', (WidgetTester tester) async {
    await tester.pumpWidget(const AiSocialApp());

    await tester.tap(find.text('Photos'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.image_outlined), findsWidgets);

    await tester.tap(find.text('AI'));
    await tester.pumpAndSettle();
    expect(find.text('AI Tools'), findsWidgets);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('swiping the shell updates the selected destination', (WidgetTester tester) async {
    await tester.pumpWidget(const AiSocialApp());

    // `.first` is the shell's horizontal pager; the feed has a vertical one.
    await tester.fling(find.byType(PageView).first, const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();

    final NavigationBar bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 1);
  });

  testWidgets('photo grid keeps its scroll position across tab switches', (WidgetTester tester) async {
    await tester.pumpWidget(const AiSocialApp());
    await tester.tap(find.text('Photos'));
    await tester.pumpAndSettle();

    final Finder gridScrollable = find.descendant(
      of: find.byType(GridView),
      matching: find.byType(Scrollable),
    );

    await tester.drag(find.byType(GridView), const Offset(0, -200));
    await tester.pumpAndSettle();
    final double scrolled = tester.state<ScrollableState>(gridScrollable).position.pixels;
    expect(scrolled, greaterThan(0));

    await tester.tap(find.text('Feed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Photos'));
    await tester.pumpAndSettle();

    expect(tester.state<ScrollableState>(gridScrollable).position.pixels, scrolled);
  });

  testWidgets('photo tiles expose accessibility labels', (WidgetTester tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(const AiSocialApp());
    await tester.tap(find.text('Photos'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Photo 1'), findsOneWidget);

    // Must be disposed inside the test body: the framework verifies that no
    // SemanticsHandle is still active before tearDown callbacks run.
    handle.dispose();
  });

  testWidgets('AI screen shows a caption on success', (WidgetTester tester) async {
    await tester.pumpWidget(const AiSocialApp());

    await tester.tap(find.text('AI'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'a cat on a roof');
    await tester.tap(find.text('Generate caption'));
    await settleAiRequest(tester);

    // Match the generated caption only; the TextField also holds the prompt.
    expect(find.textContaining('Mock caption'), findsOneWidget);
  });

  testWidgets('AI screen surfaces an error for an empty prompt', (WidgetTester tester) async {
    await tester.pumpWidget(const AiSocialApp());

    await tester.tap(find.text('AI'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Generate caption'));
    await settleAiRequest(tester);

    expect(find.textContaining('Enter a prompt'), findsOneWidget);
  });
}
