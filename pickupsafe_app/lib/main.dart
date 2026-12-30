import 'package:flutter/material.dart';

void main() {
  runApp(const PickupSafeApp());
}

enum UserRole { parent, teacher, driver, admin }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
        UserRole.parent => 'Parent',
        UserRole.teacher => 'Class Teacher',
        UserRole.driver => 'Driver',
        UserRole.admin => 'Admin',
      };
}

class StudentRecord {
  StudentRecord({
    required this.id,
    required this.name,
    required this.className,
    required this.driver,
    required this.pickupTime,
    required this.dropTime,
    required this.status,
  });

  final String id;
  final String name;
  final String className;
  final String driver;
  String pickupTime;
  String dropTime;
  String status; // PICKED, ABSENT, SCHEDULED
}

class AlertItem {
  AlertItem({
    required this.title,
    required this.body,
    required this.time,
    this.acknowledged = false,
  });

  final String title;
  final String body;
  final String time;
  bool acknowledged;
}

class PickupSafeApp extends StatelessWidget {
  const PickupSafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PickupSafe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.dark,
        ),
        fontFamily: 'sans-serif',
      ),
      home: const PickupSafeHome(),
    );
  }
}

class PickupSafeHome extends StatefulWidget {
  const PickupSafeHome({super.key});

  @override
  State<PickupSafeHome> createState() => _PickupSafeHomeState();
}

class _PickupSafeHomeState extends State<PickupSafeHome> {
  int _tabIndex = 0;
  UserRole _role = UserRole.parent;
  bool _incidentMode = false;
  String _searchQuery = '';
  String _timelineStage = 'Scheduled';
  bool _backendOnline = true;

  static const List<String> _stages = <String>[
    'Scheduled',
    'Picked Up',
    'In Transit',
    'Arrived',
    'Dropped Off',
    'Confirmed',
  ];

  final List<StudentRecord> _students = <StudentRecord>[
    StudentRecord(
      id: 'STU-101',
      name: 'Aarav Nair',
      className: 'Grade 4 - B',
      driver: 'Ramesh Kumar',
      pickupTime: '08:15 AM',
      dropTime: '03:25 PM',
      status: 'PICKED',
    ),
    StudentRecord(
      id: 'STU-102',
      name: 'Diya Menon',
      className: 'Grade 4 - B',
      driver: 'Ramesh Kumar',
      pickupTime: '08:20 AM',
      dropTime: '03:30 PM',
      status: 'PICKED',
    ),
    StudentRecord(
      id: 'STU-103',
      name: 'Kabir Sharma',
      className: 'Grade 3 - A',
      driver: 'Suresh Babu',
      pickupTime: '08:25 AM',
      dropTime: '03:35 PM',
      status: 'ABSENT',
    ),
    StudentRecord(
      id: 'STU-104',
      name: 'Ananya Iyer',
      className: 'Grade 2 - C',
      driver: 'Suresh Babu',
      pickupTime: '08:10 AM',
      dropTime: '03:20 PM',
      status: 'SCHEDULED',
    ),
  ];

  final List<AlertItem> _alerts = <AlertItem>[
    AlertItem(
      title: 'Driver En Route',
      body: 'Ramesh Kumar departed depot on Route R-12 for Aarav Nair.',
      time: '08:05 AM',
    ),
    AlertItem(
      title: 'Pickup Verified',
      body: 'Diya Menon boarded safely. Parent, Teacher & Driver notified.',
      time: '08:20 AM',
    ),
  ];

  int get _pickedCount => _students.where((s) => s.status == 'PICKED').length;
  int get _absentCount => _students.where((s) => s.status == 'ABSENT').length;

  List<StudentRecord> get _filteredStudents {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _students;
    return _students
        .where(
          (s) => '${s.name} ${s.className} ${s.driver} ${s.status}'
              .toLowerCase()
              .contains(q),
        )
        .toList();
  }

