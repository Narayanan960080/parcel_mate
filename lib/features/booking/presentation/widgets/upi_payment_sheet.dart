import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';

/// Supported UPI apps with their package names (Android) and a display name.
const List<_UpiAppMeta> _kUpiApps = [
  _UpiAppMeta('Google Pay', Icons.account_balance_wallet, Color(0xFF4285F4), 'tez'),
  _UpiAppMeta('PhonePe', Icons.phone_android, Color(0xFF5F259F), 'phonepe'),
  _UpiAppMeta('Paytm', Icons.payment, Color(0xFF002970), 'paytm'),
  _UpiAppMeta('BHIM', Icons.account_balance, Color(0xFF00529B), 'bhim'),
];

class _UpiAppMeta {
  final String name;
  final IconData icon;
  final Color color;
  final String schemeHint;

  const _UpiAppMeta(this.name, this.icon, this.color, this.schemeHint);
}

class UpiPaymentSheet extends StatefulWidget {
  final double amount;
  final String receiverUpiAddress;
  final String receiverName;
  final VoidCallback onPaymentSuccess;
  final Function(String) onPaymentError;

  const UpiPaymentSheet({
    super.key,
    required this.amount,
    this.receiverUpiAddress = 'escrow@parcelmate',
    this.receiverName = 'Parcel Mate Escrow',
    required this.onPaymentSuccess,
    required this.onPaymentError,
  });

  @override
  State<UpiPaymentSheet> createState() => _UpiPaymentSheetState();
}

class _UpiPaymentSheetState extends State<UpiPaymentSheet> {
  bool _isLoading = false;

  String _buildUpiUrl(String transactionRef) {
    final encodedName = Uri.encodeComponent(widget.receiverName);
    final encodedNote = Uri.encodeComponent('Parcel Mate Escrow Deposit');
    return 'upi://pay'
        '?pa=${widget.receiverUpiAddress}'
        '&pn=$encodedName'
        '&am=${widget.amount.toStringAsFixed(2)}'
        '&cu=INR'
        '&tn=$encodedNote'
        '&tr=$transactionRef';
  }

  Future<void> _launchUpi(_UpiAppMeta app) async {
    setState(() => _isLoading = true);
    final txnRef = 'TXN${DateTime.now().millisecondsSinceEpoch}';
    final upiUrl = _buildUpiUrl(txnRef);
    final uri = Uri.parse(upiUrl);

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (launched) {
        // UPI apps don't return a result; we show a confirmation dialog
        _showPaymentConfirmDialog();
      } else {
        widget.onPaymentError('Could not open ${app.name}. Make sure it is installed.');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      widget.onPaymentError('Failed to launch UPI: $e');
    }
  }

  void _showPaymentConfirmDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final cardBg = isDark ? AppTheme.cardBg : AppTheme.lightCardBg;
        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Payment Completed?', style: TextStyle(color: AppTheme.accentGold)),
          content: const Text(
            'Please confirm once you have successfully completed the payment in your UPI app.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                widget.onPaymentError('Payment was not confirmed by user.');
              },
              child: const Text('Payment Failed / Cancelled', style: TextStyle(color: AppTheme.errorRed)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold),
              onPressed: () {
                Navigator.of(ctx).pop();  // close dialog
                Navigator.of(context).pop(); // close sheet
                widget.onPaymentSuccess();
              },
              child: const Text('Yes, Paid! ✅', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _simulateSuccess() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.of(context).pop();
        widget.onPaymentSuccess();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: border,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pay via UPI',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentGold,
                ),
              ),
              Text(
                '₹${widget.amount.toStringAsFixed(2)}',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Funds are held securely in escrow and released only after verified delivery.',
            style: textTheme.bodySmall?.copyWith(
              color: isDark ? AppTheme.mutedText : AppTheme.lightMutedText,
            ),
          ),
          const Divider(height: 32),
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: CircularProgressIndicator(color: AppTheme.accentGold),
              ),
            )
          else ...[
            // UPI App tiles
            Text(
              'CHOOSE UPI APP',
              style: textTheme.labelSmall?.copyWith(
                letterSpacing: 1,
                color: isDark ? AppTheme.mutedText : AppTheme.lightMutedText,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _kUpiApps.map((app) => _buildAppTile(app, isDark, border, textTheme)).toList(),
            ),
            const Divider(height: 32),
            // Simulator fallback
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Column(
                children: [
                  const Icon(Icons.devices_other, color: AppTheme.accentBlue, size: 28),
                  const SizedBox(height: 8),
                  Text(
                    'Testing on Simulator?',
                    style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap below to simulate a successful payment without launching a UPI app.',
                    style: textTheme.bodySmall?.copyWith(
                      color: isDark ? AppTheme.mutedText : AppTheme.lightMutedText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    text: 'Simulate UPI Success 🎉',
                    height: 44,
                    onPressed: _simulateSuccess,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAppTile(_UpiAppMeta app, bool isDark, Color border, TextTheme textTheme) {
    return GestureDetector(
      onTap: () => _launchUpi(app),
      child: Container(
        width: 130,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: app.color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: app.color.withValues(alpha: 0.35)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(app.icon, color: app.color, size: 32),
            const SizedBox(height: 8),
            Text(
              app.name,
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: app.color),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
