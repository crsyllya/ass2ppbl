import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../models/model.dart';
import '../../utils/theme.dart';
import '../auth/login_screen.dart';

// ═════════════════════════════════════════════════════════════════════════════
// VISITOR SHELL
// ═════════════════════════════════════════════════════════════════════════════
class VisitorShell extends StatefulWidget {
  const VisitorShell({super.key});
  @override
  State<VisitorShell> createState() => _VisitorShellState();
}

class _VisitorShellState extends State<VisitorShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final pages = [
      VisitorHomePage(user: user),
      VisitorTicketsPage(user: user),
      VisitorProfilePage(user: user),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined),              selectedIcon: Icon(Icons.home),                label: 'Home'),
          NavigationDestination(icon: Icon(Icons.confirmation_number_outlined), selectedIcon: Icon(Icons.confirmation_number), label: 'Tickets'),
          NavigationDestination(icon: Icon(Icons.person_outline),              selectedIcon: Icon(Icons.person),              label: 'Profile'),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// VISITOR HOME PAGE
// ═════════════════════════════════════════════════════════════════════════════
class VisitorHomePage extends StatefulWidget {
  final UserModel? user;
  const VisitorHomePage({super.key, this.user});
  @override
  State<VisitorHomePage> createState() => _VisitorHomePageState();
}

class _VisitorHomePageState extends State<VisitorHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<EventProvider>().loadApproved());
  }

  @override
  Widget build(BuildContext context) {
    final prov   = context.watch<EventProvider>();
    final events = prov.approvedEvents;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        color: AppColors.accent,
        onRefresh: () => prov.loadApproved(),
        child: CustomScrollView(slivers: [
          // Hero header
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primary],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 52, 20, 28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('EventEast', style: TextStyle(
                        color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                    Text('Hai, ${widget.user?.name ?? 'User'}!',
                        style: const TextStyle(color: Colors.white60, fontSize: 13)),
                  ]),
                  CircleAvatar(
                    backgroundColor: Colors.white24,
                    child: Text((widget.user?.name ?? 'U')[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ]),
                const SizedBox(height: 14),
                if (events.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Text('Featured Tonight',
                        style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                  const SizedBox(height: 8),
                  Text(events.first.title, style: const TextStyle(
                      color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700, height: 1.2)),
                  Text('${events.first.venue} · ${events.first.date}',
                      style: const TextStyle(color: Colors.white60, fontSize: 13)),
                ],
              ]),
            ),
          ),

          // Section title
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text('Upcoming Events', style: AppText.h2),
            ),
          ),

          // Event list — hanya approved
          prov.isLoading
              ? const SliverToBoxAdapter(
                  child: Center(child: Padding(padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(color: AppColors.accent))))
              : events.isEmpty
                  ? const SliverToBoxAdapter(
                      child: Center(child: Padding(padding: EdgeInsets.all(32),
                          child: Text('Belum ada event tersedia', style: AppText.caption))))
                  : SliverList(delegate: SliverChildBuilderDelegate(
                      (_, i) => _EventTile(
                        event: events[i],
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                            builder: (_) => EventDetailPage(event: events[i], user: widget.user))),
                      ),
                      childCount: events.length,
                    )),

          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ]),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// EVENT DETAIL PAGE
