import 'package:flutter/foundation.dart';
import '../models/model.dart';
import '../services/database_helpers.dart';

class TicketProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;

  List<TicketModel> myTickets = [];
  bool isLoading = false;

  Future<void> loadMyTickets(int userId) async {
    isLoading = true; notifyListeners();
    myTickets = await _db.getTicketsByUser(userId);
    isLoading = false; notifyListeners();
  }

  Future<TicketModel> buyTicket({
    required int    eventId,
    required int    userId,
    required String eventTitle,
    required String eventDate,
    required String eventVenue,
    required int    quantity,
    required double pricePerTicket,
  }) async {
    final total = pricePerTicket * quantity;
    final code  = 'EE-${DateTime.now().millisecondsSinceEpoch}';

    final ticket = TicketModel(
      eventId:        eventId,
      userId:         userId,
      eventTitle:     eventTitle,
      eventDate:      eventDate,
      eventVenue:     eventVenue,
      quantity:       quantity,
      pricePerTicket: pricePerTicket,
      totalPrice:     total,
      orderCode:      code,
    );

    final id = await _db.insertTicket(ticket);
    final saved = TicketModel(
      id:             id,
      eventId:        eventId,
      userId:         userId,
      eventTitle:     eventTitle,
      eventDate:      eventDate,
      eventVenue:     eventVenue,
      quantity:       quantity,
      pricePerTicket: pricePerTicket,
      totalPrice:     total,
      orderCode:      code,
    );
    myTickets.insert(0, saved);
    notifyListeners();
    return saved;
  }
}
