import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../models/model.dart';
import '../../utils/theme.dart';
import '../auth/login_screen.dart';

// ═══════════════════════════════════════════════════════════════════════════
// ORGANIZER SHELL
// ═══════════════════════════════════════════════════════════════════════════
class OrganizerShell extends StatefulWidget {
  const OrganizerShell({super.key});
  @override
  State<OrganizerShell> createState() => _OrganizerShellState();
}

class _OrganizerShellState extends State<OrganizerShell> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    return Scaffold(
      body: [OrganizerHomePage(user: user), OrganizerMyEventsPage(user: user)][_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.event_outlined), selectedIcon: Icon(Icons.event), label: 'My Events'),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// HOME
// ═══════════════════════════════════════════════════════════════════════════
class OrganizerHomePage extends StatefulWidget {
  final UserModel? user;
  const OrganizerHomePage({super.key, this.user});
  @override State<OrganizerHomePage> createState() => _OrganizerHomePageState();
}

class _OrganizerHomePageState extends State<OrganizerHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.user?.id != null) context.read<EventProvider>().loadMyEvents(widget.user!.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov    = context.watch<EventProvider>();
    final events  = prov.myEvents;
    final pending = prov.myPendingEvents.length + prov.myRevisedEvents.length;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        color: AppColors.accent,
        onRefresh: () => prov.loadMyEvents(widget.user!.id!),
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(child: Container(
            decoration: const BoxDecoration(gradient: LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primary],
                begin: Alignment.topLeft, end: Alignment.bottomRight)),
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Good morning', style: TextStyle(color: Colors.white60, fontSize: 13)),
                  Text(widget.user?.name ?? 'Organizer', style: const TextStyle(
                      color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ])),
                _LogoutBtn(onTap: () => _logout(context)),
              ]),
              if (pending > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: Row(children: [
                    const Icon(Icons.hourglass_top_outlined, color: Colors.amber, size: 15),
                    const SizedBox(width: 8),
                    Text('$pending event sedang menunggu review Admin',
                        style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ]),
                ),
              ],
              const SizedBox(height: 16),
              // Stats row
              Row(children: [
                _HeaderStat('Events', events.length.toString()),
                _HeaderStat('Approved', prov.myApprovedEvents.length.toString()),
                _HeaderStat('Pending', pending.toString()),
                _HeaderStat('Rejected', prov.myRejectedEvents.length.toString()),
              ]),
            ]),
          )),

          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Row(children: [
              const Text('My Events', style: AppText.h2),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => CreateEventPage(user: widget.user))),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('New'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(0,36),
                    padding: const EdgeInsets.symmetric(horizontal: 14)),
              ),
            ]),
          )),

          events.isEmpty
              ? SliverToBoxAdapter(child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(child: Column(children: [
                    const Icon(Icons.event_outlined, size: 48, color: AppColors.textGrey),
                    const SizedBox(height: 8),
                    const Text('Belum ada event', style: AppText.caption),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => CreateEventPage(user: widget.user))),
                      child: const Text('Buat Event Pertama'),
                    ),
                  ])),
                ))
              : SliverList(delegate: SliverChildBuilderDelegate(
                  (_, i) => _OrgEventTile(event: events[i]),
                  childCount: events.length)),

          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ]),
      ),
    );
  }

  void _logout(BuildContext ctx) async {
    final ok = await showDialog<bool>(context: ctx, builder: (_) => AlertDialog(
      title: const Text('Keluar?'), content: const Text('Yakin ingin logout?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error,
              minimumSize: const Size(0,0), padding: const EdgeInsets.symmetric(horizontal:16,vertical:10)),
          onPressed: () => Navigator.pop(ctx, true), child: const Text('Logout')),
      ],
    ));
    if (ok != true || !ctx.mounted) return;
    await ctx.read<AuthProvider>().logout();
    Navigator.pushAndRemoveUntil(ctx,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// MY EVENTS PAGE
// ═══════════════════════════════════════════════════════════════════════════
class OrganizerMyEventsPage extends StatefulWidget {
  final UserModel? user;
  const OrganizerMyEventsPage({super.key, this.user});
  @override State<OrganizerMyEventsPage> createState() => _OrganizerMyEventsPageState();
}

class _OrganizerMyEventsPageState extends State<OrganizerMyEventsPage> {
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.user?.id != null) context.read<EventProvider>().loadMyEvents(widget.user!.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<EventProvider>();
    final events = switch (_filter) {
      'Pending'  => prov.myPendingEvents,
      'Revised'  => prov.myRevisedEvents,
      'Approved' => prov.myApprovedEvents,
      'Rejected' => prov.myRejectedEvents,
      _          => prov.myEvents,
    };

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('My Events')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => CreateEventPage(user: widget.user))),
        icon: const Icon(Icons.add), label: const Text('New Event'),
        backgroundColor: AppColors.accent,
      ),
      body: Column(children: [
        // Filter chips
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: ['All','Pending','Revised','Approved','Rejected'].map((f) {
              final sel = _filter == f;
              return Padding(padding: const EdgeInsets.only(right: 8), child: GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.accent : AppColors.card,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: sel ? AppColors.accent : AppColors.border),
                  ),
                  child: Text(f, style: TextStyle(fontSize: 13,
                      fontWeight: FontWeight.w500, color: sel ? Colors.white : AppColors.textGrey)),
                ),
              ));
            }).toList()),
          ),
        ),
        Expanded(
          child: prov.isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
              : events.isEmpty
                  ? Center(child: Text('Tidak ada event $_filter', style: AppText.caption))
                  : RefreshIndicator(
                      color: AppColors.accent,
                      onRefresh: () => prov.loadMyEvents(widget.user!.id!),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                        itemCount: events.length,
                        itemBuilder: (_, i) => _OrgEventCard(
                          event: events[i],
                          onEdit: () => Navigator.push(context, MaterialPageRoute(
                              builder: (_) => CreateEventPage(user: widget.user, editEvent: events[i]))),
                          onDelete: () => _delete(prov, events[i]),
                        ),
                      ),
                    ),
        ),
      ]),
    );
  }

  void _delete(EventProvider prov, EventModel event) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Hapus Event?'),
      content: Text('Yakin hapus "${event.title}"?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error,
              minimumSize: const Size(0,0), padding: const EdgeInsets.symmetric(horizontal:16,vertical:10)),
          onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
      ],
    ));
    if (ok != true || !mounted) return;
    await prov.deleteEvent(event.id!, widget.user!.id!);
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// CREATE / EDIT EVENT
// ═══════════════════════════════════════════════════════════════════════════
class CreateEventPage extends StatefulWidget {
  final UserModel? user;
  final EventModel? editEvent;
  const CreateEventPage({super.key, this.user, this.editEvent});
  @override State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _formKey   = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  final _dateCtrl  = TextEditingController();
  final _venueCtrl = TextEditingController();
  final _capCtrl   = TextEditingController();
  final _priceCtrl = TextEditingController();
  String _genre    = 'Jazz';
  bool _isEdit     = false;