// ═════════════════════════════════════════════════════════════════════════════
class EventDetailPage extends StatelessWidget {
  final EventModel event;
  final UserModel? user;
  const EventDetailPage({super.key, required this.event, this.user});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(children: [
        CustomScrollView(slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.primaryDark,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 80, 16, 20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end, children: [
                    _Badge(event.genre),
                    const SizedBox(height: 6),
                    Text(event.title, style: const TextStyle(
                        color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                    Text(event.organizerName,
                        style: const TextStyle(color: Colors.white60, fontSize: 13)),
                  ]),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _InfoRow(Icons.calendar_today_outlined, 'Tanggal', event.date),
                const Divider(height: 20),
                _InfoRow(Icons.location_on_outlined,    'Lokasi', event.venue),
                const Divider(height: 20),
                _InfoRow(Icons.people_outline,          'Kapasitas', '${event.capacity} orang'),
                const Divider(height: 20),
                _InfoRow(Icons.confirmation_number_outlined, 'Harga Tiket', fmt.format(event.price)),
                const SizedBox(height: 20),
                const Text('Tentang Event', style: AppText.h2),
                const SizedBox(height: 8),
                Text(event.description, style: AppText.body),
              ]),
            ),
          ),
        ]),

        // Bottom buy button
        Positioned(left: 0, right: 0, bottom: 0, child: Container(
          padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).padding.bottom + 14),
          decoration: const BoxDecoration(
            color: AppColors.card,
            border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
          ),
          child: Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Harga mulai dari', style: AppText.caption),
              Text(fmt.format(event.price),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.accent)),
            ]),
            const Spacer(),
            SizedBox(
              width: 150,
              child: ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => CheckoutPage(event: event, user: user))),
                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 46)),
                child: const Text('Beli Tiket', style: AppText.button),
              ),
            ),
          ]),
        )),
      ]),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// CHECKOUT PAGE
// ═════════════════════════════════════════════════════════════════════════════
class CheckoutPage extends StatefulWidget {
  final EventModel event;
  final UserModel? user;
  const CheckoutPage({super.key, required this.event, this.user});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  int _qty = 1;
  bool _loading = false;
  final fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  double get _total => widget.event.price * _qty;

  Future<void> _bayar() async {
    if (widget.user == null) return;
    setState(() => _loading = true);

    final ticket = await context.read<TicketProvider>().buyTicket(
      eventId:       widget.event.id!,
      userId:        widget.user!.id!,
      eventTitle:    widget.event.title,
      eventDate:     widget.event.date,
      quantity:      _qty,
      pricePerTicket: widget.event.price,
      eventVenue: '',
    );

    setState(() => _loading = false);
    if (!mounted) return;

    // Tampilkan sukses
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.check_circle_outline, color: AppColors.success, size: 56),
          const SizedBox(height: 12),
          const Text('Pembayaran Berhasil!', style: AppText.h2, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(fmt.format(ticket.totalPrice),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.accent),
              textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text('Order: ${ticket.orderCode}', style: AppText.caption, textAlign: TextAlign.center),
        ]),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
            child: const Text('Kembali ke Home'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Event summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card, borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF0FF), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.music_note, color: AppColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.event.title, style: AppText.h3, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${widget.event.date} · ${widget.event.venue}', style: AppText.caption),
              ])),
            ]),
          ),
          const SizedBox(height: 20),

          // Qty selector
          const Text('Jumlah Tiket', style: AppText.h2),
          const SizedBox(height: 12),
          Row(children: [
            GestureDetector(
              onTap: () { if (_qty > 1) setState(() => _qty--); },
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.remove, size: 18),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('$_qty', style: AppText.h2),
            ),
            GestureDetector(
              onTap: () { if (_qty < 10) setState(() => _qty++); },
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add, size: 18, color: Colors.white),
              ),
            ),
          ]),
          const SizedBox(height: 24),

          // Price breakdown
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card, borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
            child: Column(children: [
              _PriceRow('Harga tiket', fmt.format(widget.event.price)),
              _PriceRow('Jumlah', 'x $_qty'),
              const Divider(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Total', style: AppText.h3),
                Text(fmt.format(_total),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.accent)),
              ]),
            ]),
          ),
          const SizedBox(height: 32),

          ElevatedButton(
            onPressed: _loading ? null : _bayar,
            child: _loading
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text('Bayar ${fmt.format(_total)}', style: AppText.button),
          ),
        ]),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// MY TICKETS PAGE
