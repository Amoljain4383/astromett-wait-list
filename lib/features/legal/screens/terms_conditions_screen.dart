import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_routes.dart';
import '../widgets/legal_page_layout.dart';

/// Terms & Conditions page recreating the full content and layout of `terms_and_conditions.html`.
class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalPageLayout(
      currentRoute: AppRoutes.termsAndConditions,
      lastUpdated: 'Last Updated: December 2026',
      title: 'Terms & Conditions',
      subtitle:
          'Please read these Terms & Conditions carefully before joining the ASTROMETT pre-launch waitlist.',
      sections: [
        LegalSectionBlock(
          heading: '1. Acceptance of Terms',
          children: [
            LegalParagraph(
              'By accessing this website or submitting your details to the ASTROMETT waitlist, you agree to be bound by these Terms & Conditions and our Privacy Policy. If you do not agree, please do not use this website or join the waitlist.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '2. About ASTROMETT',
          children: [
            LegalParagraph(
              'ASTROMETT is an astrology-powered dating and compatibility platform currently in its pre-launch stage. The ASTROMETT dating application is not yet operational, and this website serves solely to introduce the upcoming platform and collect early-access waitlist registrations.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '3. Eligibility (18 Years and Above)',
          children: [
            LegalParagraph(
              'You must be at least 18 years old to join the ASTROMETT waitlist. By submitting the waitlist form, you confirm that you are 18 years of age or older and legally able to enter into these Terms.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '4. Waitlist Registration',
          children: [
            LegalParagraph(
              'Joining the waitlist is free and does not create a paid subscription, user account, or contractual obligation. Submitting your details does not guarantee access to ASTROMETT, priority onboarding, or a specific launch date.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '5. Accuracy of Information',
          children: [
            LegalParagraph(
              'You agree to provide accurate, current, and truthful information (including your name, email address, phone number, and age range) when registering for the waitlist, and to submit details only for yourself.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '6. Early Access and Launch Updates',
          children: [
            LegalParagraph(
              'We may invite waitlist members in phases or regions as ASTROMETT prepares to launch. We reserve the right to modify, delay, or discontinue the pre-launch waitlist or any planned launch timeline at our discretion.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '7. Complimentary Astrological Guidance from Real Astrologers',
          children: [
            LegalParagraph(
              'Founding members on the waitlist may be offered complimentary astrological guidance from real astrologers during our early launch. This early-access benefit is strictly subject to availability, scheduling capacity, and separately communicated terms and conditions at the time of launch, and does not include unlimited free consultations.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '8. Astrology Disclaimer',
          children: [
            LegalParagraph(
              'Any astrology-powered compatibility insights or astrological guidance associated with ASTROMETT are intended for personal reflection, discovery, and entertainment purposes only. They should not be treated as professional, medical, legal, financial, or psychological advice, and do not guarantee relationship outcomes.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '9. Communication and Marketing Consent',
          children: [
            LegalParagraph(
              'By joining the waitlist, you agree to receive essential launch-related notifications at your submitted email address. Promotional updates via WhatsApp or SMS are sent only if you separately opt in using the optional consent checkbox on the waitlist form, and you may opt out at any time.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '10. User Responsibilities',
          children: [
            LegalParagraph(
              'You agree not to misuse this website, submit false or automated waitlist entries, attempt to disrupt site security or availability, or use ASTROMETT for any unlawful or abusive purpose.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '11. Intellectual Property',
          children: [
            LegalParagraph(
              'All content, branding, logos, visual elements, and text on this website belong to ASTROMETT or its licensors and are protected by applicable intellectual property laws. You may not copy, reproduce, or distribute any part of this website without prior written permission.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '12. Limitation of Liability',
          children: [
            LegalParagraph(
              'This pre-launch website is provided on an "as is" and "as available" basis without warranties of any kind. To the fullest extent permitted by law, ASTROMETT shall not be liable for any indirect, incidental, or consequential damages arising from your use of this website or participation in the waitlist.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '13. Changes to Terms',
          children: [
            LegalParagraph(
              'We may update these Terms & Conditions from time to time as ASTROMETT develops. Updated terms will be posted on this page with a revised "Last Updated" date, and your continued use of the website constitutes acceptance of the updated terms.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '14. Governing Law (India)',
          children: [
            LegalParagraph(
              'These Terms & Conditions are governed by and construed in accordance with the laws of India. Any disputes arising in connection with these Terms or the ASTROMETT waitlist shall be subject to the exclusive jurisdiction of the competent courts in India.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '15. Contact Information',
          children: [
            LegalContactParagraph(
              prefixText:
                  'If you have any questions regarding these Terms & Conditions, please contact us at ',
            ),
          ],
        ),
      ],
    );
  }
}
