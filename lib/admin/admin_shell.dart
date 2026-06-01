import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../models/model.dart';
import '../../services/database_helpers.dart';
import '../../utils/theme.dart';
import '../auth/login_screen.dart';

// ═══════════════════════════════════════════════════════════════════════════
// ADMIN SHELL
// ═══════════════════════════════════════════════════════════════════════════
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  static const _labels      = ['Dashboard', 'Verification', 'Users', 'Events'];
  static const _icons       = [Icons.dashboard_outlined, Icons.verified_outlined, Icons.people_outline, Icons.event_outlined];
  static const _activeIcons = [Icons.dashboard,          Icons.verified,          Icons.people,         Icons.event];

  final _pages = const [_Dashboard(), _VerifyPage(), _UsersPage(), _EventsPage()];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    final user   = context.watch<AuthProvider>().currentUser;

    // ── MOBILE: drawer + bottom nav ──────────────────────────────────────
    if (!isWide) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('EventEast Admin'),
          actions: [
            IconButton(icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                onPressed: _logout, tooltip: 'Logout'),
          ],
        ),
        drawer: _MobileDrawer(
          labels: _labels, icons: _icons, activeIcons: _activeIcons,
          selected: _index,
          onSelect: (i) { setState(() => _index = i); Navigator.pop(context); },
          user: user, onLogout: _logout,
        ),
        body: _pages[_index],
      );
    }

    // ── DESKTOP: persistent sidebar ──────────────────────────────────────
    return Scaffold(
      body: Row(children: [
        SizedBox(
          width: 210,
          child: _Sidebar(
            labels: _labels, icons: _icons, activeIcons: _activeIcons,
            selected: _index, onSelect: (i) => setState(() => _index = i),
            user: user, onLogout: _logout,
          ),
        ),
        const VerticalDivider(width: 0),
        Expanded(child: _pages[_index]),
      ]),
    );
  }

  void _logout() async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Keluar?'),
      content: const Text('Yakin ingin logout dari akun Admin?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, minimumSize: const Size(0,0),
              padding: const EdgeInsets.symmetric(horizontal:16, vertical:10)),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Logout'),
        ),
      ],
    ));
    if (ok != true || !mounted) return;
    await context.read<AuthProvider>().logout();
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }
}

// ─── Sidebar ──────────────────────────────────────────────────────────────
class _Sidebar extends StatelessWidget {
  final List<String> labels; final List<IconData> icons, activeIcons;
  final int selected; final ValueChanged<int> onSelect;
  final UserModel? user; final VoidCallback onLogout;
  const _Sidebar({required this.labels, required this.icons, required this.activeIcons,
      required this.selected, required this.onSelect, this.user, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [AppColors.primaryDark, Color(0xFF0B153A)]),
      ),
      child: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 28),
          child: Text('EventEast', style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.3)),
        ),
        ...List.generate(labels.length, (i) => _NavTile(
          label: labels[i], icon: icons[i], activeIcon: activeIcons[i],
          active: selected == i, onTap: () => onSelect(i),
        )),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
          child: Column(children: [
            const Divider(color: Colors.white12, height: 1),
            const SizedBox(height: 12),
            // User card
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                CircleAvatar(radius: 18, backgroundColor: AppColors.accent,
                    child: Text((user?.name ?? 'A')[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(user?.name ?? 'Admin',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  const Text('Administrator', style: TextStyle(color: Color(0xFFB0BDE8), fontSize: 11)),
                ])),
              ]),
            ),
            const SizedBox(height: 10),
            // Logout
            GestureDetector(
              onTap: onLogout,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.error.withOpacity(0.4)),
                ),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.logout_rounded, color: AppColors.error, size: 18),
                  SizedBox(width: 8),
                  Text('Logout', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600, fontSize: 14)),
                ]),
              ),
            ),
          ]),
        ),
      ])),
    );
  }
}

class _MobileDrawer extends StatelessWidget {
  final List<String> labels; final List<IconData> icons, activeIcons;
  final int selected; final ValueChanged<int> onSelect;
  final UserModel? user; final VoidCallback onLogout;
  const _MobileDrawer({required this.labels, required this.icons, required this.activeIcons,
      required this.selected, required this.onSelect, this.user, required this.onLogout});
  @override
  Widget build(BuildContext context) => Drawer(
    backgroundColor: AppColors.primaryDark,
    child: _Sidebar(labels: labels, icons: icons, activeIcons: activeIcons,
        selected: selected, onSelect: onSelect, user: user, onLogout: onLogout),
  );
}

