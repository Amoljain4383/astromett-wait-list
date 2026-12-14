import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_routes.dart';
import '../widgets/legal_page_layout.dart';

/// Privacy Policy page recreating the full content and layout of `privacy_policy.html`.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalPageLayout(
      currentRoute: AppRoutes.privacyPolicy,
      lastUpdated: 'Last Updated: December 2026',
      title: 'Privacy Policy',
      subtitle:
          'How ASTROMETT collects, uses, stores, and protects your personal data during our pre-launch waitlist.',
      sections: [
        LegalSectionBlock(
          heading: '1. Introduction',
          children: [
            LegalParagraph(
              'ASTROMETT ("we", "our", or "us") respects your privacy and is committed to protecting your personal data in accordance with applicable Indian data protection laws, including the Digital Personal Data Protection Act, 2023 (DPDPA). This Privacy Policy explains how we handle personal data submitted through our pre-launch waitlist website.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '2. Information We Collect',
          children: [
            LegalParagraph(
              'When you join the ASTROMETT waitlist, we collect the following personal data directly from you:',
            ),
            LegalBulletItem(
              leadIn: 'Required information:',
              body:
                  'Full Name, Email Address, Phone Number, Country Code, and Age Range.',
            ),
            LegalBulletItem(
              leadIn: 'Optional information:',
              body: 'Gender and City, if you choose to provide them.',
            ),
            LegalBulletItem(
              leadIn: 'Optional feature preference:',
              body:
                  'Your optional response regarding willingness to pay for additional premium features, used solely to understand user preferences.',
            ),
            LegalBulletItem(
              leadIn: 'Optional communication preference:',
              body:
                  'Your separate, explicit consent selection for receiving promotional WhatsApp and SMS updates.',
            ),
            LegalParagraph(
              'We do not collect date of birth, birth time, birthplace, or zodiac sign on the waitlist form.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '3. Why We Collect Information',
          children: [
            LegalParagraph(
              'As a Data Fiduciary, we process your personal data strictly for specified, legitimate purposes: to register your place on the ASTROMETT founding-member waitlist, verify your eligibility, notify you when ASTROMETT launches, and understand general demographic interest across regions and age groups to prepare our launch.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '4. Marketing Communication and Consent',
          children: [
            LegalParagraph(
              'Promotional updates via WhatsApp or SMS are completely optional and require your separate, affirmative opt-in consent via an unchecked checkbox on the waitlist form. Joining the waitlist does not automatically enroll you in promotional WhatsApp or SMS messages, and you may withdraw your consent at any time.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '5. Data Storage and Security',
          children: [
            LegalParagraph(
              'We implement reasonable technical and organisational security safeguards—including encrypted transmission and restricted access controls—to protect your personal data against unauthorised access, disclosure, alteration, or loss.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '6. Information Sharing',
          children: [
            LegalParagraph(
              'We never sell, rent, or trade your personal data to third parties. We may share limited information only with trusted infrastructure or communication service providers acting as Data Processors on our behalf under strict confidentiality obligations, or where required by applicable Indian law.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '7. Data Retention',
          children: [
            LegalParagraph(
              'We retain your waitlist personal data only for as long as necessary to fulfil the pre-launch waitlist and launch notification purposes, or until you withdraw your consent and request erasure, unless a longer retention period is required by law.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '8. User Rights and Data Deletion',
          children: [
            LegalParagraph(
              'As a Data Principal, you have the right to access a summary of the personal data we hold about you, request correction or updating of inaccurate details, withdraw your consent for promotional communications, and request complete erasure of your waitlist entry. To exercise any of these rights, please contact us using the contact email below.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: "9. Children's Privacy (18+)",
          children: [
            LegalParagraph(
              'ASTROMETT is strictly intended for individuals aged 18 years and older. We do not knowingly collect personal data from anyone under 18. If we become aware that personal data from an individual under 18 has been submitted, we will erase it promptly.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '10. Policy Updates',
          children: [
            LegalParagraph(
              'We may update this Privacy Policy from time to time as ASTROMETT evolves toward launch. Any updates will be reflected on this page with a revised "Last Updated" date.',
            ),
          ],
        ),
        LegalSectionBlock(
          heading: '11. Contact Information',
          children: [
            LegalContactParagraph(
              prefixText:
                  'If you have any questions about this Privacy Policy or wish to exercise your data protection or grievance redressal rights, please contact us at ',
            ),
          ],
        ),
      ],
    );
  }
}
