import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../widgets/dashboard_layout.dart';
import '../../widgets/tracking_map.dart' show VehicleTracking;

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({required this.user, super.key});

  final AppUser? user;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final List<_Driver> _drivers = [
    const _Driver(
      id: 'driver-1',
      name: 'Omar Al-Farsi',
      phone: '+971 50 214 7781',
      status: 'Available',
      depot: 'Dubai Logistics Hub',
      vehicle: 'GL-482-AE',
      color: Color(0xFF059669),
    ),
    const _Driver(
      id: 'driver-2',
      name: 'Maya Hassan',
      phone: '+90 532 771 9024',
      status: 'On route',
      depot: 'Istanbul Distribution Center',
      vehicle: 'TR-911-INT',
      color: Color(0xFF2563EB),
    ),
    const _Driver(
      id: 'driver-3',
      name: 'Adam Walker',
      phone: '+44 7700 900245',
      status: 'Available',
      depot: 'London Freight Terminal',
      vehicle: 'UK-327-LN',
      color: Color(0xFF059669),
    ),
  ];

  final List<_Delivery> _deliveries = [
    const _Delivery(
      id: 'DEL-1001',
      customer: 'Atlas Global Trade',
      pickup: 'Dubai',
      destination: 'Riyadh',
      status: 'Unassigned',
      priority: 'High',
      color: Color(0xFFDC2626),
    ),
    const _Delivery(
      id: 'DEL-1002',
      customer: 'Nile Express Logistics',
      pickup: 'Cairo',
      destination: 'Istanbul',
      status: 'Unassigned',
      priority: 'Normal',
      color: Color(0xFF2563EB),
    ),
    const _Delivery(
      id: 'DEL-1003',
      customer: 'Global Retail Group',
      pickup: 'London',
      destination: 'Amsterdam',
      status: 'Planned',
      priority: 'Normal',
      color: Color(0xFF059669),
    ),
  ];

  final List<_Assignment> _assignments = [];
  final List<VehicleTracking> _trackedVehicles = [
    const VehicleTracking(
      id: 'track-1',
      truckName: 'Volvo FH International',
      shipmentId: 'DEL-1001',
      plate: 'GL-482-AE',
      driverName: 'Omar Al-Farsi',
      licensePoints: 11,
      currentAddress: 'Dubai Logistics Hub, UAE',
      origin: 'Dubai',
      destination: 'Riyadh',
      remainingKilometers: 146,
      deliveryStatus: 'In transit',
      cargo: 'Electronics and retail goods',
      estimatedArrival: 'Today 17:40',
      progress: 70,
      speed: 88,
      position: Offset(0.56, 0.46),
      color: Color(0xFF2563EB),
    ),

    const VehicleTracking(
      id: 'track-2',
      truckName: 'Mercedes Actros Global',
      shipmentId: 'DEL-1002',
      plate: 'TR-911-INT',
      driverName: 'Maya Hassan',
      licensePoints: 10,
      currentAddress: 'Istanbul Freight Terminal, Turkey',
      origin: 'Cairo',
      destination: 'Istanbul',
      remainingKilometers: 218,
      deliveryStatus: 'Delay risk',
      cargo: 'Industrial equipment',
      estimatedArrival: 'Today 21:15',
      progress: 48,
      speed: 76,
      position: Offset(0.60, 0.64),
      color: Color(0xFFCA8A04),
    ),

    const VehicleTracking(
      id: 'track-3',
      truckName: 'Scania Streamline',
      shipmentId: 'DEL-1003',
      plate: 'UK-327-LN',
      driverName: 'Adam Walker',
      licensePoints: 12,
      currentAddress: 'Amsterdam Cargo Center, Netherlands',
      origin: 'London',
      destination: 'Amsterdam',
      remainingKilometers: 54,
      deliveryStatus: 'Almost delivered',
      cargo: 'E-commerce packages',
      estimatedArrival: 'Today 15:10',
      progress: 92,
      speed: 82,
      position: Offset(0.35, 0.68),
      color: Color(0xFF059669),
    ),
  ];

  String? _selectedDeliveryId = 'DEL-1001';
  String? _selectedDriverId = 'driver-1';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 9,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Transport Control Center'),
          actions: [
            IconButton(
              tooltip: 'Notifications',
              onPressed: () {},
              icon: const Icon(Icons.notifications_none),
            ),
            const DashboardLogoutButton(),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.dashboard_outlined), text: 'Dashboard'),
              Tab(icon: Icon(Icons.fact_check_outlined), text: 'Requests'),
              Tab(
                icon: Icon(Icons.assignment_turned_in_outlined),
                text: 'Assign',
              ),
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Deliveries'),
              Tab(icon: Icon(Icons.timeline_outlined), text: 'Tracking'),
              Tab(icon: Icon(Icons.local_shipping_outlined), text: 'Vehicles'),
              Tab(icon: Icon(Icons.badge_outlined), text: 'Drivers'),
              Tab(icon: Icon(Icons.groups_2_outlined), text: 'Customers'),
              Tab(icon: Icon(Icons.analytics_outlined), text: 'Reports'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _AdminOverview(
              user: widget.user,
              activeDrivers: _drivers
                  .where((d) => d.status != 'Offline')
                  .length,
              openDeliveries: _deliveries
                  .where((delivery) => delivery.status != 'Delivered')
                  .length,
            ),
            const _RequestsTab(),
            _AssignmentsTab(
              drivers: _drivers,
              deliveries: _deliveries,
              assignments: _assignments,
              selectedDeliveryId: _selectedDeliveryId,
              selectedDriverId: _selectedDriverId,
              onDeliveryChanged: (value) {
                setState(() => _selectedDeliveryId = value);
              },
              onDriverChanged: (value) {
                setState(() => _selectedDriverId = value);
              },
              onAssign: _assignDelivery,
              onAutoAssign: _autoAssignNext,
              onClearAssignments: _clearAssignments,
              onCancelAssignment: _cancelAssignment,
            ),
            _DeliveriesTab(
              deliveries: _deliveries,
              onAdvanceStatus: _advanceDeliveryStatus,
            ),
            _AdminTrackingTab(vehicles: _trackedVehicles),
            const _VehiclesTab(),
            _DriversTab(
              drivers: _drivers,
              onToggleAvailability: _toggleDriverAvailability,
            ),
            const _CustomersTab(),
            const _ReportsTab(),
          ],
        ),
      ),
    );
  }

  void _toggleDriverAvailability(String driverId) {
    setState(() {
      final index = _drivers.indexWhere((driver) => driver.id == driverId);
      final driver = _drivers[index];
      final nextStatus = driver.status == 'Available' ? 'Offline' : 'Available';

      _drivers[index] = driver.copyWith(
        status: nextStatus,
        color: nextStatus == 'Available'
            ? const Color(0xFF059669)
            : const Color(0xFF6B7280),
      );
    });
  }

  void _advanceDeliveryStatus(String deliveryId) {
    setState(() {
      final index = _deliveries.indexWhere(
        (delivery) => delivery.id == deliveryId,
      );
      final delivery = _deliveries[index];
      final nextStatus = switch (delivery.status) {
        'Unassigned' => 'Planned',
        'Planned' => 'In transit',
        'In transit' => 'Delivered',
        _ => 'Delivered',
      };

      _deliveries[index] = delivery.copyWith(
        status: nextStatus,
        color: _deliveryStatusColor(nextStatus),
      );
    });
  }

  void _assignDelivery() {
    final deliveryId = _selectedDeliveryId;
    final driverId = _selectedDriverId;

    if (deliveryId == null || driverId == null) {
      _showMessage('Select a delivery and a driver first.');
      return;
    }

    final delivery = _deliveries.firstWhere((item) => item.id == deliveryId);
    final driver = _drivers.firstWhere((item) => item.id == driverId);

    if (driver.status == 'Offline') {
      _showMessage('${driver.name} is offline. Select an available driver.');
      return;
    }

    if (delivery.status == 'Delivered') {
      _showMessage('${delivery.id} is already delivered.');
      return;
    }

    setState(() {
      final deliveryIndex = _deliveries.indexWhere(
        (item) => item.id == deliveryId,
      );
      final driverIndex = _drivers.indexWhere((item) => item.id == driverId);

      _deliveries[deliveryIndex] = delivery.copyWith(
        status: 'Assigned',
        color: const Color(0xFF2563EB),
      );
      _drivers[driverIndex] = driver.copyWith(
        status: 'Assigned',
        color: const Color(0xFF2563EB),
      );
      _assignments.insert(
        0,
        _Assignment(
          deliveryId: delivery.id,
          driverId: driver.id,
          driverName: driver.name,
          route: '${delivery.pickup} - ${delivery.destination}',
          createdAt: TimeOfDay.now().format(context),
        ),
      );
    });

    _showMessage('${delivery.id} assigned to ${driver.name}.');
  }

  void _autoAssignNext() {
    _Delivery? delivery;
    _Driver? driver;

    for (final item in _deliveries) {
      if (item.status == 'Unassigned' || item.status == 'Planned') {
        delivery = item;
        break;
      }
    }
    for (final item in _drivers) {
      if (item.status == 'Available') {
        driver = item;
        break;
      }
    }

    if (delivery == null || driver == null) {
      _showMessage('No available driver or assignable delivery found.');
      return;
    }

    final selectedDelivery = delivery;
    final selectedDriver = driver;

    setState(() {
      _selectedDeliveryId = selectedDelivery.id;
      _selectedDriverId = selectedDriver.id;
    });
    _assignDelivery();
  }

  void _clearAssignments() {
    setState(() {
      for (final assignment in _assignments) {
        final deliveryIndex = _deliveries.indexWhere(
          (item) => item.id == assignment.deliveryId,
        );
        final driverIndex = _drivers.indexWhere(
          (item) => item.id == assignment.driverId,
        );

        if (deliveryIndex != -1) {
          _deliveries[deliveryIndex] = _deliveries[deliveryIndex].copyWith(
            status: 'Unassigned',
            color: const Color(0xFF6B7280),
          );
        }
        if (driverIndex != -1) {
          _drivers[driverIndex] = _drivers[driverIndex].copyWith(
            status: 'Available',
            color: const Color(0xFF059669),
          );
        }
      }

      _assignments.clear();
    });
    _showMessage('All assignments cleared.');
  }

  void _cancelAssignment(String deliveryId) {
    final assignment = _assignments.firstWhere(
      (item) => item.deliveryId == deliveryId,
    );

    setState(() {
      _assignments.removeWhere((item) => item.deliveryId == deliveryId);

      final deliveryIndex = _deliveries.indexWhere(
        (item) => item.id == deliveryId,
      );
      final driverIndex = _drivers.indexWhere(
        (item) => item.id == assignment.driverId,
      );

      if (deliveryIndex != -1) {
        _deliveries[deliveryIndex] = _deliveries[deliveryIndex].copyWith(
          status: 'Unassigned',
          color: const Color(0xFF6B7280),
        );
      }
      if (driverIndex != -1) {
        _drivers[driverIndex] = _drivers[driverIndex].copyWith(
          status: 'Available',
          color: const Color(0xFF059669),
        );
      }
    });
    _showMessage('Assignment for $deliveryId cancelled.');
  }

  Color _deliveryStatusColor(String status) {
    return switch (status) {
      'Delivered' => const Color(0xFF059669),
      'In transit' => const Color(0xFF2563EB),
      'Planned' => const Color(0xFFCA8A04),
      _ => const Color(0xFF6B7280),
    };
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class _AdminOverview extends StatelessWidget {
  const _AdminOverview({
    required this.user,
    required this.activeDrivers,
    required this.openDeliveries,
  });

  final AppUser? user;
  final int activeDrivers;
  final int openDeliveries;

  @override
  Widget build(BuildContext context) {
    return DashboardBody(
      title: 'Operations Dashboard',
      subtitle: 'Manage users, drivers, deliveries and company operations',
      icon: Icons.admin_panel_settings_outlined,
      user: user,
      stats: [
        const DashboardStat(
          label: 'Pending accounts',
          value: '12',
          icon: Icons.person_add_alt_1_outlined,
          color: Color(0xFF2563EB),
        ),
        DashboardStat(
          label: 'Active drivers',
          value: activeDrivers.toString(),
          icon: Icons.badge_outlined,
          color: const Color(0xFF059669),
        ),
        DashboardStat(
          label: 'Open deliveries',
          value: openDeliveries.toString(),
          icon: Icons.inventory_2_outlined,
          color: const Color(0xFFDC2626),
        ),
      ],
      actions: [
        DashboardActionItem(
          title: 'Review account requests',
          subtitle: 'Approve customer and driver access.',
          icon: Icons.fact_check_outlined,
          onTap: () => DefaultTabController.of(context).animateTo(1),
        ),
        DashboardActionItem(
          title: 'Manage drivers',
          subtitle: 'Update driver availability and assigned vehicles.',
          icon: Icons.badge_outlined,
          onTap: () => DefaultTabController.of(context).animateTo(6),
        ),
        DashboardActionItem(
          title: 'Manage deliveries',
          subtitle: 'Track delivery status and priorities.',
          icon: Icons.inventory_2_outlined,
          onTap: () => DefaultTabController.of(context).animateTo(3),
        ),
        DashboardActionItem(
          title: 'Assign deliveries',
          subtitle: 'Match deliveries with available drivers.',
          icon: Icons.assignment_turned_in_outlined,
          onTap: () => DefaultTabController.of(context).animateTo(2),
        ),
        DashboardActionItem(
          title: 'Shipment tracking',
          subtitle: 'Follow delivery progress without GPS map.',
          icon: Icons.timeline_outlined,
          onTap: () => DefaultTabController.of(context).animateTo(4),
        ),
        DashboardActionItem(
          title: 'Reports overview',
          subtitle: 'Monitor deliveries, incidents and performance.',
          icon: Icons.analytics_outlined,
          onTap: () => DefaultTabController.of(context).animateTo(8),
        ),
      ],
    );
  }
}

class _RequestsTab extends StatelessWidget {
  const _RequestsTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _SectionHeader(
          icon: Icons.fact_check_outlined,
          title: 'Account requests',
          subtitle:
              'Separate customer onboarding from driver access validation.',
        ),
        const SizedBox(height: 20),
        const _RequestGroup(
          title: 'Customer account requests',
          items: [
            _PanelItem(
              title: 'Atlas Global Trade',
              subtitle: 'Company profile submitted - waiting for validation',
              status: 'Pending',
              color: Color(0xFFCA8A04),
            ),
            _PanelItem(
              title: 'Nile Express Logistics',
              subtitle: 'Priority customer request - documents uploaded',
              status: 'Pending',
              color: Color(0xFFCA8A04),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const _RequestGroup(
          title: 'Driver account requests',
          items: [
            _PanelItem(
              title: 'Layla Al-Khatib',
              subtitle: 'License documents uploaded - dispatch review needed',
              status: 'Review',
              color: Color(0xFF2563EB),
            ),
          ],
        ),
      ],
    );
  }
}

class _RequestGroup extends StatelessWidget {
  const _RequestGroup({required this.title, required this.items});

  final String title;
  final List<_PanelItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        ...items.map(
          (item) => _PanelCard(
            item: item,
            primaryActionLabel: 'Approve',
            secondaryActionLabel: 'Reject',
          ),
        ),
      ],
    );
  }
}