  void _addAlert(String title, String body) {
    final now = TimeOfDay.now().format(context);
    setState(() {
      _alerts.insert(0, AlertItem(title: title, body: body, time: now));
    });
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Widget _auroraBackground({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _incidentMode
              ? const <Color>[
                  Color(0xFF3B0A10),
                  Color(0xFF5C1118),
                  Color(0xFF1F0A10),
                ]
              : const <Color>[
                  Color(0xFF071A24),
                  Color(0xFF0A2E36),
                  Color(0xFF12183A),
                  Color(0xFF0B1F2A),
                ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            left: -60,
            child: _glowCircle(
              size: 260,
              color: _incidentMode
                  ? const Color(0x55EF4444)
                  : const Color(0x4410B981),
            ),
          ),
          Positioned(
            top: 140,
            right: -90,
            child: _glowCircle(
              size: 280,
              color: _incidentMode
                  ? const Color(0x44F97316)
                  : const Color(0x440EA5E9),
            ),
          ),
          Positioned(
            bottom: -90,
            left: 40,
            child: _glowCircle(
              size: 260,
              color: _incidentMode
                  ? const Color(0x33DC2626)
                  : const Color(0x446366F1),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }

  Widget _glowCircle({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[color, Colors.transparent],
        ),
      ),
    );
  }

  Widget _glassCard({required Widget child, EdgeInsets padding = const EdgeInsets.all(16)}) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: child,
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _incidentMode
                  ? Colors.red.withValues(alpha: 0.25)
                  : const Color(0xFF14B8A6).withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.shield_outlined, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PickupSafe',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${_role.label} • ${_backendOnline ? "Sync Online" : "Offline Mode"}',
                  style: TextStyle(
                    fontSize: 12,
                    color: _backendOnline ? const Color(0xFF5EEAD4) : Colors.amberAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Toggle Incident Mode',
            style: IconButton.styleFrom(
              backgroundColor: _incidentMode
                  ? Colors.redAccent
                  : Colors.white.withValues(alpha: 0.14),
            ),
            onPressed: () {
              setState(() => _incidentMode = !_incidentMode);
              _addAlert(
                _incidentMode ? 'INCIDENT MODE ACTIVE' : 'Incident Mode Cleared',
                'Updated by ${_role.label}. All parties notified.',
              );
              _showToast(_incidentMode ? 'Incident Mode ON' : 'Incident Mode OFF');
            },
            icon: Icon(
              _incidentMode ? Icons.warning_amber_rounded : Icons.notifications_active_outlined,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (_incidentMode) ...[
          _glassCard(
            child: const Row(
              children: [
                Icon(Icons.warning_rounded, color: Colors.redAccent, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'INCIDENT MODE ACTIVE — Uncollected students are prioritized and alerts escalate to Parent, Teacher & Driver.',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: _glassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PICKED UP', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(
                      '$_pickedCount',
                      style: const TextStyle(color: Color(0xFF5EEAD4), fontSize: 32, fontWeight: FontWeight.w800),
                    ),
                    const Text('Confirmed today', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _glassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ABSENT', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(
                      '$_absentCount',
                      style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 32, fontWeight: FontWeight.w800),
                    ),
                    const Text('Marked absent', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Live Tracking Status', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                  Text(_timelineStage, style: const TextStyle(color: Color(0xFF5EEAD4), fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _stages.map((stage) {
                  final active = stage == _timelineStage;
                  return ChoiceChip(
                    label: Text(stage),
                    selected: active,
                    onSelected: (_) {
                      setState(() => _timelineStage = stage);
                      _addAlert('Status: $stage', 'Updated by ${_role.label}. 3-way alert sent.');
                      _showToast('Tracking updated: $stage');
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Switch Active Role', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: UserRole.values.map((role) {
                  return ChoiceChip(
                    label: Text(role.label),
                    selected: _role == role,
                    onSelected: (_) => setState(() => _role = role),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  setState(() => _backendOnline = true);
                  _showToast('Backend tracking sync verified.');
                },
                icon: const Icon(Icons.sync),
                label: const Text('Check Backend Sync'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRosterTab() {
    final students = _filteredStudents;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        TextField(
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Search student, class, driver, or status...',
            hintStyle: const TextStyle(color: Colors.white60),
            prefixIcon: const Icon(Icons.search, color: Colors.white70),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (value) => setState(() => _searchQuery = value),
        ),
        const SizedBox(height: 12),
        for (final student in students) ...[
          _glassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${student.name} (${student.className})',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                    ),
                    Chip(
                      label: Text(student.status, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      backgroundColor: student.status == 'PICKED'
                          ? const Color(0xFF0F766E)
                          : student.status == 'ABSENT'
                              ? const Color(0xFFB91C1C)
                              : const Color(0xFFB45309),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Pickup: ${student.pickupTime}  •  Drop: ${student.dropTime}',
                  style: const TextStyle(color: Color(0xFF5EEAD4), fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Driver: ${student.driver}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          final now = TimeOfDay.now().format(context);
                          setState(() {
                            student.status = 'PICKED';
                            student.pickupTime = now;
                          });
                          _addAlert('Picked Up: ${student.name}', 'Picked at $now • Notified Parent, Teacher & Driver.');
                          _showToast('${student.name} marked PICKED');
                        },
                        child: const Text('Mark Picked'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFFCA5A5),
                          side: const BorderSide(color: Color(0xFFFCA5A5)),
                        ),
                        onPressed: () {
                          setState(() => student.status = 'ABSENT');
                          _addAlert('Absent: ${student.name}', 'Marked absent by ${_role.label}.');
                          _showToast('${student.name} marked ABSENT');
                        },
                        child: const Text('Mark Absent'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildAlertsTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        for (final alert in _alerts) ...[
          _glassCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                alert.acknowledged ? Icons.check_circle : Icons.notifications_active,
                color: alert.acknowledged ? const Color(0xFF5EEAD4) : Colors.amberAccent,
              ),
              title: Text(alert.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              subtitle: Text('${alert.body}\n${alert.time}', style: const TextStyle(color: Colors.white70)),
              isThreeLine: true,
              trailing: TextButton(
                onPressed: () {
                  setState(() => alert.acknowledged = true);
                  _showToast('Alert acknowledged');
                },
                child: Text(alert.acknowledged ? 'Done' : 'Ack'),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _buildDashboardTab(),
      _buildRosterTab(),
      _buildAlertsTab(),
    ];

    return Scaffold(
      body: _auroraBackground(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: pages[_tabIndex]),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Live'),
          NavigationDestination(icon: Icon(Icons.search_outlined), selectedIcon: Icon(Icons.search), label: 'Roster'),
          NavigationDestination(icon: Icon(Icons.notifications_outlined), selectedIcon: Icon(Icons.notifications), label: 'Alerts'),
        ],
      ),
    );
  }
}
