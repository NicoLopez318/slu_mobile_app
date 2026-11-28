import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_slu/src/events.dart';
import 'package:flutter_application_slu/src/model.dart';
import 'package:flutter_application_slu/src/style.dart';

void main() {
  testWidgets('Event registration is direct and reflected in the event', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(412, 917));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: Scaffold(body: EventsPage(state: state)),
      ),
    );
    final details = find.byKey(const ValueKey('details-Leadership Seminar'));
    final pageScroll = find
        .descendant(
          of: find.byKey(const ValueKey('events-list')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      details.hitTestable(),
      300,
      scrollable: pageScroll,
    );
    await tester.pumpAndSettle();
    expect(details.hitTestable(), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Register now'), findsNothing);
    final nextEvent = find.byKey(
      const ValueKey('event-section-Student Organization Fair'),
    );
    final originalGap =
        tester.getTopLeft(nextEvent).dy - tester.getTopLeft(details).dy;
    await tester.tap(details.hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('About this event'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    final inlineDetails = find.byKey(
      const ValueKey('inline-details-Leadership Seminar'),
    );
    expect(
      tester.getTopLeft(inlineDetails).dy,
      greaterThan(
        tester
            .getBottomLeft(
              find.byKey(const ValueKey('event-card-Leadership Seminar')),
            )
            .dy,
      ),
    );
    expect(
      tester.getTopLeft(nextEvent).dy - tester.getTopLeft(details).dy,
      greaterThan(originalGap),
    );
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Register now'),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Register now').hitTestable(),
    );
    await tester.pumpAndSettle();
    expect(state.events[1].registered, isTrue);
    expect(
      find.widgetWithText(FilledButton, 'Registered').hitTestable(),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byTooltip('Close event details'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close event details'));
    await tester.pumpAndSettle();
    expect(find.text('About this event'), findsNothing);
  });

  testWidgets('Inline details fit a narrow screen with larger text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.4)),
          child: child!,
        ),
        home: Scaffold(body: EventsPage(state: state)),
      ),
    );
    final scroll = find
        .descendant(
          of: find.byKey(const ValueKey('events-list')),
          matching: find.byType(Scrollable),
        )
        .first;
    for (final title in ['Leadership Seminar', 'Student Organization Fair']) {
      final details = find.byKey(ValueKey('details-$title'));
      await tester.scrollUntilVisible(
        details.hitTestable(),
        250,
        scrollable: scroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(details);
      await tester.pumpAndSettle();
      expect(find.text('About this event'), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      final register = find.widgetWithText(FilledButton, 'Register now');
      await tester.ensureVisible(register);
      await tester.pumpAndSettle();
      expect(register.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    expect(
      find.byKey(const ValueKey('inline-details-Leadership Seminar')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('inline-details-Student Organization Fair')),
      findsOneWidget,
    );
  });

  testWidgets('Attendance cannot submit without both photos and reflection', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(412, 917));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: AttendanceCard(event: state.events.first, state: state),
          ),
        ),
      ),
    );
    final submit = find.widgetWithText(FilledButton, 'Submit');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    expect(state.events.first.submitted, isFalse);
    expect(
      find.text(
        'Add both attendance photos and your reflection before submitting.',
      ),
      findsOneWidget,
    );
  });
}
