import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../data/datasources/local/favorites_service.dart';
import '../../../services/notification_service.dart';
import '../../../services/rating_service.dart';
import '../onboarding/onboarding_screen.dart';
import '../leagues/leagues_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_of_service_screen.dart';
import '../live_tv/live_tv_screen.dart';
import '../predictions/predictions_screen.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  final FavoritesService _favoritesService = FavoritesService();
  bool _notificationsEnabled = true;
  bool _lineupAlertsEnabled = true;
  bool _kickoffAlertsEnabled = true;
  bool _goalAlertsEnabled = true;
  bool _aiDigestEnabled = true;

  @override
  void initState() {
    super.initState();
    _notificationsEnabled = _favoritesService.areNotificationsEnabled();
    _lineupAlertsEnabled = _favoritesService.areLineupAlertsEnabled();
    _kickoffAlertsEnabled = _favoritesService.areKickoffAlertsEnabled();
    _goalAlertsEnabled = _favoritesService.areGoalAlertsEnabled();
    _aiDigestEnabled = _favoritesService.areAiDigestAlertsEnabled();
  }

  Future<void> _rateApp() async {
    RatingService().showRatingDialog(context, force: true);
  }

  Future<void> _openTelegramChannel() async {
    final uri = Uri.parse(ApiConstants.telegramChannelUrl);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Opening Telegram channel...')),
          );
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/app_logo.png',
                width: 28,
                height: 28,
              ),
            ),
            const SizedBox(width: 10),
            const Text('More', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: ListView(
        children: [
          // ── App Brand Card ───────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            alignment: Alignment.center,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: 76,
                      height: 76,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'GoalPulse',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
                const SizedBox(height: 4),
                const Text(
                  'v1.0.0 · Real-time Scores, AI Predictions & Stats',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),

          // ── Football Hub ─────────────────────────────────────────────────
          _buildSectionHeader('Competitions & Broadcasts'),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF00D084).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.smart_toy_rounded, color: Color(0xFF00D084), size: 20),
            ),
            title: Row(
              children: [
                const Text('AI Match Forecasts'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00D084),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'NEW',
                    style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            subtitle: const Text('Statistical score forecasts, xG models & tactical breakdown'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PredictionsScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.emoji_events, color: AppColors.primary),
            title: const Text('Leagues & Standings'),
            subtitle: const Text('Premier League, Champions League, La Liga, Serie A'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LeaguesScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.live_tv, color: AppColors.primary),
            title: const Text('TV Guide & Highlights'),
            subtitle: const Text('Official broadcast schedules and match clip summaries'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LiveTvScreen()),
            ),
          ),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFF0088CC),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 16),
            ),
            title: const Text('GoalPulse Football Community'),
            subtitle: const Text('Join our community for live match discussions & news'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF0088CC).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF0088CC)),
              ),
              child: const Text(
                'JOIN',
                style: TextStyle(
                  color: Color(0xFF0088CC),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            onTap: _openTelegramChannel,
          ),

          // ── Club Preferences ─────────────────────────────────────────────
          _buildSectionHeader('Preferences & Clubs'),
          ListTile(
            leading: const Icon(Icons.favorite, color: AppColors.primary),
            title: const Text('Manage Followed Clubs'),
            subtitle: const Text('Add, remove or customize your favourite clubs'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OnboardingScreen(isInitialLaunch: false)),
            ),
          ),

          // ── Push Notification Settings ───────────────────────────────────
          _buildSectionHeader('Push Notifications'),
          SwitchListTile(
            title: const Text('Match & News Alerts'),
            subtitle: const Text('Receive background alerts even when app is closed'),
            value: _notificationsEnabled,
            activeColor: AppColors.primary,
            onChanged: (val) async {
              setState(() => _notificationsEnabled = val);
              final messenger = ScaffoldMessenger.of(context);
              await _favoritesService.setNotificationsEnabled(val);
              await NotificationService().syncUserTopicSubscriptions();
              if (!mounted) return;
              messenger.showSnackBar(
                SnackBar(
                  content: Text(val ? 'Notifications enabled' : 'Notifications muted'),
                  duration: const Duration(seconds: 2),
                  backgroundColor: AppColors.secondary,
                ),
              );
            },
          ),
          if (_notificationsEnabled) ...[
            SwitchListTile(
              title: const Text('Lineups Announced Alerts', style: TextStyle(fontSize: 14)),
              subtitle: const Text('Alert ~45m before kickoff when starting XIs drop', style: TextStyle(fontSize: 12)),
              value: _lineupAlertsEnabled,
              activeColor: AppColors.primary,
              onChanged: (val) async {
                setState(() => _lineupAlertsEnabled = val);
                await _favoritesService.setLineupAlertsEnabled(val);
              },
            ),
            SwitchListTile(
              title: const Text('Match Kickoff Reminders', style: TextStyle(fontSize: 14)),
              subtitle: const Text('Alert right before your clubs kick off', style: TextStyle(fontSize: 12)),
              value: _kickoffAlertsEnabled,
              activeColor: AppColors.primary,
              onChanged: (val) async {
                setState(() => _kickoffAlertsEnabled = val);
                await _favoritesService.setKickoffAlertsEnabled(val);
              },
            ),
            SwitchListTile(
              title: const Text('Live Goal Alerts', style: TextStyle(fontSize: 14)),
              subtitle: const Text('Instant score & goal updates', style: TextStyle(fontSize: 12)),
              value: _goalAlertsEnabled,
              activeColor: AppColors.primary,
              onChanged: (val) async {
                setState(() => _goalAlertsEnabled = val);
                await _favoritesService.setGoalAlertsEnabled(val);
              },
            ),
            SwitchListTile(
              title: const Text('Daily Top AI Match Forecast', style: TextStyle(fontSize: 14)),
              subtitle: const Text('High-confidence match forecasts & tactical alerts', style: TextStyle(fontSize: 12)),
              value: _aiDigestEnabled,
              activeColor: AppColors.primary,
              onChanged: (val) async {
                setState(() => _aiDigestEnabled = val);
                await _favoritesService.setAiDigestAlertsEnabled(val);
                await NotificationService().syncUserTopicSubscriptions();
              },
            ),
          ],

          // ── App Settings & Support ───────────────────────────────────────
          _buildSectionHeader('Support & Legal'),
          ListTile(
            title: const Text('Rate App'),
            subtitle: const Text('Enjoying the app? Rate us on Google Play'),
            trailing: const Icon(Icons.star, color: Colors.amber),
            onTap: _rateApp,
          ),
          ListTile(
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
            ),
          ),
          ListTile(
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TermsOfServiceScreen()),
            ),
          ),
          ListTile(
            title: const Text('About GoalPulse'),
            subtitle: const Text('Version 1.0.3 · Fast Real-Time Feeds'),
            trailing: const Icon(Icons.info_outline),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'GoalPulse',
                applicationVersion: '1.0.3',
                applicationIcon: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset('assets/images/app_logo.png', width: 48, height: 48),
                ),
                children: [
                  const Text('Your ultimate football companion for live scores, fixtures, lineups, statistics, breaking news and streaming guides.'),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.secondary,
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12),
      ),
    );
  }
}
