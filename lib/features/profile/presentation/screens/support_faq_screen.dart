import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/custom_input.dart';
import 'package:parcel_mate/core/widgets/snackbar_utils.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parcel_mate/core/config/app_config.dart';
import 'package:parcel_mate/core/network/mock_database.dart';

class SupportFaqScreen extends StatefulWidget {
  const SupportFaqScreen({super.key});

  @override
  State<SupportFaqScreen> createState() => _SupportFaqScreenState();
}

class _SupportFaqScreenState extends State<SupportFaqScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contactController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedQueryType = 'General Inquiry';
  bool _isSubmitting = false;

  final List<String> _queryTypes = [
    'General Inquiry',
    'Payment Issue',
    'Delivery Delay',
    'Profile Verification',
    'App Feedback',
    'Other',
  ];

  final List<Map<String, String>> _faqs = [
    {
      'question': 'How does Escrow work?',
      'answer': 'The sender pays the delivery charges upfront. We hold it securely. Once the receiver confirms using the correct OTP, the payment is instantly released to the traveller.'
    },
    {
      'question': 'What if a parcel is lost?',
      'answer': 'You can opt-in to parcel insurance (₹20) when booking, which covers damage or loss up to ₹5,000.'
    },
    {
      'question': 'Are there weight/size limits?',
      'answer': 'Yes, travellers typically carry small to medium parcels up to 5kg. Select appropriate size options (Small, Medium, Large) when booking to ensure a traveller can accommodate it.'
    },
    {
      'question': 'How long does verification take?',
      'answer': 'Mock verification takes place instantly once your profile setup is complete. In production, official document verification takes 24-48 hours.'
    },
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill contact details from current user
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      if (authState.user.email.isNotEmpty) {
        _contactController.text = authState.user.email;
      } else {
        _contactController.text = '+91 ${authState.user.phone}';
      }
    }
  }

  @override
  void dispose() {
    _contactController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submitQuery() async {
    if (_formKey.currentState!.validate()) {
      final authState = context.read<AuthCubit>().state;
      final String? userId = authState is AuthAuthenticated ? authState.user.id : null;
      final contactText = _contactController.text.trim();
      final queryTypeVal = _selectedQueryType;
      final descriptionText = _descriptionController.text.trim();

      setState(() => _isSubmitting = true);
      
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      if (AppConfig.isFirebaseAvailable) {
        try {
          final queryId = 'q_${DateTime.now().millisecondsSinceEpoch}';
          
          final queryData = {
            'id': queryId,
            'userId': userId,
            'contact': contactText,
            'queryType': queryTypeVal,
            'description': descriptionText,
            'timestamp': DateTime.now().toIso8601String(),
            'status': 'submitted',
          };
          
          await FirebaseFirestore.instance
              .collection('support_queries')
              .doc(queryId)
              .set(queryData);

          if (userId != null) {
            await MockDatabase().mockAddNotification(
              userId,
              'Support Query Submitted 📝',
              'Thank you! Your query regarding "$queryTypeVal" has been received. Our team will contact you at $contactText shortly.',
            );
          }
        } catch (e) {
          debugPrint('Error submitting query to Firestore: $e');
        }
      } else {
        await MockDatabase().submitSupportQuery(
          contact: contactText,
          queryType: queryTypeVal,
          description: descriptionText,
        );
      }

      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _descriptionController.clear();
      });

      SnackBarUtils.showSuccess(context, 'Query submitted successfully! Check notifications.');
    }
  }

  Stream<List<Map<String, dynamic>>> _getSupportQueriesStream(String? userId) {
    if (AppConfig.isFirebaseAvailable) {
      return FirebaseFirestore.instance
          .collection('support_queries')
          .where('userId', isEqualTo: userId)
          .snapshots()
          .map((snapshot) {
            final docs = snapshot.docs.map((doc) => doc.data()).toList();
            docs.sort((a, b) {
              final aTime = a['timestamp'] ?? '';
              final bTime = b['timestamp'] ?? '';
              return bTime.compareTo(aTime);
            });
            return docs;
          });
    } else {
      return MockDatabase().watchSupportQueries();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final userId = authState is AuthAuthenticated ? authState.user.id : null;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.cardBg : AppTheme.lightCardBg;
    final border = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final textTheme = Theme.of(context).textTheme;
    final onSurf = isDark ? Colors.white : AppTheme.lightOnSurface;
    final muted = isDark ? AppTheme.mutedText : AppTheme.lightMutedText;
    final labelClr = isDark ? AppTheme.accentBlue : AppTheme.lightLabelCaps;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Support & FAQ'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : AppTheme.lightOnSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ──── Section: FAQ Expansion List ────
                Text(
                  'FREQUENTLY ASKED QUESTIONS',
                  style: textTheme.labelLarge!.copyWith(
                    fontSize: 11,
                    letterSpacing: 0.8,
                    color: labelClr,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: isDark ? 1.0 : 0.5),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _faqs.length,
                    separatorBuilder: (c, i) => Divider(color: border, height: 1),
                    itemBuilder: (context, index) {
                      final faq = _faqs[index];
                      return Theme(
                        data: Theme.of(context).copyWith(
                          dividerColor: Colors.transparent,
                          unselectedWidgetColor: AppTheme.accentGold,
                        ),
                        child: ExpansionTile(
                          iconColor: AppTheme.accentGold,
                          collapsedIconColor: AppTheme.accentGold,
                          title: Text(
                            faq['question']!,
                            style: textTheme.bodyLarge!.copyWith(
                              fontWeight: FontWeight.bold,
                              color: onSurf,
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
                              child: Text(
                                faq['answer']!,
                                style: textTheme.bodySmall!.copyWith(fontSize: 13, height: 1.4, color: muted),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),

                // ──── Section: Submit Query Form ────
                Text(
                  'SUBMIT A SUPPORT QUERY',
                  style: textTheme.labelLarge!.copyWith(
                    fontSize: 11,
                    letterSpacing: 0.8,
                    color: labelClr,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: isDark ? 1.0 : 0.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomInput(
                        controller: _contactController,
                        labelText: 'CONTACT DETAILS (EMAIL OR PHONE)',
                        hintText: 'Enter email address or mobile number',
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter contact details';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      // Query Type
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'QUERY TYPE',
                            style: textTheme.labelLarge!.copyWith(
                              fontSize: 11,
                              letterSpacing: 0.8,
                              color: labelClr,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _selectedQueryType,
                            dropdownColor: cardBg,
                            style: textTheme.bodyLarge,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: isDark ? AppTheme.inputBg : AppTheme.lightCardBg,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: border, width: 1.5),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: AppTheme.accentGold, width: 1.5),
                              ),
                            ),
                            items: _queryTypes.map((type) {
                              return DropdownMenuItem<String>(
                                value: type,
                                child: Text(
                                  type,
                                  style: textTheme.bodyLarge,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedQueryType = value;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      CustomInput(
                        controller: _descriptionController,
                        labelText: 'DESCRIPTION',
                        hintText: 'Describe your query or issue in detail...',
                        maxLines: 4,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter description';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      CustomButton(
                        text: 'Submit Query',
                        isLoading: _isSubmitting,
                        onPressed: _submitQuery,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // ──── Section: Previous Support Tickets ────
                Text(
                  'YOUR SUBMITTED TICKETS',
                  style: textTheme.labelLarge!.copyWith(
                    fontSize: 11,
                    letterSpacing: 0.8,
                    color: labelClr,
                  ),
                ),
                const SizedBox(height: 12),
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _getSupportQueriesStream(userId),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border, width: isDark ? 1.0 : 0.5),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.notes_outlined, color: muted, size: 32),
                            const SizedBox(height: 8),
                            Text(
                              'No queries submitted yet.',
                              style: textTheme.bodySmall!.copyWith(color: muted),
                            ),
                          ],
                        ),
                      );
                    }

                    final queries = snapshot.data!;
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: queries.length,
                      itemBuilder: (context, index) {
                        final query = queries[index];
                        final timestampStr = query['timestamp'] ?? '';
                        final formattedTime = timestampStr.isNotEmpty
                            ? DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(timestampStr))
                            : '';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: border, width: isDark ? 1.0 : 0.5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    query['queryType'] ?? 'Query',
                                    style: textTheme.bodyLarge!.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: onSurf,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accentGreen.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppTheme.accentGreen.withValues(alpha: 0.3)),
                                    ),
                                    child: Text(
                                      'SUBMITTED',
                                      style: textTheme.labelLarge!.copyWith(
                                        color: AppTheme.accentGreen,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (formattedTime.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  formattedTime,
                                  style: textTheme.bodySmall!.copyWith(fontSize: 10, color: muted),
                                ),
                              ],
                              const Divider(height: 16),
                              Text(
                                query['description'] ?? '',
                                style: textTheme.bodySmall!.copyWith(fontSize: 13, height: 1.4, color: onSurf),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.mail_outline, size: 12, color: muted),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Contact: ${query['contact']}',
                                    style: textTheme.bodySmall!.copyWith(fontSize: 11, color: muted),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
