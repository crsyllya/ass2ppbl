class EventStatus {
  static const pending  = 'pending';
  static const approved = 'approved';
  static const rejected = 'rejected';
  static const revised  = 'revised'; // ← BARU: sudah diedit setelah reject, menunggu re-review

  // Status yang harus ditampilkan di antrian verifikasi admin
  static const needsReview = [pending, revised];
}

class UserStatus {
  static const active   = 'active';
  static const inactive = 'inactive';
  static const banned   = 'banned';
}

// ─── USER MODEL ────────────────────────────────────────────────────────────
class UserModel {
  final int?   id;
  final String name;
  final String email;
  final String password;
  final String role;   // admin / organizer / visitor
  final String status; // active / inactive / banned
  final String? createdAt;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.status  = UserStatus.active,
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'name':       name,
    'email':      email,
    'password':   password,
    'role':       role,
    'status':     status,
    'created_at': createdAt ?? DateTime.now().toIso8601String(),
  };

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
    id:        m['id'],
    name:      m['name']      ?? '',
    email:     m['email']     ?? '',
    password:  m['password']  ?? '',
    role:      m['role']      ?? 'visitor',
    status:    m['status']    ?? UserStatus.active,
    createdAt: m['created_at'],
  );

  UserModel copyWith({String? status, String? name, String? role, required int id}) => UserModel(
    id:        id,
    name:      name      ?? this.name,
    email:     email,
    password:  password,
    role:      role      ?? this.role,
    status:    status    ?? this.status,
    createdAt: createdAt,
  );

  bool get isActive  => status == UserStatus.active;
  bool get isBanned  => status == UserStatus.banned;
}

// ─── EVENT MODEL ───────────────────────────────────────────────────────────
class EventModel {
  final int?   id;
  final String title;
  final String description;
  final String genre;
  final String date;
  final String venue;
  final int    capacity;
  final double price;
  final int    organizerId;
  final String organizerName;
  final String status;       // pending / approved / rejected / revised
  final String? rejectedNote; // ← BARU: catatan alasan reject dari admin
  final String? createdAt;
  final String? updatedAt;

  EventModel({
    this.id,
    required this.title,
    required this.description,
    required this.genre,
    required this.date,
    required this.venue,
    required this.capacity,
    required this.price,
    required this.organizerId,
    required this.organizerName,
    this.status       = EventStatus.pending,
    this.rejectedNote,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'title':          title,
    'description':    description,
    'genre':          genre,
    'date':           date,
    'venue':          venue,
    'capacity':       capacity,
    'price':          price,
    'organizer_id':   organizerId,
    'organizer_name': organizerName,
    'status':         status,
    'rejected_note':  rejectedNote,
    'created_at':     createdAt ?? DateTime.now().toIso8601String(),
    'updated_at':     DateTime.now().toIso8601String(),
  };

  factory EventModel.fromMap(Map<String, dynamic> m) => EventModel(
    id:            m['id'],
    title:         m['title']          ?? '',
    description:   m['description']    ?? '',
    genre:         m['genre']          ?? '',
    date:          m['date']           ?? '',
    venue:         m['venue']          ?? '',
    capacity:      m['capacity']       ?? 0,
    price:         (m['price']         ?? 0).toDouble(),
    organizerId:   m['organizer_id'],
    organizerName: m['organizer_name'] ?? '',
    status:        m['status']         ?? EventStatus.pending,
    rejectedNote:  m['rejected_note'],
    createdAt:     m['created_at'],
    updatedAt:     m['updated_at'],
  );

  EventModel copyWith({
    String? title, String? description, String? genre,
    String? date, String? venue, int? capacity, double? price,
    String? status, String? rejectedNote,
  }) => EventModel(
    id:            id,
    title:         title         ?? this.title,
    description:   description   ?? this.description,
    genre:         genre         ?? this.genre,
    date:          date          ?? this.date,
    venue:         venue         ?? this.venue,
    capacity:      capacity      ?? this.capacity,
    price:         price         ?? this.price,
    organizerId:   organizerId,
    organizerName: organizerName,
    status:        status        ?? this.status,
    rejectedNote:  rejectedNote  ?? this.rejectedNote,
    createdAt:     createdAt,
  );

  bool get isPending  => status == EventStatus.pending;
  bool get isApproved => status == EventStatus.approved;
  bool get isRejected => status == EventStatus.rejected;
  bool get isRevised  => status == EventStatus.revised;
  bool get needsReview => EventStatus.needsReview.contains(status);
}

// ─── TICKET MODEL ──────────────────────────────────────────────────────────
class TicketModel {
  final int?   id;
  final int    eventId;
  final int    userId;
  final String eventTitle;
  final String eventDate;
  final String eventVenue;
  final int    quantity;
  final double pricePerTicket;
  final double totalPrice;
  final String orderCode;
  final String? purchasedAt;

  TicketModel({
    this.id,
    required this.eventId,
    required this.userId,
    required this.eventTitle,
    required this.eventDate,
    this.eventVenue = '',
    required this.quantity,
    required this.pricePerTicket,
    required this.totalPrice,
    required this.orderCode,
    this.purchasedAt,
  });

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'event_id':        eventId,
    'user_id':         userId,
    'event_title':     eventTitle,
    'event_date':      eventDate,
    'event_venue':     eventVenue,
    'quantity':        quantity,
    'price_per_ticket':pricePerTicket,
    'total_price':     totalPrice,
    'order_code':      orderCode,
    'purchased_at':    purchasedAt ?? DateTime.now().toIso8601String(),
  };

  factory TicketModel.fromMap(Map<String, dynamic> m) => TicketModel(
    id:             m['id'],
    eventId:        m['event_id'],
    userId:         m['user_id'],
    eventTitle:     m['event_title']      ?? '',
    eventDate:      m['event_date']       ?? '',
    eventVenue:     m['event_venue']      ?? '',
    quantity:       m['quantity']         ?? 1,
    pricePerTicket: (m['price_per_ticket'] ?? 0).toDouble(),
    totalPrice:     (m['total_price']     ?? 0).toDouble(),
    orderCode:      m['order_code']       ?? '',
    purchasedAt:    m['purchased_at'],
  );
}
