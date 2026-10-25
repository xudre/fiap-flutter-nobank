import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../theme/nobank_tokens.dart';
import '../../notifications/application/notifications_controller.dart';
import '../../auth/application/session_controller.dart';
import '../../settings/application/settings_controller.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 128),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 342),
          child: Column(
            children: [
              Container(
                width: 90,
                height: 90,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: NoBankTokens.primary.withValues(alpha: 0.35),
                    width: 2,
                  ),
                  color: colors.surface,
                ),
                child: const ClipOval(
                  child: Image(
                    image: AssetImage('assets/images/figma_profile_raw_2.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Mariana Silva',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: NoBankTokens.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(NoBankTokens.pillRadius),
                ),
                child: Text(
                  'CLIENTE NOBANK PRO',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: NoBankTokens.primary,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.outline),
                ),
                child: Column(
                  children: [
                    _SettingsRow(
                      icon: Icons.hide_source_outlined,
                      title: 'Ocultar saldo global',
                      subtitle: 'Esconde valores na Home',
                      trailing: Switch(
                        value: settings.hideBalance,
                        onChanged: settings.setHideBalance,
                      ),
                    ),
                    const Divider(height: 1),
                    InkWell(
                      onTap: () => context.goNamed(AppRoutes.notifications),
                      child: const _SettingsRow(
                        icon: Icons.notifications_none_rounded,
                        title: 'Notificações',
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _NotificationBadge(),
                            SizedBox(width: 8),
                            Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              InkWell(
                key: const Key('logout-button'),
                onTap: () {
                  context.read<SessionController>().logout();
                  context.goNamed(AppRoutes.login);
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: const Row(
                    children: [
                      _IconChip(
                        icon: Icons.logout_rounded,
                        color: Color(0xFFEF4444),
                        background: Color(0xFFFEF2F2),
                      ),
                      SizedBox(width: 14),
                      Text(
                        'Sair da conta',
                        style: TextStyle(
                          color: Color(0xFFEF4444),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          _IconChip(icon: icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _IconChip extends StatelessWidget {
  const _IconChip({required this.icon, this.color, this.background});

  final IconData icon;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: background ?? Theme.of(context).colorScheme.surfaceContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 21),
    );
  }
}

class _NotificationBadge extends StatelessWidget {
  const _NotificationBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: NoBankTokens.primary,
        borderRadius: BorderRadius.circular(NoBankTokens.pillRadius),
      ),
      child: Text(
        context
            .select<NotificationsController, int>((state) => state.unreadCount)
            .toString(),
        style: TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
