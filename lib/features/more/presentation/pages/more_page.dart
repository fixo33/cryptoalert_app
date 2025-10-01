import 'package:flutter/material.dart';
import 'package:tradevigil/core/routes/app_routes.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';
import 'package:tradevigil/shared/presentation/widgets/section_title.dart';
import 'package:tradevigil/features/settings/presentation/pages/account_settings_page.dart';
import 'package:tradevigil/features/settings/presentation/pages/notification_settings_page.dart';
import 'package:tradevigil/features/menu/presentation/pages/terms_of_service_page.dart';
import 'package:tradevigil/features/menu/presentation/pages/privacy_policy_page.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              floating: true,
              pinned: true,
              automaticallyImplyLeading: false,
              flexibleSpace: const FlexibleSpaceBar(
                title: SectionTitle(text: 'More'),
                centerTitle: false,
                titlePadding: EdgeInsets.only(left: 20, bottom: 16),
              ),
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Text(
                      'SETTINGS',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  _MoreMenuItem(
                    icon: Icons.person_outline,
                    text: 'Account Settings',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AccountSettingsPage(),
                        ),
                      );
                    },
                  ),
                  _MoreMenuItem(
                    icon: Icons.notifications_outlined,
                    text: 'Notification Settings',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationSettingsPage(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text(
                      'INFORMATION',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  _MoreMenuItem(
                    icon: Icons.attach_money,
                    text: 'Pricing',
                    onTap: () => NavigatorService.pushNamed(Routes.plans),
                  ),
                  _MoreMenuItem(
                    icon: Icons.mail_outline,
                    text: 'Contact Us',
                    onTap: () => NavigatorService.pushNamed(Routes.contact),
                  ),
                  _MoreMenuItem(
                    icon: Icons.description_outlined,
                    text: 'Terms of Service',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const TermsOfServicePage(),
                      ),
                    ),
                  ),
                  _MoreMenuItem(
                    icon: Icons.privacy_tip_outlined,
                    text: 'Privacy Policy',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const PrivacyPolicyPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreMenuItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  const _MoreMenuItem({
    required this.icon,
    required this.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.cyanAccent, size: 28),
      title: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 17,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: Colors.grey,
        size: 24,
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      hoverColor: Colors.cyanAccent.withOpacity(0.08),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      enabled: onTap != null,
    );
  }
}