  @override
  void initState() {
    super.initState();
    if (widget.editEvent != null) {
      _isEdit = true;
      final e    = widget.editEvent!;
      _titleCtrl.text = e.title;
      _descCtrl.text  = e.description;
      _dateCtrl.text  = e.date;
      _venueCtrl.text = e.venue;
      _capCtrl.text   = e.capacity.toString();
      _priceCtrl.text = e.price.toInt().toString();
      _genre          = e.genre.isEmpty ? 'Jazz' : e.genre;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose(); _dateCtrl.dispose();
    _venueCtrl.dispose(); _capCtrl.dispose(); _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final prov = context.read<EventProvider>();
    final user = widget.user!;

    if (_isEdit) {
      // Edit: status otomatis berubah ke revised (atau pending jika dari pending)
      final updated = widget.editEvent!.copyWith(
        title: _titleCtrl.text.trim(), description: _descCtrl.text.trim(),
        genre: _genre, date: _dateCtrl.text.trim(), venue: _venueCtrl.text.trim(),
        capacity: int.tryParse(_capCtrl.text) ?? 0,
        price: double.tryParse(_priceCtrl.text) ?? 0,
        // Kalau rejected → revised. Kalau lain → pending
        status: widget.editEvent!.isRejected ? EventStatus.revised : EventStatus.pending,
        rejectedNote: '',
      );
      await prov.editEvent(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.editEvent!.isRejected
            ? 'Event disubmit ulang sebagai "Revised" untuk re-review Admin'
            : 'Event diupdate, menunggu review ulang Admin'),
        backgroundColor: AppColors.info, behavior: SnackBarBehavior.floating,
      ));
    } else {
      await prov.createEvent(EventModel(
        title: _titleCtrl.text.trim(), description: _descCtrl.text.trim(),
        genre: _genre, date: _dateCtrl.text.trim(), venue: _venueCtrl.text.trim(),
        capacity: int.tryParse(_capCtrl.text) ?? 0,
        price: double.tryParse(_priceCtrl.text) ?? 0,
        organizerId: user.id!, organizerName: user.name,
        status: EventStatus.pending,
      ));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Event berhasil disubmit! Menunggu persetujuan Admin.'),
        backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating,
      ));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.editEvent;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: Text(_isEdit ? 'Edit Event' : 'Buat Event Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(key: _formKey, child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Info banner untuk edit
          if (_isEdit && e != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: e.isRejected ? AppColors.errorLight : AppColors.warningLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(e.isRejected ? Icons.info_outline : Icons.edit_outlined,
                      color: e.isRejected ? AppColors.error : AppColors.warning, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    e.isRejected
                        ? 'Event ini ditolak. Edit lalu submit ulang untuk re-review.'
                        : 'Mengedit akan mereset status ke pending untuk re-review.',
                    style: TextStyle(fontSize: 12,
                        color: e.isRejected ? const Color(0xFF7A1818) : const Color(0xFF5A3800)),
                  ),
                ]),
                if (e.rejectedNote != null && e.rejectedNote!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Catatan Admin: "${e.rejectedNote}"',
                      style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic,
                          color: e.isRejected ? const Color(0xFF7A1818) : const Color(0xFF5A3800))),
                ],
              ]),
            ),
            const SizedBox(height: 16),
          ],

          _Field('Judul Event', _titleCtrl, 'Bandung Jazz Festival 2026',
              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
          const SizedBox(height: 14),
          _Field('Deskripsi', _descCtrl, 'Ceritakan tentang eventmu...', maxLines: 3,
              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
          const SizedBox(height: 14),

          const Text('Genre', style: AppText.h3),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8,
            children: ['Jazz','Rock','Indie','DJ/EDM','Pop','Festival','K-Pop'].map((g) {
              final sel = _genre == g;
              return GestureDetector(
                onTap: () => setState(() => _genre = g),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.accent : AppColors.card,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: sel ? AppColors.accent : AppColors.border),
                  ),
                  child: Text(g, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                      color: sel ? Colors.white : AppColors.textGrey)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          Row(children: [
            Expanded(child: _Field('Tanggal', _dateCtrl, '22 Juni 2026',
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null)),
            const SizedBox(width: 12),
            Expanded(child: _Field('Harga Tiket (Rp)', _priceCtrl, '250000',
                type: TextInputType.number, validator: (v) => v!.isEmpty ? 'Wajib diisi' : null)),
          ]),
          const SizedBox(height: 14),

          _Field('Venue / Lokasi', _venueCtrl, 'Telkom University, Bandung',
              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
          const SizedBox(height: 14),
          _Field('Kapasitas', _capCtrl, '2000', type: TextInputType.number,
              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
          const SizedBox(height: 28),

          ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isEdit && e?.isRejected == true
                  ? AppColors.info : AppColors.accent,
            ),
            child: Text(
              _isEdit && e?.isRejected == true
                  ? 'Submit Ulang untuk Re-review'
                  : _isEdit ? 'Simpan Perubahan' : 'Submit Event',
              style: AppText.button,
            ),
          ),
        ])),
      ),
    );
  }
}