class _VehiclesTab extends StatelessWidget {
  const _VehiclesTab();

  static const _vehicles = [
    _Vehicle(
      name: 'Volvo FH International',
      plate: 'GL-482-AE',
      driver: 'Omar Al-Farsi',
      route: 'Dubai - Riyadh',
      status: 'Available',
      capacity: '24 tons',
      color: Color(0xFF059669),
    ),
    _Vehicle(
      name: 'Mercedes Actros Global',
      plate: 'TR-911-INT',
      driver: 'Maya Hassan',
      route: 'Cairo - Istanbul',
      status: 'On route',
      capacity: '26 tons',
      color: Color(0xFF2563EB),
    ),
    _Vehicle(
      name: 'Scania Streamline',
      plate: 'UK-327-LN',
      driver: 'Adam Walker',
      route: 'London - Amsterdam',
      status: 'Maintenance',
      capacity: '22 tons',
      color: Color(0xFFDC2626),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _SectionHeader(
          icon: Icons.local_shipping_outlined,
          title: 'Vehicle management',
          subtitle:
              'Track trucks, assigned drivers, capacity and availability.',
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add_outlined),
            label: const Text('Add vehicle'),
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _vehicles.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isWide ? 3 : 1,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: 330,
              ),
              itemBuilder: (context, index) {
                return _VehicleCard(vehicle: _vehicles[index]);
              },
            );
          },
        ),
      ],
    );
  }
}

