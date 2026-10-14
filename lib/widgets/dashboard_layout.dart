import 'package:flutter/material.dart';

import '../models/app_user.dart';

class DashboardLayout extends StatelessWidget {
  const DashboardLayout({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.user,
    required this.stats,
    required this.actions,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final AppUser? user;
  final List<DashboardStat> stats;
  final List<DashboardActionItem> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          const DashboardLogoutButton(),
        ],
      ),
      body: DashboardBody(
        title: title,
        subtitle: subtitle,
        icon: icon,
        user: user,
        stats: stats,
        actions: actions,
      ),
    );
  }
}

class DashboardLogoutButton extends StatelessWidget {
  const DashboardLogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 520;

    void logout() {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }

    if (isCompact) {
      return IconButton(
        tooltip: 'Se deconnecter',
        onPressed: logout,
        icon: const Icon(Icons.logout),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: TextButton.icon(
        onPressed: logout,
        icon: const Icon(Icons.logout, size: 18),
        label: const Text('Logout'),
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFF1D4ED8),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class DashboardBody extends StatelessWidget {
  const DashboardBody({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.user,
    required this.stats,
    required this.actions,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final AppUser? user;
  final List<DashboardStat> stats;
  final List<DashboardActionItem> actions;

  @override
  Widget build(BuildContext context) {
    final displayName = user?.fullName ?? 'User';

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _DashboardHeader(
          title: title,
          subtitle: subtitle,
          icon: icon,
          displayName: displayName,
          companyName: user?.companyName ?? 'Transport Company',
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 760;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: stats.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isWide ? 3 : 1,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: 128,
              ),
              itemBuilder: (context, index) {
                return _StatCard(stat: stats[index]);
              },
            );
          },
        ),
        const SizedBox(height: 24),
        Text(
          'Quick actions',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        ...actions.map(_ActionTile.new),
      ],
    );
  }
}

class DashboardStat {
  const DashboardStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class DashboardActionItem {
  const DashboardActionItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.displayName,
    required this.companyName,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String displayName;
  final String companyName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF10213F),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$subtitle - $displayName / $companyName',
                  style: const TextStyle(
                    color: Color(0xCCEAF2FF),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final DashboardStat stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(stat.icon, color: stat.color, size: 28),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stat.value,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                stat.label,
                style: const TextStyle(color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile(this.action);

  final DashboardActionItem action;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: ListTile(
        leading: Icon(action.icon, color: const Color(0xFF1D4ED8)),
        title: Text(
          action.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(action.subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: action.onTap,
      ),
    );
  }
}
