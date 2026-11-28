import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_slu/main.dart';
import 'package:flutter_application_slu/src/shell.dart';
import 'package:flutter_application_slu/src/style.dart';
import 'package:flutter_application_slu/src/model.dart';
import 'package:flutter_application_slu/src/profile.dart';
import 'package:flutter_application_slu/src/proposals.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final poppins = FontLoader('Poppins');
    for (final face in ['Regular']) {
      poppins.addFont(rootBundle.load('assets/fonts/Poppins-$face.ttf'));
    }
    await poppins.load();
    final roboto = FontLoader('Roboto');
    for (final face in ['regular']) {
      final bytes = await File(
        'C:/src/flutter_windows_3.47.2-stable/flutter/bin/cache/artifacts/material_fonts/roboto-$face.ttf',
      ).readAsBytes();
      roboto.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await roboto.load();
    final icons = FontLoader('MaterialIcons');
    icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  testWidgets('Render reference comparison screens', (tester) async {
    Future<void> resize(Size? size) async {
      if (size != null) {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
      }
      await tester.binding.setSurfaceSize(size);
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await resize(const Size(412, 917));
    addTearDown(() => resize(null));
    final boundaryKey = GlobalKey();
    Future<void> capture(String name, {bool fullPage = false}) async {
      await tester.pumpAndSettle();
      final width = tester.binding.renderViews.first.size.width;
      if (fullPage && find.byType(Scrollable).evaluate().isNotEmpty) {
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .jumpTo(0);
        for (var pass = 0; pass < 3; pass++) {
          final scroll = tester
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position;
          if (scroll.maxScrollExtent < 1) break;
          final current = tester.binding.renderViews.first.size.height;
          await resize(
            Size(width, (current + scroll.maxScrollExtent).ceilToDouble()),
          );
          await tester.pumpAndSettle();
        }
        final viewport = tester.renderObject<RenderViewport>(
          find.byType(Viewport).first,
        );
        final current = tester.binding.renderViews.first.size.height;
        final height =
            viewport.firstChild!.geometry!.scrollExtent +
            current -
            viewport.size.height;
        await resize(Size(width, height.ceilToDouble()));
        await tester.pumpAndSettle();
      }
      final context = tester.element(find.byType(MaterialApp).first);
      await tester.runAsync(() async {
        for (final file in Directory(
          'assets/ui',
        ).listSync().whereType<File>()) {
          await precacheImage(
            AssetImage(file.path.replaceAll('\\', '/')),
            context,
          );
          if (file.path.endsWith('-transparent.png')) {
            await precacheImage(
              ResizeImage(
                AssetImage(file.path.replaceAll('\\', '/')),
                width: 384,
              ),
              context,
            );
          }
        }
      });
      await tester.pumpAndSettle();
      final boundary =
          boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final folder = Directory(
          'C:/Users/Franco/Documents/Codex/2026-10-16/can/outputs/ui-previews',
        );
        await folder.create(recursive: true);
        await File('${folder.path}/$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    await tester.pumpWidget(
      RepaintBoundary(key: boundaryKey, child: const MyApp()),
    );
    await capture('login');
    await tester.ensureVisible(find.text('Sign up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    final authScroll = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    authScroll.jumpTo(0);
    await capture('signup');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: appTheme,
          home: const AppShell(),
        ),
      ),
    );
    await capture('dashboard', fullPage: true);
    for (final item in [
      ('Events & Activities', 'events'),
      ('Organization', 'organization'),
      ('Leaderboards', 'leaderboards'),
      ('Organization Activity Proposal', 'proposals'),
      ('Profile', 'profile'),
      ('Settings', 'settings'),
    ]) {
      await resize(const Size(412, 917));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Open navigation'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, item.$1));
      await tester.pumpAndSettle();
      await capture(item.$2, fullPage: true);
      if (item.$2 == 'leaderboards') {
        await tester.tap(find.text('Organizations'));
        await tester.pumpAndSettle();
        await capture('organization-leaderboard', fullPage: true);
      }
      if (item.$2 == 'events') {
        await resize(const Size(412, 917));
        await tester.pumpAndSettle();
        final details = find.byKey(
          const ValueKey('details-Leadership Seminar'),
        );
        await tester.scrollUntilVisible(
          details.hitTestable(),
          250,
          scrollable: find
              .descendant(
                of: find.byKey(const ValueKey('events-list')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        await tester.tap(details);
        await tester.pumpAndSettle();
        await capture('event-details', fullPage: true);
        await tester.tap(find.byTooltip('Close event details'));
        await tester.pumpAndSettle();
      }
      if (item.$2 == 'organization') {
        await tester.tap(find.text('Members'));
        await tester.pumpAndSettle();
        await capture('members', fullPage: true);
      }
    }
    await resize(const Size(412, 917));
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    await capture('navigation');
    final state = AppState();
    addTearDown(state.dispose);
    for (final page in <(String, Widget)>[
      ('submit-achievement', AchievementEditor(state: state)),
      ('achievement-archive', AchievementArchives(state: state)),
    ]) {
      await resize(const Size(361, 820));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: appTheme,
            home: page.$2,
          ),
        ),
      );
      await capture(page.$1, fullPage: true);
    }
    for (final pre in [true, false]) {
      await resize(const Size(358, 1280));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: appTheme,
          home: Scaffold(
            body: RepaintBoundary(
              key: boundaryKey,
              child: DocumentSheet(proposal: Proposal(), pre: pre),
            ),
          ),
        ),
      );
      await capture(pre ? 'pre-activity' : 'post-activity');
    }
  });
}