class _NavTile extends StatelessWidget {
  final String label; final IconData icon, activeIcon;
  final bool active; final VoidCallback onTap;
  const _NavTile({required this.label, required this.icon, required this.activeIcon,
      required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: active ? Colors.white.withOpacity(0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: active ? const Border(left: BorderSide(color: AppColors.accent, width: 3)) : null,
      ),
      child: Row(children: [
        Icon(active ? activeIcon : icon,
            color: active ? Colors.white : const Color(0xFFB0BDE8), size: 20),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(fontSize: 14,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? Colors.white : const Color(0xFFB0BDE8))),
      ]),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// DASHBOARD
// ═══════════════════════════════════════════════════════════════════════════
class _Dashboard extends StatefulWidget {
  const _Dashboard();
  @override
  State<_Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<_Dashboard> {
  Map<String, int> _stats = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final db = DatabaseHelper.instance;
    final results = await Future.wait([
      db.countUsersByRole('visitor'),
      db.countUsersByRole('organizer'),
      db.countBannedUsers(),
      db.countAllEvents(),
      db.countEventsByStatus('pending'),
      db.countEventsByStatus('approved'),
      db.countEventsByStatus('rejected'),
      db.countEventsByStatus('revised'),
    ]);
    _stats = {
      'visitors': results[0], 'organizers': results[1], 'banned': results[2],
      'total': results[3], 'pending': results[4], 'approved': results[5],
      'rejected': results[6], 'revised': results[7],
    };
    context.read<EventProvider>().loadAllEvents();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final events = context.watch<EventProvider>().allEvents;
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.accent));

    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Dashboard', style: AppText.h1),
          const SizedBox(height: 16),

          // User stats
          const Text('Users', style: AppText.h3),
          const SizedBox(height: 8),
          _ResponsiveGrid(children: [
            _StatCard('Visitors',   '${_stats['visitors']}',   Icons.person_outline,   AppColors.accent),
            _StatCard('Organizers', '${_stats['organizers']}', Icons.business_outlined, AppColors.info),
            _StatCard('Banned',     '${_stats['banned']}',     Icons.block_outlined,   AppColors.error),
          ]),
          const SizedBox(height: 20),

          // Event stats
          const Text('Events', style: AppText.h3),
          const SizedBox(height: 8),
          _ResponsiveGrid(children: [
            _StatCard('Total',    '${_stats['total']}',    Icons.event,                         AppColors.textBody),
            _StatCard('Approved', '${_stats['approved']}', Icons.check_circle_outline,          AppColors.success),
            _StatCard('Pending',  '${_stats['pending']}',  Icons.hourglass_top_outlined,        AppColors.warning),
            _StatCard('Revised',  '${_stats['revised']}',  Icons.loop_outlined,                 AppColors.info),
            _StatCard('Rejected', '${_stats['rejected']}', Icons.cancel_outlined,               AppColors.error),
          ]),
          const SizedBox(height: 24),

          // Latest events
          const Text('Latest Events', style: AppText.h2),
          const SizedBox(height: 12),
          _EventsTable(events: events.take(8).toList()),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// VERIFY PAGE
// ═══════════════════════════════════════════════════════════════════════════
class _VerifyPage extends StatefulWidget {
  const _VerifyPage();
  @override
  State<_VerifyPage> createState() => _VerifyPageState();
}

class _VerifyPageState extends State<_VerifyPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<EventProvider>().loadReviewQueue());
  }

  @override
  Widget build(BuildContext context) {
    final prov  = context.watch<EventProvider>();
    final queue = prov.reviewQueue;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('Event Verification', style: AppText.h1),
            const SizedBox(width: 10),
            if (queue.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: AppColors.warning,
                    borderRadius: BorderRadius.circular(100)),
                child: Text('${queue.length}', style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
              ),
          ]),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: AppColors.accentLight, borderRadius: BorderRadius.circular(8)),
            child: const Row(children: [
              Icon(Icons.swipe, size: 15, color: AppColors.primary),
              SizedBox(width: 8),
              Text('Swipe kanan = Approve  |  Swipe kiri = Reject',
                  style: TextStyle(fontSize: 12, color: AppColors.primary)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Expanded(
        child: prov.isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
            : queue.isEmpty
                ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.check_circle_outline, size: 56, color: AppColors.success),
                    SizedBox(height: 12),
                    Text('Semua event sudah diverifikasi!', style: AppText.h3),
                    SizedBox(height: 4),
                    Text('Tidak ada event pending atau revised.', style: AppText.caption),
                  ]))
                : RefreshIndicator(
                    color: AppColors.accent,
                    onRefresh: () => prov.loadReviewQueue(),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: queue.length,
                      itemBuilder: (_, i) => _VerifyCard(
                        key: ValueKey(queue[i].id),
                        event: queue[i],
                        onApprove: () => _approve(prov, queue[i]),
                        onReject:  () => _rejectDialog(prov, queue[i]),
                      ),
                    ),
                  ),
      ),
    ]);
  }

  void _approve(EventProvider prov, EventModel event) async {
    await prov.approveEvent(event.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('"${event.title}" diapprove ✓'),
      backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating,
    ));
  }

  void _rejectDialog(EventProvider prov, EventModel event) {
    final noteCtrl = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('Tolak "${event.title}"?'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Berikan alasan penolakan (opsional):'),
        const SizedBox(height: 10),
        TextField(controller: noteCtrl, maxLines: 3,
            decoration: const InputDecoration(hintText: 'Contoh: Kapasitas terlalu kecil...')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error,
              minimumSize: const Size(0,0), padding: const EdgeInsets.symmetric(horizontal:16,vertical:10)),
          onPressed: () async {
            Navigator.pop(context);
            await prov.rejectEvent(event.id!, note: noteCtrl.text);
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('"${event.title}" ditolak'),
              backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating,
            ));
          },
          child: const Text('Tolak Event'),
        ),
      ],
    ));
  }
}

