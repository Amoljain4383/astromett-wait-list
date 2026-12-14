import 'dart:async';

import 'package:astromett/app.dart';
import 'package:astromett/core/errors/waitlist_exception.dart';
import 'package:astromett/features/waitlist/models/waitlist_registration.dart';
import 'package:astromett/features/waitlist/repositories/mock_waitlist_repository.dart';
import 'package:astromett/features/waitlist/repositories/supabase_waitlist_repository.dart';
import 'package:astromett/features/waitlist/services/waitlist_service.dart';
import 'package:astromett/features/waitlist/validators/waitlist_validator.dart';
import 'package:astromett/features/waitlist/widgets/waitlist_form_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('WaitlistValidator unit tests', () {
    test('rejects empty full name', () {
      final result = WaitlistValidator.validate(
        fullName: '   ',
        email: 'aria@example.com',
        phoneRaw: '9876543210',
        ageRaw: '24',
      );
      expect(result.isValid, isFalse);
      expect(result.fullNameInvalid, isTrue);
      expect(result.errorMessage, 'Please enter your full name.');
    });

    test('rejects invalid email format', () {
      final result = WaitlistValidator.validate(
        fullName: 'Aria Sharma',
        email: 'invalid-email',
        phoneRaw: '9876543210',
        ageRaw: '24',
      );
      expect(result.isValid, isFalse);
      expect(result.emailInvalid, isTrue);
      expect(result.errorMessage, 'Please enter a valid email address.');
    });

    test('rejects phone number outside 7-15 digits', () {
      final shortPhone = WaitlistValidator.validate(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        phoneRaw: '12345',
        ageRaw: '24',
      );
      expect(shortPhone.isValid, isFalse);
      expect(shortPhone.phoneInvalid, isTrue);
      expect(shortPhone.errorMessage, 'Please enter a valid phone number.');

      final longPhone = WaitlistValidator.validate(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        phoneRaw: '1234567890123456',
        ageRaw: '24',
      );
      expect(longPhone.isValid, isFalse);
      expect(longPhone.phoneInvalid, isTrue);
    });

    test('rejects age under 18 or over 100', () {
      final underage = WaitlistValidator.validate(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        phoneRaw: '98765 43210',
        ageRaw: '17',
      );
      expect(underage.isValid, isFalse);
      expect(underage.ageInvalid, isTrue);
      expect(
        underage.errorMessage,
        'Please enter a valid age (18 or older).',
      );

      final overage = WaitlistValidator.validate(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        phoneRaw: '98765 43210',
        ageRaw: '101',
      );
      expect(overage.isValid, isFalse);
      expect(overage.ageInvalid, isTrue);
    });

    test('accepts valid inputs', () {
      final result = WaitlistValidator.validate(
        fullName: 'Aria Sharma',
        email: 'aria@example.com',
        phoneRaw: '98765 43210',
        ageRaw: '25',
      );
      expect(result.isValid, isTrue);
      expect(result.errorMessage, isNull);
    });
  });

  group('Astromett UI & Responsive Widget Tests', () {
    Future<void> pumpAtSize(
      WidgetTester tester,
      Size size, {
      WaitlistService? waitlistService,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(AstromettApp(waitlistService: waitlistService));
      await tester.pumpAndSettle();
    }

    testWidgets('renders all Home page sections on desktop (1440x900)', (
      tester,
    ) async {
      await pumpAtSize(tester, const Size(1440, 900));

      expect(find.text('ASTROMETT'), findsWidgets);
      expect(
        find.text('Your Stars. Your Connection. Your Story.'),
        findsOneWidget,
      );
      expect(find.text('Join the Waitlist'), findsNWidgets(3));
      expect(find.text('Join Waitlist'), findsOneWidget);
      expect(
        find.text('Simple by design. Guided by alignment.'),
        findsOneWidget,
      );
      expect(find.text('Create Your Profile'), findsOneWidget);
      expect(find.text('Discover Compatibility'), findsOneWidget);
      expect(find.text('Connect Meaningfully'), findsOneWidget);
      expect(find.text('Real Astrologer Guidance'), findsOneWidget);
      expect(find.text('Astrological Products'), findsOneWidget);
      expect(find.text('Your Stars Have More to Tell.'), findsOneWidget);
      expect(find.text('Your cosmic connection starts here.'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Terms & Conditions'), findsOneWidget);
      expect(
        find.text(
          'Mock Mode (Phase 2): Validated and handled by MockWaitlistRepository (no database connected).',
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders cleanly on mobile (375x812) and small mobile (320x700)',
        (tester) async {
      await pumpAtSize(tester, const Size(375, 812));
      expect(
        find.text('Your Stars. Your Connection. Your Story.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await pumpAtSize(tester, const Size(320, 700));
      expect(
        find.text('Your Stars. Your Connection. Your Story.'),
        findsOneWidget,
      );
    });

    testWidgets('renders cleanly on tablet (768x1024)', (tester) async {
      await pumpAtSize(tester, const Size(768, 1024));
      expect(find.text('How It Works'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('navigates to Privacy Policy and Terms & Conditions', (
      tester,
    ) async {
      await pumpAtSize(tester, const Size(1440, 900));

      final privacyLink = find.text('Privacy Policy');
      await tester.ensureVisible(privacyLink);
      await tester.tap(privacyLink);
      await tester.pumpAndSettle();

      expect(find.text('1. Introduction'), findsOneWidget);
      expect(
        find.textContaining('Optional feature preference:', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('11. Contact Information'), findsOneWidget);

      final termsLink = find.text('Terms & Conditions');
      await tester.ensureVisible(termsLink);
      await tester.tap(termsLink);
      await tester.pumpAndSettle();

      expect(find.text('1. Acceptance of Terms'), findsOneWidget);
      expect(find.text('15. Contact Information'), findsOneWidget);

      // Navigate back to Home via brand logo
      await tester.tap(find.text('ASTROMETT').first);
      await tester.pumpAndSettle();
      expect(
        find.text('Your Stars. Your Connection. Your Story.'),
        findsOneWidget,
      );

      // Navigate to Privacy Policy, then use navbar 'How It Works' and 'Join Waitlist'
      final privacyLink2 = find.text('Privacy Policy');
      await tester.ensureVisible(privacyLink2);
      await tester.pumpAndSettle();
      await tester.tap(privacyLink2);
      await tester.pumpAndSettle();
      expect(find.text('1. Introduction'), findsOneWidget);

      await tester.tap(find.text('How It Works'));
      await tester.pumpAndSettle();
      expect(
        find.text('Simple by design. Guided by alignment.'),
        findsOneWidget,
      );

      // Navigate to Terms & Conditions and test navbar 'Join Waitlist'
      final termsLink2 = find.text('Terms & Conditions');
      await tester.ensureVisible(termsLink2);
      await tester.pumpAndSettle();
      await tester.tap(termsLink2);
      await tester.pumpAndSettle();
      expect(find.text('1. Acceptance of Terms'), findsOneWidget);

      await tester.tap(find.text('Join Waitlist'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('waitlist-full-name')), findsOneWidget);
    });

    testWidgets('legal pages render without overflow on mobile (375x812)', (
      tester,
    ) async {
      await pumpAtSize(tester, const Size(375, 812));
      final privacyLink = find.text('Privacy Policy');
      await tester.ensureVisible(privacyLink);
      await tester.pumpAndSettle();
      await tester.tap(privacyLink);
      await tester.pumpAndSettle();
      expect(find.text('1. Introduction'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final termsLink = find.text('Terms & Conditions');
      await tester.ensureVisible(termsLink);
      await tester.pumpAndSettle();
      await tester.tap(termsLink);
      await tester.pumpAndSettle();
      expect(find.text('1. Acceptance of Terms'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'validates form, shows loading state, and renders mock success & failure',
      (tester) async {
        await pumpAtSize(
          tester,
          const Size(1440, 1250),
          waitlistService: WaitlistService(
            repository: MockWaitlistRepository(),
          ),
        );

        // 1. Submit empty form -> Full Name error
        final submitBtn = find.byKey(const Key('waitlist-submit'));
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(find.text('Please enter your full name.'), findsOneWidget);

        // 2. Enter valid name, invalid email -> Email error
        await tester.enterText(
          find.byKey(const Key('waitlist-full-name')),
          'Aria Sharma',
        );
        await tester.enterText(
          find.byKey(const Key('waitlist-email')),
          'not-an-email',
        );
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(find.text('Please enter a valid email address.'), findsOneWidget);

        // 3. Valid email, invalid phone -> Phone error
        await tester.enterText(
          find.byKey(const Key('waitlist-email')),
          'fail@astromett.test',
        );
        await tester.enterText(
          find.byKey(const Key('waitlist-phone')),
          '123',
        );
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(find.text('Please enter a valid phone number.'), findsOneWidget);

        // 4. Valid phone, underage -> Age error
        await tester.enterText(
          find.byKey(const Key('waitlist-phone')),
          '98765 43210',
        );
        await tester.enterText(
          find.byKey(const Key('waitlist-age')),
          '16',
        );
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(
          find.text('Please enter a valid age (18 or older).'),
          findsOneWidget,
        );

        // 5. Valid age with simulated failure email -> Loading -> Failure message
        await tester.enterText(
          find.byKey(const Key('waitlist-age')),
          '24',
        );
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pump();
        expect(find.text('Joining Waitlist...'), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 700));
        expect(
          find.text(
            'Unable to reach the server right now. Please check your connection and try again.',
          ),
          findsOneWidget,
        );

        // 6. Select optional fields & consent, then valid email -> Loading -> Success + Mock label
        await tester.enterText(
          find.byKey(const Key('waitlist-email')),
          'aria@example.com',
        );
        await tester.enterText(
          find.byKey(const Key('waitlist-city')),
          'Bengaluru',
        );
        final consentRow = find.byKey(const Key('waitlist-consent-row'));
        await tester.ensureVisible(consentRow);
        await tester.pumpAndSettle();
        await tester.tap(consentRow);
        await tester.pump();

        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pump();
        expect(find.text('Joining Waitlist...'), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 700));
        expect(find.text("You're on the list! ✨"), findsOneWidget);
        expect(
          find.text('Temporary Mock Submission (Phase 2)'),
          findsOneWidget,
        );

        // Reset mock form
        await tester.ensureVisible(find.byKey(const Key('waitlist-reset')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('waitlist-reset')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('waitlist-full-name')), findsOneWidget);
      },
    );

    testWidgets(
      'willingness-to-pay question supports all 4 options and skipped null case',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 1250);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        WaitlistRegistration? capturedPayload;
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: WaitlistFormCard(
                  fullNameFocusNode: focusNode,
                  waitlistService: WaitlistService(
                    repository: MockWaitlistRepository(),
                  ),
                  onMockSubmitted: (payload) => capturedPayload = payload,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Would you be willing to pay an additional fee to access premium features on Astromett?',
          ),
          findsOneWidget,
        );
        for (final option in WaitlistValidator.willingToPayOptions) {
          expect(find.text(option), findsOneWidget);
        }

        // 1. Skipped-answer case (none preselected -> null in payload)
        await tester.enterText(
          find.byKey(const Key('waitlist-full-name')),
          'Aria Sharma',
        );
        await tester.enterText(
          find.byKey(const Key('waitlist-email')),
          'aria@example.com',
        );
        await tester.enterText(
          find.byKey(const Key('waitlist-phone')),
          '9876543200',
        );
        await tester.enterText(find.byKey(const Key('waitlist-age')), '25');

        final submitBtn = find.byKey(const Key('waitlist-submit'));
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pump(const Duration(milliseconds: 700));

        expect(capturedPayload, isNotNull);
        expect(capturedPayload!.willingToPayForExtraFeatures, isNull);
        expect(
          capturedPayload!.toJson()['willing_to_pay_for_extra_features'],
          isNull,
        );

        // 2. Test all four selectable options (using unique emails/phones so mock duplicate check doesn't trigger)
        for (var i = 0;
            i < WaitlistValidator.willingToPayOptions.length;
            i++) {
          final expectedOption = WaitlistValidator.willingToPayOptions[i];

          await tester.ensureVisible(find.byKey(const Key('waitlist-reset')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('waitlist-reset')));
          await tester.pumpAndSettle();

          await tester.enterText(
            find.byKey(const Key('waitlist-full-name')),
            'Aria Sharma',
          );
          await tester.enterText(
            find.byKey(const Key('waitlist-email')),
            'aria$i@example.com',
          );
          await tester.enterText(
            find.byKey(const Key('waitlist-phone')),
            '987654321$i',
          );
          await tester.enterText(find.byKey(const Key('waitlist-age')), '25');

          final optionCard = find.byKey(Key('willing-to-pay-option-$i'));
          await tester.ensureVisible(optionCard);
          await tester.pumpAndSettle();
          await tester.tap(optionCard);
          await tester.pump();

          await tester.ensureVisible(submitBtn);
          await tester.pumpAndSettle();
          await tester.tap(submitBtn);
          await tester.pump(const Duration(milliseconds: 700));

          expect(
            capturedPayload!.willingToPayForExtraFeatures,
            expectedOption,
          );
          expect(
            capturedPayload!.toJson()['willing_to_pay_for_extra_features'],
            expectedOption,
          );
        }
      },
    );

    testWidgets(
      'production form waits for Supabase confirmation and hides mock text',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 1250);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final completer = Completer<void>();
        Map<String, dynamic>? insertedPayload;
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        final service = WaitlistService(
          repository: SupabaseWaitlistRepository(
            insertHandler: (payload) async {
              insertedPayload = payload;
              await completer.future;
            },
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: WaitlistFormCard(
                  fullNameFocusNode: focusNode,
                  waitlistService: service,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Mock Mode (Phase 2): Validated and handled by MockWaitlistRepository (no database connected).',
          ),
          findsNothing,
        );

        await tester.enterText(
          find.byKey(const Key('waitlist-full-name')),
          'Aria Sharma',
        );
        await tester.enterText(
          find.byKey(const Key('waitlist-email')),
          'aria@example.com',
        );
        await tester.enterText(
          find.byKey(const Key('waitlist-phone')),
          '9876543210',
        );
        await tester.enterText(find.byKey(const Key('waitlist-age')), '25');

        final submitBtn = find.byKey(const Key('waitlist-submit'));
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pump();

        expect(find.text('Joining Waitlist...'), findsOneWidget);
        expect(find.text("You're on the list! ✨"), findsNothing);
        expect(insertedPayload, isNotNull);

        completer.complete();
        await tester.pumpAndSettle();

        expect(find.text("You're on the list! ✨"), findsOneWidget);
        expect(
          find.text(
            "Welcome to the ASTROMETT founding community. We'll notify you when we launch.",
          ),
          findsOneWidget,
        );
        expect(
          find.text('Temporary Mock Submission (Phase 2)'),
          findsNothing,
        );
        expect(find.byKey(const Key('waitlist-reset')), findsNothing);
      },
    );

    testWidgets(
      'displays user-friendly errors for duplicate email, duplicate phone, and missing config',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 1250);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        WaitlistErrorCode? nextFailure;
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        final service = WaitlistService(
          repository: SupabaseWaitlistRepository(
            insertHandler: (_) async {
              if (nextFailure == WaitlistErrorCode.duplicateEmail) {
                throw const PostgrestException(
                  message: 'unique_waitlist_email',
                  code: '23505',
                );
              }
              if (nextFailure == WaitlistErrorCode.duplicatePhoneNumber) {
                throw const PostgrestException(
                  message: 'unique_waitlist_phone',
                  code: '23505',
                );
              }
              throw const WaitlistException(
                code: WaitlistErrorCode.missingConfiguration,
                userMessage:
                    'Waitlist registration is currently unavailable due to a configuration issue. Please try again later.',
              );
            },
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: WaitlistFormCard(
                  fullNameFocusNode: focusNode,
                  waitlistService: service,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('waitlist-full-name')),
          'Aria Sharma',
        );
        await tester.enterText(
          find.byKey(const Key('waitlist-email')),
          'aria@example.com',
        );
        await tester.enterText(
          find.byKey(const Key('waitlist-phone')),
          '9876543210',
        );
        await tester.enterText(find.byKey(const Key('waitlist-age')), '25');

        final submitBtn = find.byKey(const Key('waitlist-submit'));

        nextFailure = WaitlistErrorCode.duplicateEmail;
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(
          find.text('This email address is already on the waitlist.'),
          findsOneWidget,
        );
        expect(find.text("You're on the list! ✨"), findsNothing);

        nextFailure = WaitlistErrorCode.duplicatePhoneNumber;
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(
          find.text('This phone number is already registered on the waitlist.'),
          findsOneWidget,
        );
        expect(find.text("You're on the list! ✨"), findsNothing);

        nextFailure = WaitlistErrorCode.missingConfiguration;
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Waitlist registration is currently unavailable due to a configuration issue. Please try again later.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('city field clears validation error when edited', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 1250);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: WaitlistFormCard(
                fullNameFocusNode: focusNode,
                waitlistService: WaitlistService(
                  repository: MockWaitlistRepository(
                    simulatedDelay: Duration.zero,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('waitlist-full-name')),
        'Aria Sharma',
      );
      await tester.enterText(
        find.byKey(const Key('waitlist-email')),
        'aria@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('waitlist-phone')),
        '9876543210',
      );
      await tester.enterText(find.byKey(const Key('waitlist-age')), '25');
      await tester.enterText(
        find.byKey(const Key('waitlist-city')),
        'A' * 101,
      );

      final submitBtn = find.byKey(const Key('waitlist-submit'));
      await tester.ensureVisible(submitBtn);
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(
        find.text('Please enter a valid city name (100 characters or fewer).'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('waitlist-city')),
        'Bengaluru',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Please enter a valid city name (100 characters or fewer).'),
        findsNothing,
      );
    });
  });
}