// ─── Shared widgets ────────────────────────────────────────────────────────
class _HeaderStat extends StatelessWidget {
  final String label, value;
  const _HeaderStat(this.label, this.value);
  @override
  Widget build(BuildContext context) => Expanded(child: Column(children: [
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
    Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
  ]));
}

class _LogoutBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _LogoutBtn({required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.2), borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withOpacity(0.4)),
      ),
      child: const Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.logout_rounded, color: AppColors.error, size: 15),
        SizedBox(width: 5),
        Text('Logout', style: TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}

class _OrgEventTile extends StatelessWidget {
  final EventModel event;
  const _OrgEventTile({required this.event});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5)),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(event.title, style: AppText.h3, maxLines: 1, overflow: TextOverflow.ellipsis),
        Text('${event.date} · ${event.venue}', style: AppText.caption),
      ])),
      StatusBadge(event.status),
    ]),
  );
}

class _OrgEventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onEdit, onDelete;
  const _OrgEventCard({required this.event, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card, borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: event.isRejected ? AppColors.error.withOpacity(0.4)
              : event.isRevised ? AppColors.info.withOpacity(0.4) : AppColors.border,
          width: (event.isRejected || event.isRevised) ? 1.5 : 0.5,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(event.title, style: AppText.h3, maxLines: 1, overflow: TextOverflow.ellipsis)),
          StatusBadge(event.status),
        ]),
        const SizedBox(height: 4),
        Text('${event.date} · ${event.venue}', style: AppText.caption),
        Text('Kapasitas: ${event.capacity} · ${fmt.format(event.price)}', style: AppText.caption),
        const SizedBox(height: 10),

        // Status message
        if (event.isRejected) _StatusNote(
          icon: Icons.cancel_outlined, color: AppColors.error,
          text: 'Ditolak Admin. Edit dan submit ulang untuk re-review.',
          note: event.rejectedNote,
        ),
        if (event.isPending) _StatusNote(
          icon: Icons.hourglass_top_outlined, color: AppColors.warning,
          text: 'Menunggu persetujuan Admin.',
        ),
        if (event.isRevised) _StatusNote(
          icon: Icons.loop_outlined, color: AppColors.info,
          text: 'Submitted ulang — menunggu re-review Admin.',
        ),
        if (event.isApproved) _StatusNote(
          icon: Icons.check_circle_outline, color: AppColors.success,
          text: 'Event aktif dan tampil di halaman visitor.',
        ),

        const SizedBox(height: 10),
        Row(children: [
          // Tombol edit: tampil di semua status KECUALI approved
          if (!event.isApproved) ...[
            _OrgActionBtn(
              label: event.isRejected ? '↻ Submit Ulang' : '✎ Edit',
              color: event.isRejected ? AppColors.info : AppColors.primary,
              onTap: onEdit,
            ),
            const SizedBox(width: 8),
          ],
          _OrgActionBtn(label: '✕ Hapus', color: AppColors.error, onTap: onDelete),
        ]),
      ]),
    );
  }
}

class _StatusNote extends StatelessWidget {
  final IconData icon; final Color color;
  final String text; final String? note;
  const _StatusNote({required this.icon, required this.color, required this.text, this.note});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: TextStyle(fontSize: 12, color: color))),
      ]),
      if (note != null && note!.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text('Catatan Admin: "$note"',
            style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: color)),
      ],
    ]),
  );
}

class _OrgActionBtn extends StatelessWidget {
  final String label; final Color color; final VoidCallback onTap;
  const _OrgActionBtn({required this.label, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: color.withOpacity(0.3))),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    ),
  );
}

class _Field extends StatelessWidget {
  final String label, hint;
  final TextEditingController ctrl;
  final TextInputType type; final int maxLines;
  final String? Function(String?)? validator;
  const _Field(this.label, this.ctrl, this.hint,
      {this.type = TextInputType.text, this.maxLines = 1, this.validator});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: AppText.h3),
    const SizedBox(height: 6),
    TextFormField(controller: ctrl, keyboardType: type, maxLines: maxLines,
        decoration: InputDecoration(hintText: hint), validator: validator),
  ]);
}