class _VerifyCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onApprove, onReject;
  const _VerifyCard({super.key, required this.event, required this.onApprove, required this.onReject});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('dismiss_${event.id}'),
      background: _swipeBg(Alignment.centerLeft, AppColors.success, Icons.check_circle, 'APPROVE', CrossAxisAlignment.start),
      secondaryBackground: _swipeBg(Alignment.centerRight, AppColors.error, Icons.cancel, 'REJECT', CrossAxisAlignment.end),
      confirmDismiss: (dir) async {
        if (dir == DismissDirection.startToEnd) { onApprove(); }
        else { onReject(); }
        return false; // provider handles removal
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card, borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: event.isRevised ? AppColors.info : AppColors.border,
            width: event.isRevised ? 1.5 : 0.5,
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(event.title, style: AppText.h3, maxLines: 1, overflow: TextOverflow.ellipsis)),
            StatusBadge(event.status),
          ]),
          if (event.isRevised) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppColors.infoLight, borderRadius: BorderRadius.circular(6)),
              child: const Text('Re-submission setelah revisi oleh organizer',
                  style: TextStyle(fontSize: 11, color: AppColors.accent)),
            ),
          ],
          const SizedBox(height: 6),
          _Row2(Icons.person_outline,           event.organizerName),
          _Row2(Icons.calendar_today_outlined,  event.date),
          _Row2(Icons.location_on_outlined,     event.venue),
          _Row2(Icons.people_outline,           '${event.capacity} kapasitas · ${_fmt(event.price)} / tiket'),
          const SizedBox(height: 10),
          Row(children: [
            _Btn2('✕ Reject',  AppColors.errorLight,   const Color(0xFF7A1818), onReject),
            const SizedBox(width: 8),
            _Btn2('✓ Approve', AppColors.successLight, const Color(0xFF064D32), onApprove),
          ]),
        ]),
      ),
    );
  }

  Widget _swipeBg(Alignment align, Color color, IconData icon, String label, CrossAxisAlignment cross) =>
    Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      alignment: align,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: cross, children: [
        Icon(icon, color: Colors.white, size: 26),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
      ]),
    );

  String _fmt(double v) => NumberFormat.currency(locale:'id_ID', symbol:'Rp ', decimalDigits:0).format(v);
}