class _DriversTab extends StatelessWidget {
  const _DriversTab({
    required this.drivers,
    required this.onToggleAvailability,
  });

  final List<_Driver> drivers;
  final ValueChanged<String> onToggleAvailability;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _SectionHeader(
          icon: Icons.badge_outlined,
          title: 'Driver management',
          subtitle: 'Manage driver profiles, vehicles and availability.',
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.person_add_alt_1_outlined),
            label: const Text('Add driver'),
          ),
        ),
        const SizedBox(height: 20),
        ...drivers.map(
          (driver) => _DriverCard(
            driver: driver,
            onToggleAvailability: () => onToggleAvailability(driver.id),
          ),
        ),
      ],
    );
  }
}

class _DeliveriesTab extends StatelessWidget {
  const _DeliveriesTab({
    required this.deliveries,
    required this.onAdvanceStatus,
  });

  final List<_Delivery> deliveries;
  final ValueChanged<String> onAdvanceStatus;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _SectionHeader(
          icon: Icons.inventory_2_outlined,
          title: 'Delivery management',
          subtitle: 'Track delivery priority, route and execution status.',
        ),
        const SizedBox(height: 20),
        ...deliveries.map(
          (delivery) => _DeliveryCard(
            delivery: delivery,
            onAdvanceStatus: () => onAdvanceStatus(delivery.id),
            onOpenDetails: () => _showDeliveryDetails(context, delivery),
          ),
        ),
      ],
    );
  }

  void _showDeliveryDetails(BuildContext context, _Delivery delivery) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('${delivery.id} details'),
          content: SizedBox(
            width: 430,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailLine(
                  'Delivery info',
                  '${delivery.pickup} -> ${delivery.destination}',
                ),
                _DetailLine('Customer', delivery.customer),
                const _DetailLine('Assigned driver', 'Omar Al-Farsi'),
                const _DetailLine(
                  'Assigned vehicle',
                  'Volvo FH International - GL-482-AE',
                ),
                _DetailLine('Current status', delivery.status),
                const _DetailLine(
                  'Status history',
                  'Created -> Planned -> In transit',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                onAdvanceStatus(delivery.id);
              },
              icon: const Icon(Icons.update_outlined),
              label: const Text('Update status'),
            ),
          ],
        );
      },
    );
  }
}