// ═════════════════════════════════════════════════════════════════════════════
class VisitorTicketsPage extends StatefulWidget {
  final UserModel? user;
  const VisitorTicketsPage({super.key, this.user});
  @override
  State<VisitorTicketsPage> createState() => _VisitorTicketsPageState();
}

class _VisitorTicketsPageState extends State<VisitorTicketsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.user?.id != null)
        context.read<TicketProvider>().loadMyTickets(widget.user!.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov    = context.watch<TicketProvider>();
    final tickets = prov.myTickets;
    final fmt     = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('My Tickets')),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
          : tickets.isEmpty
              ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.confirmation_number_outlined, size: 56, color: AppColors.textGrey),
                  SizedBox(height: 12),
                  Text('Belum ada tiket', style: AppText.h3),
                  Text('Beli tiket event favoritmu!', style: AppText.caption),
                ]))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tickets.length,
                  itemBuilder: (_, i) {
                    final t = tickets[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark, borderRadius: BorderRadius.circular(12)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(t.eventTitle,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
                              maxLines: 1, overflow: TextOverflow.ellipsis)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.approvedBg, borderRadius: BorderRadius.circular(100)),
                            child: Text('Valid', style: TextStyle(
                                color: AppColors.approvedBg, fontSize: 11, fontWeight: FontWeight.w600)),
                          ),
                        ]),
                        const SizedBox(height: 4),
                        Text(t.eventDate, style: const TextStyle(color: Colors.white60, fontSize: 13)),
                        const Divider(color: Colors.white24, height: 16),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('${t.quantity}x tiket', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                          Text(fmt.format(t.totalPrice),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                        ]),
                        const SizedBox(height: 4),
                        Text('Order: ${t.orderCode}',
                            style: const TextStyle(color: Colors.white38, fontSize: 11, fontFamily: 'monospace')),
                      ]),
                    );
                  },
                ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// PROFILE PAGE
// ═════════════════════════════════════════════════════════════════════════════
class VisitorProfilePage extends StatelessWidget {
  final UserModel? user;
  const VisitorProfilePage({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 40, backgroundColor: AppColors.accent,
            child: Text((user?.name ?? 'U')[0].toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 16),
          Text(user?.name  ?? 'User',  style: AppText.h2),
          Text(user?.email ?? 'email', style: AppText.caption),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEBF0FF), borderRadius: BorderRadius.circular(100)),
            child: Text(user?.role ?? 'visitor',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13)),
          ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 16),

          // Logout button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
                  title: const Text('Keluar?'),
                  content: const Text('Yakin ingin logout?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Logout'),
                    ),
                  ],
                ));
                if (ok != true || !context.mounted) return;
                await context.read<AuthProvider>().logout();
                Navigator.pushAndRemoveUntil(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
              },
              icon: const Icon(Icons.logout_rounded, color: AppColors.error),
              label: const Text('Logout', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── Shared widgets ────────────────────────────────────────────────────────
class _EventTile extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;
  const _EventTile({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFEBF0FF), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.music_note, color: AppColors.accent),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(event.title, style: AppText.h3, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text('${event.date} · ${event.venue}', style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(fmt.format(event.price),
                style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600, fontSize: 13)),
          ])),
          _Badge(event.genre),
        ]),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  const _Badge(this.text);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
        color: const Color(0xFFEBF0FF), borderRadius: BorderRadius.circular(100)),
    child: Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
  );
}

class _InfoRow extends StatelessWidget {
  final IconData icon; final String label, value;
  const _InfoRow(this.icon, this.label, this.value);
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          color: const Color(0xFFEBF0FF), borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, size: 18, color: AppColors.accent),
    ),
    const SizedBox(width: 12),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppText.caption),
      Text(value, style: AppText.h3),
    ]),
  ]);
}

class _PriceRow extends StatelessWidget {
  final String label, value;
  const _PriceRow(this.label, this.value);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: AppText.caption),
      Text(value, style: AppText.body),
    ]),
  );
}