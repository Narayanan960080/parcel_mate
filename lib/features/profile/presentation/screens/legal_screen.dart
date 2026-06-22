import 'package:flutter/material.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';

enum LegalDocumentType { privacyPolicy, termsAndConditions }

class LegalScreen extends StatelessWidget {
  final LegalDocumentType type;

  const LegalScreen({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor   = isDark ? AppTheme.cardBg      : AppTheme.lightCardBg;
    final borderColor = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final onSurface   = isDark ? Colors.white         : AppTheme.lightOnSurface;
    final mutedColor  = isDark ? AppTheme.mutedText   : AppTheme.lightMutedText;
    final accentColor = isDark ? AppTheme.accentGold  : AppTheme.lightAccentGold;

    final isPrivacy = type == LegalDocumentType.privacyPolicy;
    final title     = isPrivacy ? 'Privacy Policy' : 'Terms & Conditions';
    final icon      = isPrivacy ? Icons.privacy_tip_outlined : Icons.gavel_rounded;
    final sections  = isPrivacy ? _privacySections : _termsSections;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Header banner ──────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: accentColor.withValues(alpha: 0.3)),
                  gradient: LinearGradient(
                    colors: [
                      accentColor.withValues(alpha: 0.08),
                      accentColor.withValues(alpha: 0.02),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: accentColor, size: 26),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context).textTheme.titleLarge!.copyWith(
                              fontSize: 18,
                              color: onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Last updated: June 2025',
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              color: mutedColor,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Content sections ───────────────────────────────────────
              ...sections.asMap().entries.map((entry) {
                final idx  = entry.key;
                final sec  = entry.value;
                return _buildSection(
                  context,
                  index: idx + 1,
                  title: sec['title']!,
                  body: sec['body']!,
                  cardColor: cardColor,
                  borderColor: borderColor,
                  onSurface: onSurface,
                  mutedColor: mutedColor,
                  accentColor: accentColor,
                );
              }),

              const SizedBox(height: 24),

              // ── Footer ─────────────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    Icon(Icons.verified_user_outlined, color: accentColor, size: 28),
                    const SizedBox(height: 8),
                    Text(
                      'Questions? Reach us at',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(color: mutedColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'legal@parcelmate.in',
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required int index,
    required String title,
    required String body,
    required Color cardColor,
    required Color borderColor,
    required Color onSurface,
    required Color mutedColor,
    required Color accentColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    '$index',
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: onSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: mutedColor,
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PRIVACY POLICY CONTENT
  // ─────────────────────────────────────────────────────────────────────────
  static const List<Map<String, String>> _privacySections = [
    {
      'title': 'Information We Collect',
      'body':
          'We collect information you provide directly, such as your name, phone number, email address, city, and optional PAN card number during registration. We also collect trip and parcel booking data necessary to provide our peer-to-peer delivery service.',
    },
    {
      'title': 'How We Use Your Information',
      'body':
          'Your data is used to operate the Parcel Mate platform — including matching senders with travellers, processing escrow payments, sending delivery notifications, and improving app performance. We do not sell your personal data to third parties.',
    },
    {
      'title': 'Escrow & Payment Data',
      'body':
          'Payment-related information is processed via Razorpay\'s secure gateway. Parcel Mate does not store full payment card details. Bank settlement account details (IFSC, account number) are stored locally and encrypted. Withdrawal transactions are logged for dispute resolution.',
    },
    {
      'title': 'Location & Device Data',
      'body':
          'We may request location access to show nearby travellers and verify delivery routes. Device identifiers may be collected for push notification delivery. You can revoke location permission at any time through your device settings.',
    },
    {
      'title': 'Data Retention',
      'body':
          'Your account data is retained for as long as your account is active. Transaction logs are retained for up to 3 years for legal and dispute resolution purposes. You may request account deletion by contacting legal@parcelmate.in.',
    },
    {
      'title': 'Security',
      'body':
          'We implement industry-standard measures — TLS encryption for data in transit, secure SharedPreferences storage for local data, and Firebase security rules for cloud data. No security system is 100% foolproof, but we take every reasonable precaution.',
    },
    {
      'title': 'Your Rights',
      'body':
          'You have the right to access, correct, or delete your personal data at any time. You may opt out of marketing communications and withdraw consent for optional data processing. Contact us at legal@parcelmate.in for any data requests.',
    },
    {
      'title': 'Changes to This Policy',
      'body':
          'We may update this Privacy Policy from time to time. Significant changes will be communicated via in-app notification. Continued use of Parcel Mate after such changes constitutes acceptance of the revised policy.',
    },
  ];

  // ─────────────────────────────────────────────────────────────────────────
  // TERMS & CONDITIONS CONTENT
  // ─────────────────────────────────────────────────────────────────────────
  static const List<Map<String, String>> _termsSections = [
    {
      'title': 'Acceptance of Terms',
      'body':
          'By registering and using Parcel Mate, you agree to be bound by these Terms & Conditions. If you do not agree with any part of these terms, you must not use the platform. These terms form a binding legal agreement between you and Parcel Mate.',
    },
    {
      'title': 'Platform Purpose & Eligibility',
      'body':
          'Parcel Mate is a peer-to-peer parcel delivery platform connecting senders with travelling individuals (travellers). You must be at least 18 years old, hold a valid mobile number, and agree to all applicable laws to use this service.',
    },
    {
      'title': 'Sender Responsibilities',
      'body':
          'As a sender, you are responsible for ensuring parcels do not contain prohibited, illegal, or hazardous materials. You agree to provide accurate parcel descriptions and pay the agreed delivery fee upfront into escrow. False declarations may result in account suspension.',
    },
    {
      'title': 'Traveller Responsibilities',
      'body':
          'As a traveller, you agree to carry only parcels that comply with transport regulations. You must ensure safe handling and timely delivery to the designated receiver. Failure to deliver without valid cause forfeits your claim to the escrow amount.',
    },
    {
      'title': 'Escrow Payment Model',
      'body':
          'All delivery fees are held in escrow by Parcel Mate until delivery is confirmed via OTP verification by the receiver. Once confirmed, funds are released to the traveller via Razorpay. In disputes, Parcel Mate reserves the right to hold or reallocate escrowed funds per investigation outcomes.',
    },
    {
      'title': 'Prohibited Items',
      'body':
          'You must not send narcotics, weapons, counterfeit currency, perishables without disclosure, live animals, or any items prohibited by Indian postal or transport laws. Parcel Mate reserves the right to cancel bookings and report violations to relevant authorities.',
    },
    {
      'title': 'Dispute Resolution',
      'body':
          'In the event of a dispute between sender and traveller, Parcel Mate will investigate using transaction logs, delivery proofs, and OTP records. Parcel Mate\'s decision on escrow fund allocation in such disputes is final and binding. Disputes must be raised within 72 hours of delivery.',
    },
    {
      'title': 'Limitation of Liability',
      'body':
          'Parcel Mate is not responsible for loss, damage, or delay of parcels beyond the insured amount (₹5,000 with optional insurance). We are not liable for consequential, indirect, or punitive damages arising from use of the platform. Our aggregate liability shall not exceed the delivery fee for the relevant booking.',
    },
    {
      'title': 'Account Termination',
      'body':
          'Parcel Mate reserves the right to suspend or permanently terminate accounts that violate these terms, engage in fraudulent activity, misuse the platform, or pose legal or safety risks. Users may delete their accounts at any time by contacting support.',
    },
    {
      'title': 'Governing Law',
      'body':
          'These terms are governed by the laws of India. Any disputes arising under these terms shall be subject to the exclusive jurisdiction of courts in Tamil Nadu, India. These terms were last revised in June 2025.',
    },
  ];
}
