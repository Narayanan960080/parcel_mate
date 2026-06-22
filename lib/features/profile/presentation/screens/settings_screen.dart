import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/theme/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _notificationsEnabled = prefs.getBool('notif_enabled') ?? true;
        _soundEnabled = prefs.getBool('notif_sound') ?? true;
        _vibrationEnabled = prefs.getBool('notif_vibration') ?? true;
      });
    }
  }

  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg          = isDark ? AppTheme.primaryBg      : AppTheme.lightPrimaryBg;
    final cardColor   = isDark ? AppTheme.cardBg         : AppTheme.lightCardBg;
    final borderColor = isDark ? AppTheme.borderColor    : AppTheme.lightBorderColor;
    final iconColor   = isDark ? AppTheme.accentBlue     : AppTheme.lightAccentBlue;
    final mutedColor  = isDark ? AppTheme.mutedText      : AppTheme.lightMutedText;
    final onSurface   = isDark ? Colors.white            : AppTheme.lightOnSurface;
    final labelColor  = isDark ? AppTheme.accentBlue     : AppTheme.lightAccentBlue;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ─── APPEARANCE SECTION ─────────────────────────────────────
              _sectionLabel('APPEARANCE', labelColor),
              const SizedBox(height: 10),

              // Theme toggle card
              BlocBuilder<ThemeCubit, ThemeState>(
                builder: (context, themeState) {
                  final isCurrentlyDark = themeState.isDark;
                  return _buildThemeCard(
                    context,
                    isDark: isCurrentlyDark,
                    cardColor: cardColor,
                    borderColor: borderColor,
                    onSurface: onSurface,
                    onToggle: () => context.read<ThemeCubit>().toggleTheme(),
                  );
                },
              ),

              const SizedBox(height: 28),

              // ─── NOTIFICATIONS SECTION ───────────────────────────────────
              _sectionLabel('NOTIFICATIONS', labelColor),
              const SizedBox(height: 10),

              _buildSettingsCard(
                context,
                cardColor: cardColor,
                borderColor: borderColor,
                children: [
                  _buildSwitchRow(
                    context,
                    title: 'Receive Notifications',
                    subtitle: 'Push alerts for deliveries & messages',
                    icon: Icons.notifications_outlined,
                    iconColor: iconColor,
                    value: _notificationsEnabled,
                    onSurface: onSurface,
                    mutedColor: mutedColor,
                    borderColor: borderColor,
                    showDivider: true,
                    onChanged: (val) {
                      setState(() => _notificationsEnabled = val);
                      _savePreference('notif_enabled', val);
                      if (!val) {
                        setState(() {
                          _soundEnabled = false;
                          _vibrationEnabled = false;
                        });
                        _savePreference('notif_sound', false);
                        _savePreference('notif_vibration', false);
                      }
                    },
                  ),
                  _buildSwitchRow(
                    context,
                    title: 'Sound',
                    subtitle: 'Play sound with notifications',
                    icon: Icons.volume_up_outlined,
                    iconColor: iconColor,
                    value: _soundEnabled && _notificationsEnabled,
                    onSurface: onSurface,
                    mutedColor: mutedColor,
                    borderColor: borderColor,
                    showDivider: true,
                    enabled: _notificationsEnabled,
                    onChanged: (val) {
                      setState(() => _soundEnabled = val);
                      _savePreference('notif_sound', val);
                    },
                  ),
                  _buildSwitchRow(
                    context,
                    title: 'Vibration',
                    subtitle: 'Vibrate on notification',
                    icon: Icons.vibration_outlined,
                    iconColor: iconColor,
                    value: _vibrationEnabled && _notificationsEnabled,
                    onSurface: onSurface,
                    mutedColor: mutedColor,
                    borderColor: borderColor,
                    showDivider: false,
                    enabled: _notificationsEnabled,
                    onChanged: (val) {
                      setState(() => _vibrationEnabled = val);
                      _savePreference('notif_vibration', val);
                    },
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ─── ABOUT SECTION ───────────────────────────────────────────
              _sectionLabel('ABOUT', labelColor),
              const SizedBox(height: 10),

              _buildSettingsCard(
                context,
                cardColor: cardColor,
                borderColor: borderColor,
                children: [
                  _buildInfoRow(
                    context,
                    title: 'App Version',
                    value: 'v1.0.0 (Build 1)',
                    icon: Icons.info_outline_rounded,
                    iconColor: iconColor,
                    onSurface: onSurface,
                    mutedColor: mutedColor,
                    borderColor: borderColor,
                    showDivider: false,
                  ),
                ],
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── Section label ──────────────────────────────────────────────────────────
  Widget _sectionLabel(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 2),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge!.copyWith(
          color: color,
          fontSize: 11,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  // ── Grouped card container ─────────────────────────────────────────────────
  Widget _buildSettingsCard(
    BuildContext context, {
    required Color cardColor,
    required Color borderColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(children: children),
    );
  }

  // ── Theme toggle card ──────────────────────────────────────────────────────
  Widget _buildThemeCard(
    BuildContext context, {
    required bool isDark,
    required Color cardColor,
    required Color borderColor,
    required Color onSurface,
    required VoidCallback onToggle,
  }) {
    final accentColor = isDark ? AppTheme.accentGold : AppTheme.lightAccentBlue;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.4),
          width: 1.4,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, anim) =>
              RotationTransition(turns: anim, child: ScaleTransition(scale: anim, child: child)),
          child: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            key: ValueKey(isDark),
            color: accentColor,
            size: 26,
          ),
        ),
        title: Text(
          isDark ? 'Switch to Light Theme' : 'Switch to Dark Theme',
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(
            color: onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            isDark ? 'Currently: Dark Mode 🌙' : 'Currently: Light Mode ☀️',
            style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 11),
          ),
        ),
        trailing: GestureDetector(
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 54,
            height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: LinearGradient(
                colors: isDark
                    ? [AppTheme.accentGold, const Color(0xFFFFB300)]
                    : [const Color(0xFFCDD5DF), const Color(0xFFBAC7D5)],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  left: isDark ? 27 : 3,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 1)),
                      ],
                    ),
                    child: Icon(
                      isDark ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                      size: 13,
                      color: isDark ? AppTheme.accentGold : const Color(0xFF8FA3B1),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        onTap: onToggle,
      ),
    );
  }

  // ── Switch row inside grouped card ─────────────────────────────────────────
  Widget _buildSwitchRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required bool value,
    required Color onSurface,
    required Color mutedColor,
    required Color borderColor,
    required bool showDivider,
    bool enabled = true,
    required Function(bool) onChanged,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SwitchListTile.adaptive(
            secondary: Icon(icon, color: enabled ? iconColor : mutedColor, size: 22),
            title: Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: enabled ? onSurface : mutedColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 11),
            ),
            value: value,
            onChanged: enabled ? onChanged : null,
          ),
        ),
        if (showDivider) Divider(height: 1, color: borderColor, indent: 20, endIndent: 20),
      ],
    );
  }

  // ── Info row (non-interactive) ─────────────────────────────────────────────
  Widget _buildInfoRow(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color onSurface,
    required Color mutedColor,
    required Color borderColor,
    required bool showDivider,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: iconColor, size: 22),
          title: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              color: onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: Text(
            value,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: mutedColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
        if (showDivider) Divider(height: 1, color: borderColor, indent: 20, endIndent: 20),
      ],
    );
  }
}
