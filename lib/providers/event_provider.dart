import 'package:flutter/foundation.dart';
import '../models/model.dart';
import '../services/database_helpers.dart';

class EventProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;

  List<EventModel> allEvents      = [];
  List<EventModel> reviewQueue    = []; // pending + revised
  List<EventModel> approvedEvents = [];
  List<EventModel> myEvents       = [];
  bool isLoading = false;

  // ── Admin ─────────────────────────────────────────────────────────────────
  Future<void> loadAllEvents() async {
    isLoading = true; notifyListeners();
    allEvents = await _db.getAllEvents();
    isLoading = false; notifyListeners();
  }

  /// Queue verifikasi: pending + revised (keduanya perlu tindakan admin)
  Future<void> loadReviewQueue() async {
    isLoading = true; notifyListeners();
    reviewQueue = await _db.getEventsNeedingReview();
    isLoading = false; notifyListeners();
  }

  Future<void> approveEvent(int eventId) async {
    await _db.updateEventStatus(eventId, EventStatus.approved);
    reviewQueue.removeWhere((e) => e.id == eventId);
    // Refresh allEvents supaya tabel admin ikut update
    await loadAllEvents();
  }

  Future<void> rejectEvent(int eventId, {String note = ''}) async {
    await _db.updateEventStatus(eventId, EventStatus.rejected,
        note: note.trim().isEmpty ? null : note.trim());
    reviewQueue.removeWhere((e) => e.id == eventId);
    await loadAllEvents();
  }

  // ── Visitor ───────────────────────────────────────────────────────────────
  Future<void> loadApproved() async {
    isLoading = true; notifyListeners();
    approvedEvents = await _db.getEventsByStatus(EventStatus.approved);
    isLoading = false; notifyListeners();
  }

  // ── Organizer ─────────────────────────────────────────────────────────────
  Future<void> loadMyEvents(int organizerId) async {
    isLoading = true; notifyListeners();
    myEvents = await _db.getEventsByOrganizer(organizerId);
    isLoading = false; notifyListeners();
  }

  Future<void> createEvent(EventModel event) async {
    await _db.insertEvent(event);
    await loadMyEvents(event.organizerId);
  }

  /// Edit event:
  /// - Jika status rejected → otomatis jadi 'revised' (masuk antrian review lagi)
  /// - Jika status lain → tetap pending
  Future<void> editEvent(EventModel event) async {
    final newStatus = event.isRejected
        ? EventStatus.revised
        : EventStatus.pending;
    final updated = event.copyWith(status: newStatus, rejectedNote: '');
    await _db.updateEvent(updated);
    await loadMyEvents(event.organizerId);
  }

  Future<void> deleteEvent(int eventId, int organizerId) async {
    await _db.deleteEvent(eventId);
    myEvents.removeWhere((e) => e.id == eventId);
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  List<EventModel> get myPendingEvents  => myEvents.where((e) => e.isPending).toList();
  List<EventModel> get myApprovedEvents => myEvents.where((e) => e.isApproved).toList();
  List<EventModel> get myRejectedEvents => myEvents.where((e) => e.isRejected).toList();
  List<EventModel> get myRevisedEvents  => myEvents.where((e) => e.isRevised).toList();
}
