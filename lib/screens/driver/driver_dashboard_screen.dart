import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../widgets/dashboard_layout.dart';

class DriverDashboardScreen extends StatelessWidget {
  const DriverDashboardScreen({required this.user, super.key});

  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Driver Workspace'),
          actions: [
            IconButton(
              tooltip: 'Notifications',
              onPressed: () {},
              icon: const Icon(Icons.notifications_none),
            ),
            const DashboardLogoutButton(),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.dashboard_outlined), text: 'Dashboard'),
              Tab(icon: Icon(Icons.timeline_outlined), text: 'Tracking'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            DashboardBody(
              title: 'Driver Workspace',
              subtitle: 'Track assigned routes and daily delivery activity',
              icon: Icons.local_shipping_outlined,
              user: user,
              stats: const [
                DashboardStat(
                  label: 'Today routes',
                  value: '4',
                  icon: Icons.alt_route_outlined,
                  color: Color(0xFF2563EB),
                ),
                DashboardStat(
                  label: 'Completed stops',
                  value: '18',
                  icon: Icons.task_alt_outlined,
                  color: Color(0xFF059669),
                ),
                DashboardStat(
                  label: 'Open incidents',
                  value: '1',
                  icon: Icons.report_problem_outlined,
                  color: Color(0xFFDC2626),
                ),
              ],
              actions: [
                DashboardActionItem(
                  title: 'Current delivery',
                  subtitle: 'DEL-1001 - Paris to Lyon - ETA Today 17:40.',
                  icon: Icons.inventory_2_outlined,
                  onTap: () => DefaultTabController.of(context).animateTo(1),
                ),
                const DashboardActionItem(
                  title: 'View route sheet',
                  subtitle: 'Open today route details and delivery order.',
                  icon: Icons.alt_route_outlined,
                ),
                const DashboardActionItem(
                  title: 'Update delivery status',
                  subtitle: 'Mark stops as in progress, delivered or delayed.',
                  icon: Icons.update_outlined,
                ),
                const DashboardActionItem(
                  title: 'Report incident',
                  subtitle: 'Notify dispatch about delays or vehicle issues.',
                  icon: Icons.warning_amber_outlined,
                ),
              ],
            ),
            const _DriverTrackingTab(),
          ],
        ),
      ),
    );
  }
}

class _DriverTrackingTab extends StatelessWidget {
  const _DriverTrackingTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Icon(Icons.timeline_outlined, color: Colors.white, size: 28),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delivery Tracking',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Follow your assigned delivery progress and daily route status.',
                      style: TextStyle(color: Color(0xCCEAF2FF)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'DEL-1001 - Paris → Lyon',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Vehicle: TR-482-AA • Customer: Atlas Distribution',
                style: TextStyle(color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: const LinearProgressIndicator(
                  value: 0.70,
                  minHeight: 10,
                  backgroundColor: Color(0xFFE5E7EB),
                  color: Color(0xFF2563EB),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                '70% completed • ETA: Today 17:40',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.check_circle, color: Color(0xFF059669)),
                title: Text('Shipment assigned'),
              ),
              const ListTile(
                leading: Icon(Icons.check_circle, color: Color(0xFF059669)),
                title: Text('Vehicle loaded'),
              ),
              const ListTile(
                leading: Icon(
                  Icons.local_shipping_outlined,
                  color: Color(0xFF2563EB),
                ),
                title: Text('On route'),
              ),
              const ListTile(
                leading: Icon(
                  Icons.radio_button_unchecked,
                  color: Color(0xFF9CA3AF),
                ),
                title: Text('Delivered'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