class _AssignmentsTab extends StatelessWidget {
  const _AssignmentsTab({
    required this.drivers,
    required this.deliveries,
    required this.assignments,
    required this.selectedDeliveryId,
    required this.selectedDriverId,
    required this.onDeliveryChanged,
    required this.onDriverChanged,
    required this.onAssign,
    required this.onAutoAssign,
    required this.onClearAssignments,
    required this.onCancelAssignment,
  });

  final List<_Driver> drivers;
  final List<_Delivery> deliveries;
  final List<_Assignment> assignments;
  final String? selectedDeliveryId;
  final String? selectedDriverId;
  final ValueChanged<String?> onDeliveryChanged;
  final ValueChanged<String?> onDriverChanged;
  final VoidCallback onAssign;
  final VoidCallback onAutoAssign;
  final VoidCallback onClearAssignments;
  final ValueChanged<String> onCancelAssignment;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _SectionHeader(
          icon: Icons.assignment_turned_in_outlined,
          title: 'Delivery assignment',
          subtitle: 'Select a delivery and assign it to a driver.',
        ),
        const SizedBox(height: 20),
        _AssignmentSummary(
          availableDrivers: drivers
              .where((driver) => driver.status == 'Available')
              .length,
          pendingDeliveries: deliveries
              .where(
                (delivery) =>
                    delivery.status == 'Unassigned' ||
                    delivery.status == 'Planned',
              )
              .length,
          activeAssignments: assignments.length,
        ),
        const SizedBox(height: 18),
        _AssignmentResourceSection(
          title: 'Unassigned deliveries',
          icon: Icons.inventory_2_outlined,
          items: deliveries
              .where(
                (delivery) =>
                    delivery.status == 'Unassigned' ||
                    delivery.status == 'Planned',
              )
              .map(
                (delivery) =>
                    '${delivery.id} - ${delivery.customer} - ${delivery.pickup} to ${delivery.destination}',
              )
              .toList(),
          emptyText: 'No unassigned deliveries.',
        ),
        const SizedBox(height: 14),
        _AssignmentResourceSection(
          title: 'Available drivers',
          icon: Icons.badge_outlined,
          items: drivers
              .where((driver) => driver.status == 'Available')
              .map((driver) => '${driver.name} - ${driver.vehicle}')
              .toList(),
          emptyText: 'No available drivers.',
        ),
        const SizedBox(height: 14),
        _AssignmentResourceSection(
          title: 'Available vehicles',
          icon: Icons.local_shipping_outlined,
          items: _VehiclesTab._vehicles
              .where((vehicle) => vehicle.status == 'Available')
              .map((vehicle) => '${vehicle.name} - ${vehicle.plate}')
              .toList(),
          emptyText: 'No available vehicles.',
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: _panelDecoration(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 760;

              return Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: isWide ? 1 : 0,
                    child: _AssignmentDropdown(
                      label: 'Delivery',
                      value: selectedDeliveryId,
                      items: deliveries
                          .map(
                            (delivery) => DropdownMenuItem(
                              value: delivery.id,
                              child: Text(
                                '${delivery.id} - ${delivery.customer}',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: onDeliveryChanged,
                    ),
                  ),
                  SizedBox(width: isWide ? 14 : 0, height: isWide ? 0 : 14),
                  Expanded(
                    flex: isWide ? 1 : 0,
                    child: _AssignmentDropdown(
                      label: 'Driver',
                      value: selectedDriverId,
                      items: drivers
                          .map(
                            (driver) => DropdownMenuItem(
                              value: driver.id,
                              child: Text('${driver.name} - ${driver.status}'),
                            ),
                          )
                          .toList(),
                      onChanged: onDriverChanged,
                    ),
                  ),
                  SizedBox(width: isWide ? 14 : 0, height: isWide ? 0 : 14),
                  SizedBox(
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: onAssign,
                      icon: const Icon(Icons.assignment_turned_in_outlined),
                      label: const Text('Assign delivery'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            OutlinedButton.icon(
              onPressed: onAutoAssign,
              icon: const Icon(Icons.auto_awesome_outlined),
              label: const Text('Auto assign next'),
            ),
            OutlinedButton.icon(
              onPressed: assignments.isEmpty ? null : onClearAssignments,
              icon: const Icon(Icons.cleaning_services_outlined),
              label: const Text('Clear assignments'),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          'Recent assignments',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        if (assignments.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: _panelDecoration(),
            child: const Text(
              'No delivery assignment yet. Create one using the form above.',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          )
        else
          ...assignments.map(
            (assignment) => _AssignmentCard(
              assignment,
              onCancel: () => onCancelAssignment(assignment.deliveryId),
            ),
          ),
      ],
    );
  }
}

class _AdminTrackingTab extends StatelessWidget {
  const _AdminTrackingTab({required this.vehicles});

  final List<VehicleTracking> vehicles;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _SectionHeader(
          icon: Icons.timeline_outlined,
          title: 'Shipment Tracking',
          subtitle:
              'Monitor delivery progress using status, route and estimated arrival.',
        ),
        const SizedBox(height: 20),
        ...vehicles.map((vehicle) => _TrackingStatusCard(vehicle)),
      ],
    );
  }
}

class _TrackingStatusCard extends StatelessWidget {
  const _TrackingStatusCard(this.vehicle);

  final VehicleTracking vehicle;

  @override
  Widget build(BuildContext context) {
    final progress = vehicle.progress / 100;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _CircleIcon(
                icon: Icons.inventory_2_outlined,
                color: vehicle.color,
              ),
              SizedBox(
                width: 280,
                child: _TitleSubtitle(
                  title: '${vehicle.shipmentId} - ${vehicle.truckName}',
                  subtitle: '${vehicle.origin} → ${vehicle.destination}',
                ),
              ),
              _StatusBadge(label: vehicle.deliveryStatus, color: vehicle.color),
              _InfoChip(icon: Icons.person_outline, label: vehicle.driverName),
              _InfoChip(
                icon: Icons.local_shipping_outlined,
                label: vehicle.plate,
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFE5E7EB),
              color: vehicle.color,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${vehicle.progress}% completed • ${vehicle.remainingKilometers} km remaining • ETA: ${vehicle.estimatedArrival}',
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          _TrackingSteps(currentStatus: vehicle.deliveryStatus),
        ],
      ),
    );
  }
}

