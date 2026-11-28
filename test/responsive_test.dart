import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_slu/src/dashboard.dart';
import 'package:flutter_application_slu/src/events.dart';
import 'package:flutter_application_slu/src/model.dart';
import 'package:flutter_application_slu/src/organization.dart';
import 'package:flutter_application_slu/src/profile.dart';
import 'package:flutter_application_slu/src/proposals.dart';
import 'package:flutter_application_slu/src/settings.dart';
import 'package:flutter_application_slu/src/style.dart';

void main() {
  final screens = <String, Widget Function(AppState)>{
    'Dashboard': (state) => Dashboard(state: state, go: (_) {}),
    'Events': (state) => EventsPage(state: state),
    'Organization': (state) => OrganizationPage(state: state),
    'Leaderboards': (_) => const LeaderboardsPage(),
    'Proposals': (state) => ProposalsPage(state: state),
    'Profile': (state) => ProfilePage(state: state),
    'Settings': (state) => SettingsPage(state: state),
  };
  for (final viewport in [(320.0, 1.4), (412.0, 1.0)]) {
    for (final screen in screens.entries) {
      testWidgets(
        '${screen.key} scrolls at ${viewport.$1}px and ${viewport.$2} text scale',
        (tester) async {
          await tester.binding.setSurfaceSize(Size(viewport.$1, 800));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          final state = AppState();
          addTearDown(state.dispose);
          final errors = <FlutterErrorDetails>[];
          final previousHandler = FlutterError.onError;
          FlutterError.onError = (details) {
            errors.add(details);
            previousHandler?.call(details);
          };
          addTearDown(() => FlutterError.onError = previousHandler);
          await tester.pumpWidget(
            MaterialApp(
              theme: appTheme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(viewport.$2)),
                child: child!,
              ),
              home: Scaffold(body: screen.value(state)),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            errors.isEmpty,
            isTrue,
            reason: errors.map((e) => e.toString()).take(3).join('\n'),
          );
          final scroll = find.byType(Scrollable).first;
          final position = tester.state<ScrollableState>(scroll).position;
          for (
            var step = 0;
            step < 30 && position.pixels < position.maxScrollExtent;
            step++
          ) {
            position.jumpTo(
              math.min(position.pixels + 450, position.maxScrollExtent),
            );
            await tester.pumpAndSettle();
            expect(
              errors.isEmpty,
              isTrue,
              reason: errors.map((e) => e.toString()).take(3).join('\n'),
            );
          }
          expect(position.pixels, position.maxScrollExtent);
        },
      );
    }
  }
}
