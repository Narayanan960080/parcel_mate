import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/custom_input.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/booking/presentation/blocs/booking_cubit.dart';
import 'package:parcel_mate/features/booking/domain/entities/booking_entity.dart';
import 'package:parcel_mate/core/network/mock_database.dart';
import 'package:parcel_mate/core/widgets/snackbar_utils.dart';
import 'package:parcel_mate/features/profile/presentation/screens/razorpay_withdraw_screen.dart';

class PaymentsHubScreen extends StatefulWidget {
  const PaymentsHubScreen({super.key});

  @override
  State<PaymentsHubScreen> createState() => _PaymentsHubScreenState();
}

class _PaymentsHubScreenState extends State<PaymentsHubScreen> {
  Map<String, String> _bankDetails = {};
  bool _hasBankDetails = false;
  List<Map<String, dynamic>> _withdrawalsList = [];
  StreamSubscription? _withdrawalsSubscription;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      context.read<BookingCubit>().watchBookingsForTraveller(authState.user.id);
    }

    _withdrawalsSubscription = MockDatabase().withdrawalsStream.listen((list) {
      if (mounted) {
        setState(() {
          _withdrawalsList = list;
        });
      }
    });
    MockDatabase().loadWithdrawals();
    _loadBankDetails();
  }

  @override
  void dispose() {
    _withdrawalsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadBankDetails() async {
    final details = await MockDatabase().getBankDetails();
    if (mounted) {
      setState(() {
        _bankDetails = details;
        _hasBankDetails = details['accountNumber'] != null && details['accountNumber']!.isNotEmpty;
      });
    }
  }

  void _showBankDetailsSheet() {
    final accountController = TextEditingController(text: _bankDetails['accountNumber']);
    final ifscController = TextEditingController(text: _bankDetails['ifsc']);
    final bankNameController = TextEditingController(text: _bankDetails['bankName']);
    final holderController = TextEditingController(text: _bankDetails['holderName']);
    final formKey = GlobalKey<FormState>();

    bool isFetchingIfsc = false;
    String? ifscError;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            
            Future<void> fetchIfsc(String code) async {
              if (code.length != 11) return;
              
              setSheetState(() {
                isFetchingIfsc = true;
                ifscError = null;
              });

              final client = HttpClient();
              try {
                final request = await client.getUrl(Uri.parse('https://ifsc.razorpay.com/${code.toUpperCase()}'));
                final response = await request.close();
                if (response.statusCode == 200) {
                  final responseBody = await response.transform(utf8.decoder).join();
                  final data = json.decode(responseBody) as Map<String, dynamic>;
                  final bankName = data['BANK'] ?? 'Unknown Bank';
                  
                  setSheetState(() {
                    bankNameController.text = bankName;
                    isFetchingIfsc = false;
                  });
                } else {
                  setSheetState(() {
                    bankNameController.text = '';
                    isFetchingIfsc = false;
                    ifscError = 'Invalid IFSC Code. Bank not found.';
                  });
                }
              } catch (e) {
                setSheetState(() {
                  bankNameController.text = '';
                  isFetchingIfsc = false;
                  ifscError = 'Network error. Could not verify IFSC.';
                });
              } finally {
                client.close();
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 50,
                          height: 5,
                          decoration: BoxDecoration(
                            color: AppTheme.borderColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Bank Settlement Account',
                        style: AppTheme.titleStyle.copyWith(color: AppTheme.accentGold, fontSize: 20),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Specify bank account credentials where Razorpay will deposit your earnings.',
                        style: AppTheme.captionStyle,
                      ),
                      const Divider(color: AppTheme.borderColor, height: 24),
                      
                      CustomInput(
                        controller: holderController,
                        labelText: 'ACCOUNT HOLDER NAME',
                        hintText: 'Enter name as in bank passbook',
                        validator: (val) => val == null || val.trim().isEmpty ? 'Enter holder name' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      CustomInput(
                        controller: ifscController,
                        labelText: 'IFSC CODE',
                        hintText: 'Enter 11-digit IFSC code',
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(11),
                          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                          TextInputFormatter.withFunction((oldValue, newValue) {
                            return TextEditingValue(
                              text: newValue.text.toUpperCase(),
                              selection: newValue.selection,
                            );
                          }),
                        ],
                        suffixIcon: isFetchingIfsc
                            ? const Padding(
                                padding: EdgeInsets.all(12.0),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: AppTheme.accentGold, strokeWidth: 2),
                                ),
                              )
                            : IconButton(
                                icon: const Icon(Icons.search, color: AppTheme.accentGold),
                                onPressed: () => fetchIfsc(ifscController.text.trim()),
                              ),
                        onChanged: (val) {
                          if (val.trim().length == 11) {
                            fetchIfsc(val.trim());
                          }
                        },
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Enter IFSC code';
                          if (val.length != 11) return 'IFSC code must be 11 characters';
                          return null;
                        },
                      ),
                      if (ifscError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          ifscError!,
                          style: AppTheme.captionStyle.copyWith(color: AppTheme.errorRed, fontSize: 12),
                        ),
                      ],
                      const SizedBox(height: 16),
                      
                      CustomInput(
                        controller: bankNameController,
                        labelText: 'BANK NAME (AUTO-FETCHED)',
                        hintText: 'Enter IFSC to auto-fetch bank name',
                        readOnly: true,
                        validator: (val) => val == null || val.trim().isEmpty ? 'Bank name is required (Enter valid IFSC)' : null,
                      ),
                      const SizedBox(height: 16),

                      CustomInput(
                        controller: accountController,
                        labelText: 'ACCOUNT NUMBER',
                        hintText: 'Enter bank account number',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(18),
                        ],
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Enter account number';
                          if (val.length < 9 || val.length > 18) {
                            return 'Account number must be 9 to 18 digits';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      CustomButton(
                        text: 'Save Bank Details 🏦',
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            await MockDatabase().saveBankDetails(
                              accountNumber: accountController.text.trim(),
                              ifsc: ifscController.text.trim().toUpperCase(),
                              bankName: bankNameController.text.trim(),
                              holderName: holderController.text.trim(),
                            );
                            await _loadBankDetails();
                            if (mounted) {
                              Navigator.of(ctx).pop();
                              SnackBarUtils.showSuccess(context, 'Bank details updated successfully!');
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments & Settlement'),
      ),
      body: SafeArea(
        child: BlocBuilder<BookingCubit, BookingState>(
          builder: (context, bookingState) {
            List<BookingEntity> bookings = [];
            if (bookingState is BookingsLoaded) {
              bookings = bookingState.bookings;
            }

            // Calculate dynamic statistics
            double totalEarnings = 0.0;
            double todayEarnings = 0.0;
            double weeklyEarnings = 0.0;
            double monthlyEarnings = 0.0;
            double pendingEscrow = 0.0;

            final now = DateTime.now();
            final todayStart = DateTime(now.year, now.month, now.day);
            final weekStart = now.subtract(const Duration(days: 7));
            final monthStart = now.subtract(const Duration(days: 30));

            for (var b in bookings) {
              if (b.status == 'delivered') {
                totalEarnings += b.price;
                final date = b.deliveredAt ?? b.createdAt;
                if (date.isAfter(todayStart)) {
                  todayEarnings += b.price;
                }
                if (date.isAfter(weekStart)) {
                  weeklyEarnings += b.price;
                }
                if (date.isAfter(monthStart)) {
                  monthlyEarnings += b.price;
                }
              } else if (b.status != 'cancelled') {
                pendingEscrow += b.price;
              }
            }

            double totalWithdrawn = 0.0;
            for (var w in _withdrawalsList) {
              totalWithdrawn += (w['amount'] as num).toDouble();
            }

            double readyToWithdraw = totalEarnings - totalWithdrawn;
            if (readyToWithdraw < 0) readyToWithdraw = 0.0;

            // Merge credits & debits transaction history
            List<Map<String, dynamic>> transactions = [];
            for (var b in bookings) {
              if (b.status == 'delivered') {
                transactions.add({
                  'type': 'credit',
                  'title': 'Parcel Delivery: ${b.parcelDescription}',
                  'subtitle': 'Ref: ${b.id.substring(0, 8).toUpperCase()}',
                  'amount': b.price,
                  'timestamp': b.deliveredAt ?? b.createdAt,
                });
              }
            }
            for (var w in _withdrawalsList) {
              transactions.add({
                'type': 'debit',
                'title': 'Withdrawal via Razorpay',
                'subtitle': 'Ref: ${w['id'].substring(0, 10).toUpperCase()}',
                'amount': (w['amount'] as num).toDouble(),
                'timestamp': DateTime.parse(w['timestamp']),
              });
            }
            transactions.sort((a, b) => (b['timestamp'] as DateTime).compareTo(a['timestamp'] as DateTime));

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Escrow Wallet Cards
                  _buildEscrowBalanceCard(readyToWithdraw, pendingEscrow),
                  const SizedBox(height: 28),

                  // Traveller Stats Grid
                  Text('TRAVELLER EARNINGS', style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.accentBlue)),
                  const SizedBox(height: 12),
                  _buildEarningsGrid(
                    today: todayEarnings,
                    weekly: weeklyEarnings,
                    monthly: monthlyEarnings,
                    total: totalEarnings,
                  ),
                  const SizedBox(height: 28),

                  // Bank details connection card
                  _buildBankDetailsTile(),
                  const SizedBox(height: 28),

                  // Transaction list history
                  Text('TRANSACTION HISTORY', style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.accentBlue)),
                  const SizedBox(height: 12),
                  _buildTransactionHistory(transactions),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEscrowBalanceCard(double readyToWithdraw, double pendingEscrow) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
        gradient: const LinearGradient(
          colors: [AppTheme.cardBg, Color(0xFF131826)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('READY TO WITHDRAW', style: AppTheme.labelStyle.copyWith(color: AppTheme.accentGreen)),
                  const SizedBox(height: 4),
                  Text(
                    '₹${readyToWithdraw.toStringAsFixed(2)}',
                    style: AppTheme.titleStyle.copyWith(fontSize: 26, color: AppTheme.accentGreen, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('PENDING ESCROW 🔒', style: AppTheme.labelStyle.copyWith(color: AppTheme.accentGold)),
                  const SizedBox(height: 4),
                  Text(
                    '₹${pendingEscrow.toStringAsFixed(2)}',
                    style: AppTheme.titleStyle.copyWith(fontSize: 18, color: AppTheme.accentGold),
                  ),
                ],
              ),
            ],
          ),
          const Divider(color: AppTheme.borderColor, height: 24),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Withdraw Funds 🚀',
                  height: 40,
                  onPressed: () async {
                    final success = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (context) => RazorpayWithdrawScreen(maxWithdrawAmount: readyToWithdraw),
                      ),
                    );
                    if (success == true) {
                      _loadBankDetails();
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsGrid({
    required double today,
    required double weekly,
    required double monthly,
    required double total,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _earningStatCard("Today's Earnings", today, AppTheme.accentBlue)),
            const SizedBox(width: 12),
            Expanded(child: _earningStatCard('Weekly Earnings', weekly, AppTheme.accentGold)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _earningStatCard('Monthly Earnings', monthly, AppTheme.accentGold)),
            const SizedBox(width: 12),
            Expanded(child: _earningStatCard('Total Earnings', total, AppTheme.accentGreen)),
          ],
        ),
      ],
    );
  }

  Widget _earningStatCard(String label, double amount, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTheme.captionStyle.copyWith(fontSize: 11)),
          const SizedBox(height: 6),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: AppTheme.bodyStyle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBankDetailsTile() {
    return Container(
      child: Material(
        color: AppTheme.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: _hasBankDetails ? AppTheme.accentGreen.withOpacity(0.4) : AppTheme.borderColor,
            width: _hasBankDetails ? 1.5 : 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const Icon(Icons.account_balance, color: AppTheme.accentGold),
          title: Text(
            _hasBankDetails ? 'Bank Account Connected' : 'Add Bank Settlement Account',
            style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            _hasBankDetails 
                ? '${_bankDetails['bankName']} (A/C: ••••${_bankDetails['accountNumber']!.substring(_bankDetails['accountNumber']!.length - 4)})'
                : 'Receive payout settlements instantly',
            style: AppTheme.captionStyle,
          ),
          trailing: Icon(
            _hasBankDetails ? Icons.edit : Icons.add,
            color: AppTheme.accentBlue,
          ),
          onTap: _showBankDetailsSheet,
        ),
      ),
    );
  }

  Widget _buildTransactionHistory(List<Map<String, dynamic>> transactions) {
    if (transactions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Center(
          child: Text(
            'No transactions recorded yet.',
            style: AppTheme.captionStyle,
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: transactions.length > 8 ? 8 : transactions.length,
        separatorBuilder: (_, __) => const Divider(color: AppTheme.borderColor, height: 1),
        itemBuilder: (context, index) {
          final tx = transactions[index];
          final isCredit = tx['type'] == 'credit';
          final amountColor = isCredit ? AppTheme.accentGreen : AppTheme.errorRed;
          final symbol = isCredit ? '+' : '-';
          
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: isCredit ? AppTheme.accentGreen.withOpacity(0.12) : AppTheme.errorRed.withOpacity(0.12),
              child: Icon(
                isCredit ? Icons.call_received : Icons.call_made,
                color: isCredit ? AppTheme.accentGreen : AppTheme.errorRed,
                size: 18,
              ),
            ),
            title: Text(
              tx['title'],
              style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Row(
              children: [
                Text(tx['subtitle'], style: AppTheme.captionStyle.copyWith(fontSize: 10)),
                const SizedBox(width: 8),
                Text(
                  DateFormat('dd MMM yyyy, hh:mm a').format(tx['timestamp']),
                  style: AppTheme.captionStyle.copyWith(fontSize: 10),
                ),
              ],
            ),
            trailing: Text(
              '$symbol ₹${tx['amount'].toStringAsFixed(2)}',
              style: AppTheme.bodyStyle.copyWith(color: amountColor, fontWeight: FontWeight.bold),
            ),
          );
        },
      ),
    );
  }
}