class _TrackingSteps extends StatelessWidget {
  const _TrackingSteps({required this.currentStatus});

  final String currentStatus;

  @override
  Widget build(BuildContext context) {
    final lower = currentStatus.toLowerCase();

    final activeSteps = lower.contains('delivered')
        ? 4
        : lower.contains('almost')
        ? 3
        : lower.contains('transit') || lower.contains('delay')
        ? 3
        : lower.contains('assigned')
        ? 2
        : 1;

    final steps = [
      ('Created', 'Shipment request registered'),
      ('Assigned', 'Driver and vehicle selected'),
      ('In Transit', 'Delivery is moving'),
      ('Delivered', 'Shipment completed'),
    ];

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              i < activeSteps
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: i < activeSteps
                  ? const Color(0xFF059669)
                  : const Color(0xFF9CA3AF),
            ),
            title: Text(
              steps[i].$1,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(steps[i].$2),
          ),
      ],
    );
  }
}

class _CustomersTab extends StatelessWidget {
  const _CustomersTab();

  static const _customers = [
    _Customer(
      name: 'Global Retail Group',
      status: 'Approved',
      shipments: '7 active shipments',
      contact: 'demo@client.test',
    ),
    _Customer(
      name: 'Atlas Global Trade',
      status: 'Pending onboarding',
      shipments: '2 requested shipments',
      contact: 'ops@atlas.test',
    ),
    _Customer(
      name: 'Nile Express Logistics',
      status: 'Approved',
      shipments: 'Priority account',
      contact: 'dispatch@nord.test',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _SectionHeader(
          icon: Icons.groups_2_outlined,
          title: 'Customer management',
          subtitle: 'Review customer accounts, requests and shipment history.',
        ),
        const SizedBox(height: 20),
        ..._customers.map((customer) => _CustomerCard(customer)),
      ],
    );
  }
}

