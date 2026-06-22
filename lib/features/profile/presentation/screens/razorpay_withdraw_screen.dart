import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/custom_input.dart';
import 'package:parcel_mate/core/network/mock_database.dart';
import 'package:parcel_mate/core/widgets/snackbar_utils.dart';

class RazorpayWithdrawScreen extends StatefulWidget {
  final double maxWithdrawAmount;

  const RazorpayWithdrawScreen({
    super.key,
    required this.maxWithdrawAmount,
  });

  @override
  State<RazorpayWithdrawScreen> createState() => _RazorpayWithdrawScreenState();
}

class _RazorpayWithdrawScreenState extends State<RazorpayWithdrawScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _upiController = TextEditingController();

  String _selectedMethod = 'upi'; // 'upi' | 'bank'
  Map<String, String> _bankDetails = {};
  bool _hasBankDetails = false;
  bool _isLoadingBank = true;

  // Razorpay simulation state: 'input' | 'connecting' | 'authenticating' | 'processing' | 'success'
  String _simulationState = 'input';
  String _transactionId = '';
  double _withdrawnAmount = 0.0;
  String _destinationText = '';

  @override
  void initState() {
    super.initState();
    _amountController.text = widget.maxWithdrawAmount > 0 
        ? widget.maxWithdrawAmount.toStringAsFixed(0) 
        : '';
    _loadBankDetails();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  Future<void> _loadBankDetails() async {
    setState(() => _isLoadingBank = true);
    final details = await MockDatabase().getBankDetails();
    setState(() {
      _bankDetails = details;
      _hasBankDetails = details['accountNumber'] != null && details['accountNumber']!.isNotEmpty;
      _isLoadingBank = false;
    });
  }

  void _startWithdrawalSimulation() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (amount <= 0) {
      SnackBarUtils.showError(context, 'Please enter a valid withdrawal amount');
      return;
    }
    if (amount > widget.maxWithdrawAmount) {
      SnackBarUtils.showError(context, 'Insufficient balance. Max withdrawable is ₹${widget.maxWithdrawAmount.toStringAsFixed(2)}');
      return;
    }

    if (_selectedMethod == 'upi' && _upiController.text.trim().isEmpty) {
      SnackBarUtils.showError(context, 'Please enter your UPI ID');
      return;
    }

    if (_selectedMethod == 'bank' && !_hasBankDetails) {
      SnackBarUtils.showError(context, 'Please set up your Bank Details first in the Profile screen.');
      return;
    }

    setState(() {
      _withdrawnAmount = amount;
      _destinationText = _selectedMethod == 'upi' 
          ? _upiController.text.trim()
          : '${_bankDetails['bankName']} (A/C: ••••${_bankDetails['accountNumber']!.substring(_bankDetails['accountNumber']!.length - 4)})';
      _simulationState = 'connecting';
    });

    // Step 1: Connecting to Razorpay Gateways (1.5s)
    Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() {
        _simulationState = 'authenticating';
      });

      // Step 2: Authenticating credentials (1.5s)
      Timer(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        setState(() {
          _simulationState = 'processing';
        });

        // Step 3: Processing payment escrow release (2s)
        Timer(const Duration(milliseconds: 2000), () async {
          if (!mounted) return;
          
          _transactionId = 'pay_rzp_${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
          
          // Persist the transaction into SharedPreferences database
          await MockDatabase().addWithdrawal(
            _withdrawnAmount,
            _selectedMethod.toUpperCase(),
            _destinationText,
          );

          if (!mounted) return;
          setState(() {
            _simulationState = 'success';
          });
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_simulationState != 'input') {
      return _buildSimulationOverlay();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Razorpay Payouts'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderSection(),
                const SizedBox(height: 24),

                Text('WITHDRAWAL AMOUNT (₹)', style: AppTheme.labelStyle),
                const SizedBox(height: 10),
                CustomInput(
                  controller: _amountController,
                  labelText: 'AMOUNT TO WITHDRAW',
                  hintText: 'Enter amount in ₹',
                  keyboardType: TextInputType.number,
                  prefixIcon: const Icon(Icons.currency_rupee, color: AppTheme.accentBlue),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter an amount';
                    final amt = double.tryParse(value);
                    if (amt == null || amt <= 0) return 'Enter a valid amount';
                    if (amt > widget.maxWithdrawAmount) {
                      return 'Max withdrawable: ₹${widget.maxWithdrawAmount.toStringAsFixed(0)}';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                Text('PAYOUT DESTINATION', style: AppTheme.labelStyle),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _payoutMethodCard('upi', Icons.account_balance_wallet_outlined, 'UPI Transfer'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _payoutMethodCard('bank', Icons.account_balance, 'Bank Account'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                if (_selectedMethod == 'upi') ...[
                  Text('ENTER UPI ID', style: AppTheme.labelStyle),
                  const SizedBox(height: 10),
                  CustomInput(
                    controller: _upiController,
                    labelText: 'UPI ID',
                    hintText: 'e.g. username@okaxis',
                    prefixIcon: const Icon(Icons.alternate_email, color: AppTheme.accentBlue),
                    validator: (value) {
                      if (_selectedMethod == 'upi' && (value == null || value.trim().isEmpty)) {
                        return 'Enter your UPI ID';
                      }
                      if (_selectedMethod == 'upi' && !value!.contains('@')) {
                        return 'Invalid UPI ID format';
                      }
                      return null;
                    },
                  ),
                ] else ...[
                  Text('SAVED BANK ACCOUNT DETAILS', style: AppTheme.labelStyle),
                  const SizedBox(height: 10),
                  _buildBankDetailsCard(),
                ],

                const SizedBox(height: 40),
                CustomButton(
                  text: 'Withdraw via Razorpay 🚀',
                  onPressed: widget.maxWithdrawAmount > 0 
                      ? _startWithdrawalSimulation 
                      : () => SnackBarUtils.showError(context, 'No earnings ready to withdraw'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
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
              Text(
                'ESCROW WALLET',
                style: AppTheme.labelStyle.copyWith(color: AppTheme.accentGold),
              ),
              Image.network(
                'https://razorpay.com/assets/razorpay-glyph.svg',
                height: 20,
                errorBuilder: (_, __, ___) => const Text(
                  'Razorpay 💳',
                  style: TextStyle(color: AppTheme.accentBlue, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '₹${widget.maxWithdrawAmount.toStringAsFixed(2)}',
            style: AppTheme.displayStyle.copyWith(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Net earnings available for instant bank settlement.',
            style: AppTheme.captionStyle,
          ),
        ],
      ),
    );
  }

  Widget _payoutMethodCard(String method, IconData icon, String title) {
    final isSelected = _selectedMethod == method;
    return InkWell(
      onTap: () => setState(() => _selectedMethod = method),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentGold.withOpacity(0.08) : AppTheme.inputBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.accentGold : AppTheme.borderColor,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? AppTheme.accentGold : AppTheme.accentBlue, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              style: AppTheme.bodyStyle.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected ? AppTheme.accentGold : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankDetailsCard() {
    if (_isLoadingBank) {
      return Container(
        height: 100,
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: AppTheme.accentGold),
        ),
      );
    }

    if (!_hasBankDetails) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.errorRed.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppTheme.errorRed, size: 36),
            const SizedBox(height: 8),
            Text(
              'No Saved Bank Account',
              style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, color: AppTheme.errorRed),
            ),
            const SizedBox(height: 4),
            Text(
              'Please add your bank account details first in your profile menu.',
              style: AppTheme.captionStyle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _bankDetails['bankName']!.toUpperCase(),
                style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, color: AppTheme.accentBlue),
              ),
              const Icon(Icons.check_circle_outline, color: AppTheme.accentGreen, size: 18),
            ],
          ),
          const Divider(color: AppTheme.borderColor, height: 20),
          Text(
            'Account Holder: ${_bankDetails['holderName']}',
            style: AppTheme.captionStyle.copyWith(fontSize: 13, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'A/C Number: ••••••••••••${_bankDetails['accountNumber']!.substring(_bankDetails['accountNumber']!.length - 4)}',
            style: AppTheme.captionStyle.copyWith(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            'IFSC Code: ${_bankDetails['ifsc']!.toUpperCase()}',
            style: AppTheme.captionStyle.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSimulationOverlay() {
    if (_simulationState == 'success') {
      return Scaffold(
        backgroundColor: AppTheme.primaryBg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(),
                const CircleAvatar(
                  radius: 46,
                  backgroundColor: AppTheme.accentGreen,
                  child: Icon(Icons.check, size: 54, color: AppTheme.primaryBg),
                ),
                const SizedBox(height: 24),
                Text(
                  'Withdrawal Successful! 🎉',
                  style: AppTheme.displayStyle.copyWith(fontSize: 26, color: AppTheme.accentGold, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Razorpay Escrow Transfer completed successfully. Funds will reflect in your account instantly.',
                  style: AppTheme.bodyStyle.copyWith(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    children: [
                      _rowDetail('Transferred Amount', '₹${_withdrawnAmount.toStringAsFixed(2)}', valueColor: AppTheme.accentGreen, isBold: true),
                      const Divider(color: AppTheme.borderColor, height: 24),
                      _rowDetail('Method', _selectedMethod.toUpperCase()),
                      const SizedBox(height: 8),
                      _rowDetail('Destination', _destinationText),
                      const SizedBox(height: 8),
                      _rowDetail('Transaction ID', _transactionId, valueColor: AppTheme.accentBlue),
                      const SizedBox(height: 8),
                      _rowDetail('Escrow Agency', 'Razorpay Payouts Ltd.'),
                    ],
                  ),
                ),
                const Spacer(),
                CustomButton(
                  text: 'Return to Profile',
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ],
            ),
          ),
        ),
      );
    }

    String loadingText = 'Connecting to Razorpay payout gateways...';
    if (_simulationState == 'authenticating') {
      loadingText = 'Authenticating Escrow Payee credentials...';
    } else if (_simulationState == 'processing') {
      loadingText = 'Processing instant bank settlement transfer...';
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19), // Dark Razorpay Navy theme
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.network(
                'https://razorpay.com/assets/razorpay-logo.svg',
                height: 36,
                errorBuilder: (_, __, ___) => const Text(
                  'Razorpay Payouts',
                  style: TextStyle(color: Color(0xFF0F6EFF), fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 48),
              const SizedBox(
                height: 48,
                width: 48,
                child: CircularProgressIndicator(
                  color: Color(0xFF0F6EFF),
                  strokeWidth: 4,
                ),
              ),
              const SizedBox(height: 36),
              Text(
                loadingText,
                style: AppTheme.bodyStyle.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Please do not press back or close the app.',
                style: AppTheme.captionStyle.copyWith(color: Colors.white54),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rowDetail(String label, String value, {Color? valueColor, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTheme.captionStyle.copyWith(fontSize: 13)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            style: AppTheme.bodyStyle.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: valueColor ?? Colors.white,
            ),
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