// ═══════════════════════════════════════════════════════════════════════════
// USERS PAGE — fixed: shows ALL users with status management
// ═══════════════════════════════════════════════════════════════════════════
class _UsersPage extends StatefulWidget {
  const _UsersPage();
  @override
  State<_UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<_UsersPage> {
  List<UserModel> _all = [];
  String _filter = 'All';
  bool _loading  = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    _all = await DatabaseHelper.instance.getAllUsers();
    setState(() => _loading = false);
  }

  List<UserModel> get _filtered => switch (_filter) {
    'Organizer' => _all.where((u) => u.role == 'organizer').toList(),
    'Visitor'   => _all.where((u) => u.role == 'visitor').toList(),
    'Banned'    => _all.where((u) => u.isBanned).toList(),
    _           => _all,
  };

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('User Management', style: AppText.h1),
          const SizedBox(height: 12),
          // Stats row
          Row(children: [
            _MiniCount('Total',     _all.length.toString(),                          AppColors.accent),
            const SizedBox(width: 8),
            _MiniCount('Organizer', '${_all.where((u)=>u.role=="organizer").length}',AppColors.info),
            const SizedBox(width: 8),
            _MiniCount('Visitor',   '${_all.where((u)=>u.role=="visitor").length}',  AppColors.success),
            const SizedBox(width: 8),
            _MiniCount('Banned',    '${_all.where((u)=>u.isBanned).length}',         AppColors.error),
          ]),
          const SizedBox(height: 12),
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All','Visitor','Organizer','Banned'].map((f) {
                final sel = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.accent : AppColors.card,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: sel ? AppColors.accent : AppColors.border),
                      ),
                      child: Text(f, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                          color: sel ? Colors.white : AppColors.textGrey)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ]),
      ),
      Expanded(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
            : _filtered.isEmpty
                ? Center(child: Text('Tidak ada user $_filter', style: AppText.caption))
                : RefreshIndicator(
                    color: AppColors.accent, onRefresh: _load,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) => _UserTile(
                        user: _filtered[i],
                        onStatusChange: (status) async {
                          await DatabaseHelper.instance.updateUserStatus(_filtered[i].id!, status);
                          _load();
                        },
                      ),
                    ),
                  ),
      ),
    ]);
  }
}

class _UserTile extends StatelessWidget {
  final UserModel user;
  final ValueChanged<String> onStatusChange;
  const _UserTile({required this.user, required this.onStatusChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: user.isBanned ? AppColors.error.withOpacity(0.3) : AppColors.border, width: 0.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 20, backgroundColor: _roleColor(user.role).withOpacity(0.15),
            child: Text(user.name[0].toUpperCase(),
                style: TextStyle(color: _roleColor(user.role), fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(user.name, style: AppText.h3),
            Text(user.email, style: AppText.caption),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            _RoleBadge(user.role),
            const SizedBox(height: 4),
            UserStatusBadge(user.status),
          ]),
        ]),
        const SizedBox(height: 10),
        const Divider(),
        const SizedBox(height: 8),
        // Action buttons
        Row(children: [
          if (!user.isActive)
            _ActionBtn('Aktifkan', AppColors.success, Icons.check_circle_outline,
                () => onStatusChange(UserStatus.active)),
          if (user.isActive) ...[
            _ActionBtn('Nonaktifkan', AppColors.warning, Icons.pause_circle_outline,
                () => onStatusChange(UserStatus.inactive)),
            const SizedBox(width: 8),
          ],
          if (!user.isBanned)
            _ActionBtn('Ban', AppColors.error, Icons.block_outlined,
                () => onStatusChange(UserStatus.banned)),
          if (user.isBanned) ...[
            const SizedBox(width: 8),
            _ActionBtn('Unban', AppColors.info, Icons.lock_open_outlined,
                () => onStatusChange(UserStatus.active)),
          ],
        ]),
      ]),
    );
  }

  Color _roleColor(String role) => role == 'organizer' ? AppColors.info : AppColors.accent;
}