class _ReportsTab extends StatelessWidget {
  const _ReportsTab();

  @override
  Widget build(BuildContext context) {
    return const _ActionPanel(
      icon: Icons.analytics_outlined,
      title: 'Reports',
      subtitle: 'Review performance, delays, availability and workload.',
      items: [
        _PanelItem(
          title: 'Delivery performance',
          subtitle: '96% on-time delivery across active routes',
          status: 'Healthy',
          color: Color(0xFF059669),
        ),
        _PanelItem(
          title: 'Delays',
          subtitle:
              '2 shipments flagged near Valence and Lyon'
              '2 shipments flagged between Dubai and Istanbul',
          status: 'Delay risk',
          color: Color(0xFFCA8A04),
        ),
        _PanelItem(
          title: 'Vehicle availability',
          subtitle: '2 available, 1 on route, 1 in maintenance',
          status: 'Action',
          color: Color(0xFFDC2626),
        ),
        _PanelItem(
          title: 'Driver workload',
          subtitle: 'Omar and Maya are assigned today; Adam is standby',
          status: 'Balanced',
          color: Color(0xFF2563EB),
        ),
      ],
      primaryActionLabel: 'Open details',
      secondaryActionLabel: 'Export',
    );
  }
}

class _Customer {
  const _Customer({
    required this.name,
    required this.status,
    required this.shipments,
    required this.contact,
  });

