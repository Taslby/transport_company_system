import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../widgets/dashboard_layout.dart';
import '../../widgets/tracking_map.dart' show VehicleTracking;

class CustomerDashboardScreen extends StatelessWidget {
  const CustomerDashboardScreen({required this.user, super.key});

  final AppUser? user;

  static const _customerVehicle = VehicleTracking(
    id: 'customer-track-1',
    truckName: 'Camion Renault T High',
    shipmentId: 'DEL-1001',
    plate: 'FR-847-TK',
    driverName: 'Karim Benali',
    licensePoints: 11,
    currentAddress: 'A6, aire de Beaune-Merceuil, 21200 Beaune',
    origin: 'Paris',
    destination: 'Lyon',
    remainingKilometers: 146,
    deliveryStatus: 'In transit',
    cargo: 'Commande DEL-1001 - Palettes alimentaires',
    estimatedArrival: 'Today 17:40',
    progress: 70,
    speed: 88,
    position: Offset(0.56, 0.46),
    color: Color(0xFF2563EB),
  );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Customer Portal'),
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
              title: 'Customer Portal',
              subtitle: 'Follow shipments, invoices and support requests',
              icon: Icons.inventory_2_outlined,
              user: user,
              stats: const [
                DashboardStat(
                  label: 'Active shipments',
                  value: '7',
                  icon: Icons.inventory_2_outlined,
                  color: Color(0xFF2563EB),
                ),
                DashboardStat(
                  label: 'Delivered this month',
                  value: '36',
                  icon: Icons.verified_outlined,
                  color: Color(0xFF059669),
                ),
                DashboardStat(
                  label: 'Support tickets',
                  value: '2',
                  icon: Icons.support_agent_outlined,
                  color: Color(0xFFDC2626),
                ),
              ],
              actions: [
                DashboardActionItem(
                  title: 'Track shipment progress',
                  subtitle:
                      'Follow shipment status, ETA and delivery progress.',
                  icon: Icons.timeline_outlined,
                  onTap: () => DefaultTabController.of(context).animateTo(1),
                ),
                const DashboardActionItem(
                  title: 'Create transport request',
                  subtitle: 'Book a pickup and define delivery requirements.',
                  icon: Icons.add_road_outlined,
                ),
                const DashboardActionItem(
                  title: 'View invoices',
                  subtitle: 'Review billing history and payment status.',
                  icon: Icons.receipt_long_outlined,
                ),
              ],
            ),
            const _CustomerTrackingTab(vehicle: _customerVehicle),
          ],
        ),
      ),
    );
  }
}

class _CustomerTrackingTab extends StatelessWidget {
  const _CustomerTrackingTab({required this.vehicle});

  final VehicleTracking vehicle;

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
                      'Shipment Tracking',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Follow your delivery progress and estimated arrival.',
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
              Text(
                '${vehicle.shipmentId} - ${vehicle.origin} → ${vehicle.destination}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Driver: ${vehicle.driverName}',
                style: const TextStyle(color: Color(0xFF6B7280)),
              ),

              const SizedBox(height: 16),

              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: vehicle.progress / 100,
                  minHeight: 10,
                  backgroundColor: const Color(0xFFE5E7EB),
                  color: vehicle.color,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                '${vehicle.progress}% completed • ETA: ${vehicle.estimatedArrival}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6B7280),
                ),
              ),

              const SizedBox(height: 20),

              const Divider(),

              const ListTile(
                leading: Icon(Icons.check_circle, color: Color(0xFF059669)),
                title: Text('Shipment created'),
              ),

              const ListTile(
                leading: Icon(Icons.check_circle, color: Color(0xFF059669)),
                title: Text('Driver assigned'),
              ),

              const ListTile(
                leading: Icon(
                  Icons.local_shipping_outlined,
                  color: Color(0xFF2563EB),
                ),
                title: Text('In transit'),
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