// ═══════════════════════════════════════════════════════════════════════════
// ALL EVENTS PAGE
// ═══════════════════════════════════════════════════════════════════════════
class _EventsPage extends StatefulWidget {
  const _EventsPage();
  @override
  State<_EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<_EventsPage> {
  String _filter = 'All';
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<EventProvider>().loadAllEvents());
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<EventProvider>().allEvents;
    final filtered = _filter == 'All'
        ? all
        : all.where((e) => e.status == _filter.toLowerCase()).toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('All Events', style: AppText.h1),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['All','pending','revised','approved','rejected'].map((f) {
              final label = f == 'All' ? 'All' : f[0].toUpperCase() + f.substring(1);
              final sel = _filter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _filter = f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.accent : AppColors.card,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: sel ? AppColors.accent : AppColors.border),
                    ),
                    child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                        color: sel ? Colors.white : AppColors.textGrey)),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(child: _EventsTable(events: filtered)),
      ]),
    );
  }
}

// ─── Shared widgets ────────────────────────────────────────────────────────
class _EventsTable extends StatelessWidget {
  final List<EventModel> events;
  const _EventsTable({required this.events});
  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const Center(child: Text('Tidak ada event', style: AppText.caption));
    }
    return Container(
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
          child: const Row(children: [
            Expanded(flex:3, child: Text('Event',     style: TextStyle(fontSize:11, fontWeight:FontWeight.w600, color:AppColors.textGrey))),
            Expanded(flex:2, child: Text('Organizer', style: TextStyle(fontSize:11, fontWeight:FontWeight.w600, color:AppColors.textGrey))),
            Expanded(flex:2, child: Text('Tanggal',   style: TextStyle(fontSize:11, fontWeight:FontWeight.w600, color:AppColors.textGrey))),
            Expanded(flex:1, child: Text('Genre',     style: TextStyle(fontSize:11, fontWeight:FontWeight.w600, color:AppColors.textGrey))),
            Expanded(flex:2, child: Text('Status',    style: TextStyle(fontSize:11, fontWeight:FontWeight.w600, color:AppColors.textGrey))),
          ]),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: events.length,
            itemBuilder: (_, i) {
              final e = events[i];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5))),
                child: Row(children: [
                  Expanded(flex:3, child: Text(e.title, style: AppText.small.copyWith(fontWeight: FontWeight.w500),
                      maxLines:1, overflow: TextOverflow.ellipsis)),
                  Expanded(flex:2, child: Text(e.organizerName, style: AppText.caption, maxLines:1, overflow: TextOverflow.ellipsis)),
                  Expanded(flex:2, child: Text(e.date, style: AppText.caption)),
                  Expanded(flex:1, child: Text(e.genre, style: AppText.caption, maxLines:1, overflow: TextOverflow.ellipsis)),
                  Expanded(flex:2, child: StatusBadge(e.status)),
                ]),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value; final IconData icon; final Color color;
  const _StatCard(this.label, this.value, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5)),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 20)),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppText.caption),
        Text(value, style: AppText.h2.copyWith(color: color)),
      ]),
    ]),
  );
}

class _ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  const _ResponsiveGrid({required this.children});
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cols = w >= 900 ? 4 : w >= 600 ? 3 : 2;
    return GridView.count(
      crossAxisCount: cols, shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.2,
      children: children,
    );
  }
}

class _MiniCount extends StatelessWidget {
  final String label, value; final Color color;
  const _MiniCount(this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    decoration: BoxDecoration(color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
      Text(label, style: AppText.caption),
    ]),
  ));
}

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge(this.role);
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = role == 'organizer'
        ? (AppColors.infoLight, AppColors.info)
        : (AppColors.accentLight, AppColors.accent);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(100)),
      child: Text(role, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label; final Color color; final IconData icon; final VoidCallback onTap;
  const _ActionBtn(this.label, this.color, this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
      ]),
    ),
  );
}

class _Row2 extends StatelessWidget {
  final IconData icon; final String text;
  const _Row2(this.icon, this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(children: [
      Icon(icon, size: 13, color: AppColors.textGrey),
      const SizedBox(width: 6),
      Expanded(child: Text(text, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis)),
    ]),
  );
}

class _Btn2 extends StatelessWidget {
  final String label; final Color bg, fg; final VoidCallback onTap;
  const _Btn2(this.label, this.bg, this.fg, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(100),
          border: Border.all(color: fg.withOpacity(0.3))),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
    ),
  );
}