  final String name;
  final String status;
  final String shipments;
  final String contact;
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard(this.customer);

  final _Customer customer;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: _panelDecoration(),
      child: ListTile(
        leading: const Icon(Icons.groups_2_outlined, color: Color(0xFF1D4ED8)),
        title: Text(
          customer.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text('${customer.status} - ${customer.shipments}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showCustomerDetails(context),
      ),
    );
  }

  void _showCustomerDetails(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(customer.name),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailLine('Customer info', customer.contact),
                _DetailLine('Shipment history', customer.shipments),
                _DetailLine('Account status', customer.status),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}

class _Driver {
  const _Driver({
    required this.id,
    required this.name,
    required this.phone,
    required this.status,
    required this.depot,
    required this.vehicle,
    required this.color,
  });

  final String id;
  final String name;
  final String phone;
  final String status;
  final String depot;
  final String vehicle;
  final Color color;

  _Driver copyWith({String? status, Color? color}) {
    return _Driver(
      id: id,
      name: name,
      phone: phone,
      status: status ?? this.status,
      depot: depot,
      vehicle: vehicle,
      color: color ?? this.color,
    );
  }
}

class _Delivery {
  const _Delivery({
    required this.id,
    required this.customer,
    required this.pickup,
    required this.destination,
    required this.status,
    required this.priority,
    required this.color,
  });

  final String id;
  final String customer;
  final String pickup;
  final String destination;
  final String status;
  final String priority;
  final Color color;

  _Delivery copyWith({String? status, Color? color}) {
    return _Delivery(
      id: id,
      customer: customer,
      pickup: pickup,
      destination: destination,
      status: status ?? this.status,
      priority: priority,
      color: color ?? this.color,
    );
  }
}

class _Assignment {
  const _Assignment({
    required this.deliveryId,
    required this.driverId,
    required this.driverName,
    required this.route,
    required this.createdAt,
  });

  final String deliveryId;
  final String driverId;
  final String driverName;
  final String route;
  final String createdAt;
}

class _Vehicle {
  const _Vehicle({
    required this.name,
    required this.plate,
    required this.driver,
    required this.status,
    required this.capacity,
    required this.route,
    required this.color,
  });

  final String name;
  final String plate;
  final String driver;
  final String status;
  final String capacity;
  final String route;
  final Color color;
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({required this.driver, required this.onToggleAvailability});

  final _Driver driver;
  final VoidCallback onToggleAvailability;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: Wrap(
        spacing: 18,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _CircleIcon(icon: Icons.badge_outlined, color: driver.color),
          SizedBox(
            width: 260,
            child: _TitleSubtitle(
              title: driver.name,
              subtitle: '${driver.phone} - ${driver.depot}',
            ),
          ),
          _StatusBadge(label: driver.status, color: driver.color),
          _InfoChip(icon: Icons.local_shipping_outlined, label: driver.vehicle),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit driver'),
          ),
          OutlinedButton.icon(
            onPressed: onToggleAvailability,
            icon: const Icon(Icons.sync_outlined),
            label: const Text('Toggle availability'),
          ),
        ],
      ),
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({
    required this.delivery,
    required this.onAdvanceStatus,
    required this.onOpenDetails,
  });

  final _Delivery delivery;
  final VoidCallback onAdvanceStatus;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onOpenDetails,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: _panelDecoration(),
        child: Wrap(
          spacing: 18,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _CircleIcon(
              icon: Icons.inventory_2_outlined,
              color: delivery.color,
            ),
            SizedBox(
              width: 280,
              child: _TitleSubtitle(
                title: '${delivery.id} - ${delivery.customer}',
                subtitle: '${delivery.pickup} -> ${delivery.destination}',
              ),
            ),
            _StatusBadge(label: delivery.status, color: delivery.color),
            _InfoChip(
              icon: Icons.priority_high_outlined,
              label: delivery.priority,
            ),
            OutlinedButton.icon(
              onPressed: onOpenDetails,
              icon: const Icon(Icons.info_outline),
              label: const Text('Details'),
            ),
            FilledButton.icon(
              onPressed: onAdvanceStatus,
              icon: const Icon(Icons.update_outlined),
              label: const Text('Update status'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 126,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssignmentDropdown extends StatelessWidget {
  const _AssignmentDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      items: items,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class _AssignmentResourceSection extends StatelessWidget {
  const _AssignmentResourceSection({
    required this.title,
    required this.icon,
    required this.items,
    required this.emptyText,
  });

  final String title;
  final IconData icon;
  final List<String> items;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF1D4ED8)),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Text(emptyText, style: const TextStyle(color: Color(0xFF6B7280)))
          else
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  item,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AssignmentSummary extends StatelessWidget {
  const _AssignmentSummary({
    required this.availableDrivers,
    required this.pendingDeliveries,
    required this.activeAssignments,
  });

  final int availableDrivers;
  final int pendingDeliveries;
  final int activeAssignments;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 780;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isWide ? 3 : 1,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: isWide ? 3.6 : 5.2,
          children: [
            _AssignmentMetric(
              label: 'Available drivers',
              value: availableDrivers.toString(),
              icon: Icons.badge_outlined,
              color: const Color(0xFF059669),
            ),
            _AssignmentMetric(
              label: 'Pending deliveries',
              value: pendingDeliveries.toString(),
              icon: Icons.inventory_2_outlined,
              color: const Color(0xFFCA8A04),
            ),
            _AssignmentMetric(
              label: 'Active assignments',
              value: activeAssignments.toString(),
              icon: Icons.assignment_turned_in_outlined,
              color: const Color(0xFF2563EB),
            ),
          ],
        );
      },
    );
  }
}

