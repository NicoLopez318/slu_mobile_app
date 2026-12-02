import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_slu/main.dart';
import 'package:flutter_application_slu/src/auth.dart';
import 'package:flutter_application_slu/src/model.dart';
import 'package:flutter_application_slu/src/proposals.dart';
import 'package:flutter_application_slu/src/profile.dart';
import 'package:flutter_application_slu/src/shell.dart';

void main() {
  for (final width in [320.0, 360.0]) {
    testWidgets('Profile cards fit width $width with larger text', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final state = AppState();
      state.achievements.add(Achievement(
        'Mentor Badge',
        'Mentored new members.',
        'Campus',
        'Mentorship Award',
        DateTime(2026, 3, 10),
        status: 'Approved',
        artwork: 'badge-mentor',
      ));
      addTearDown(state.dispose);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.4)),
            child: child!,
          ),
          home: Scaffold(body: ProfilePage(state: state)),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Profile stats');
      final profileScroll = find
          .descendant(
            of: find.byType(ProfilePage),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Mentor Badge').hitTestable(),
        300,
        scrollable: profileScroll,
      );
      await tester.pumpAndSettle();
      expect(find.text('Mentor Badge').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Profile badges');
    });
  }

  for (final width in [320.0, 360.0, 412.0]) {
    testWidgets('Auth screens fit width $width with larger text', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width, 917));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.4)),
            child: child!,
          ),
          home: const AuthScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Login at width $width');
      await tester.ensureVisible(find.text('Sign up'));
      await tester.tap(find.text('Sign up'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Sign-up at width $width');
    });
  }

  testWidgets('Login rejects missing credentials', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 917));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());
    final button = find.widgetWithText(FilledButton, 'Log in');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
  });

  testWidgets('Sign-up requires matching passwords', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MyApp());
    await tester.ensureVisible(find.text('Sign up'));
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('Email')),
      'student@example.com',
    );
    await tester.enterText(find.byKey(const ValueKey('Username')), 'student');
    await tester.enterText(
      find.byKey(const ValueKey('Password')),
      'password123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('Confirm password')),
      'different123',
    );
    final button = find.widgetWithText(FilledButton, 'Create Account');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  test('Proposal requires both document sets; budget is optional', () {
    final proposal = Proposal();
    expect(proposal.missingDocuments.length, 13);
    for (final name in preDocuments.where(
      (name) => name != 'Budget Proposal',
    )) {
      proposal.attachments['pre:$name'] = const Attachment(
        name: 'proof.pdf',
        path: 'test-proof.pdf',
      );
    }
    expect(proposal.missingDocuments.length, 7);
    for (final name in postDocuments) {
      proposal.attachments['post:$name'] = const Attachment(
        name: 'proof.pdf',
        path: 'test-proof.pdf',
      );
    }
    expect(proposal.missingDocuments, isEmpty);
    proposal.attachments.remove('post:Financial Report');
    expect(proposal.missingDocuments, ['Post: Financial Report']);
  });

  test(
    'Only assigned moderators can propose; only president manages members',
    () {
      final state = AppState();
      addTearDown(state.dispose);
      state.previewRole = 'Member';
      expect(state.canPropose, isFalse);
      expect(state.president, isFalse);
      state.previewRole = 'Officer';
      expect(state.canPropose, isFalse);
      state.previewRole = 'Moderator';
      expect(state.canPropose, isTrue);
      expect(state.president, isFalse);
      state.previewRole = 'President';
      state.members.add(Member('Alice', 'Member', moderator: false));
      state.members.first.moderator = false;
      expect(state.president, isTrue);
      expect(state.canPropose, isFalse);
    },
  );

  testWidgets('Member cannot access the activity proposal list', (
    tester,
  ) async {
    final state = AppState()..previewRole = 'Member';
    addTearDown(state.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ProposalsPage(state: state)),
      ),
    );
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.text('Propose Activity'), findsNothing);
  });

  testWidgets('All navigation destinations render on a narrow phone', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(home: const AppShell()),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Dashboard');
    for (final label in [
      'Events & Activities',
      'Organization',
      'Leaderboards',
      'Organization Activity Proposal',
      'Profile',
      'Settings',
    ]) {
      await tester.tap(find.byTooltip('Open navigation'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: label);
    }
  });
}