class _AssignmentMetric extends StatelessWidget {
  const _AssignmentMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _panelDecoration(),
      child: Row(
        children: [
          _CircleIcon(icon: icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF111827),
                  ),
                ),
                Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF6B7280)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard(this.assignment, {required this.onCancel});

  final _Assignment assignment;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(
          Icons.assignment_turned_in_outlined,
          color: Color(0xFF059669),
        ),
        title: Text(
          '${assignment.deliveryId} assigned to ${assignment.driverName}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text('${assignment.route} - ${assignment.createdAt}'),
        trailing: OutlinedButton.icon(
          onPressed: onCancel,
          icon: const Icon(Icons.close),
          label: const Text('Cancel'),
        ),
      ),
    );
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.items,
    required this.primaryActionLabel,
    required this.secondaryActionLabel,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<_PanelItem> items;
  final String primaryActionLabel;
  final String secondaryActionLabel;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _SectionHeader(icon: icon, title: title, subtitle: subtitle),
        const SizedBox(height: 20),
        ...items.map(
          (item) => _PanelCard(
            item: item,
            primaryActionLabel: primaryActionLabel,
            secondaryActionLabel: secondaryActionLabel,
          ),
        ),
      ],
    );
  }
}

class _PanelItem {
  const _PanelItem({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.color,
  });

  final String title;
  final String subtitle;
  final String status;
  final Color color;
}

class _PanelCard extends StatelessWidget {
  const _PanelCard({
    required this.item,
    required this.primaryActionLabel,
    required this.secondaryActionLabel,
  });

  final _PanelItem item;
  final String primaryActionLabel;
  final String secondaryActionLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: Wrap(
        spacing: 16,
        runSpacing: 14,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 360,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        item.title,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _StatusBadge(label: item.status, color: item.color),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.subtitle,
                  style: const TextStyle(color: Color(0xFF6B7280)),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$primaryActionLabel: ${item.title}')),
              );
            },
            child: Text(primaryActionLabel),
          ),
          OutlinedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$secondaryActionLabel: ${item.title}')),
              );
            },
            child: Text(secondaryActionLabel),
          ),
        ],
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle});

  final _Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _CircleIcon(
                icon: Icons.local_shipping_outlined,
                color: vehicle.color,
              ),
              const Spacer(),
              _StatusBadge(label: vehicle.status, color: vehicle.color),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            vehicle.name,
            style: const TextStyle(
              color: Color(0xFF111827),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            vehicle.plate,
            style: const TextStyle(
              color: Color(0xFF4B5563),
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          _VehicleMeta(icon: Icons.person_outline, text: vehicle.driver),
          const SizedBox(height: 8),
          _VehicleMeta(icon: Icons.scale_outlined, text: vehicle.capacity),
          const SizedBox(height: 8),
          _VehicleMeta(icon: Icons.route_outlined, text: vehicle.route),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit vehicle'),
              ),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.sync_outlined),
                label: const Text('Toggle availability'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VehicleMeta extends StatelessWidget {
  const _VehicleMeta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF6B7280)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF4B5563)),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _TitleSubtitle extends StatelessWidget {
  const _TitleSubtitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF111827),
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFF6B7280)),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 17, color: const Color(0xFF1D4ED8)),
      label: Text(label),
      side: const BorderSide(color: Color(0xFFE5E7EB)),
      backgroundColor: const Color(0xFFF8FAFC),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: color, size: 28),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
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
                  subtitle,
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

BoxDecoration _panelDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: const Color(0xFFE5E7EB)),
  );
}
