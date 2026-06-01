import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'eventeast_v3.db');
    return openDatabase(path, version: 3,
        onCreate: _onCreate, onUpgrade: _onUpgrade);
  }

  // ── Schema ────────────────────────────────────────────────────────────────
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        name       TEXT    NOT NULL,
        email      TEXT    NOT NULL UNIQUE,
        password   TEXT    NOT NULL,
        role       TEXT    NOT NULL DEFAULT 'visitor',
        status     TEXT    NOT NULL DEFAULT 'active',
        created_at TEXT
      )''');

    await db.execute('''
      CREATE TABLE events (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        title          TEXT    NOT NULL,
        description    TEXT    DEFAULT '',
        genre          TEXT    DEFAULT '',
        date           TEXT    DEFAULT '',
        venue          TEXT    DEFAULT '',
        capacity       INTEGER DEFAULT 0,
        price          REAL    DEFAULT 0,
        organizer_id   INTEGER NOT NULL,
        organizer_name TEXT    DEFAULT '',
        status         TEXT    NOT NULL DEFAULT 'pending',
        rejected_note  TEXT,
        created_at     TEXT,
        updated_at     TEXT,
        FOREIGN KEY (organizer_id) REFERENCES users(id)
      )''');

    await db.execute('''
      CREATE TABLE tickets (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        event_id        INTEGER NOT NULL,
        user_id         INTEGER NOT NULL,
        event_title     TEXT    DEFAULT '',
        event_date      TEXT    DEFAULT '',
        event_venue     TEXT    DEFAULT '',
        quantity        INTEGER DEFAULT 1,
        price_per_ticket REAL   DEFAULT 0,
        total_price     REAL    DEFAULT 0,
        order_code      TEXT    UNIQUE,
        purchased_at    TEXT,
        FOREIGN KEY (event_id) REFERENCES events(id),
        FOREIGN KEY (user_id)  REFERENCES users(id)
      )''');

    await _seedData(db);
  }

  Future<void> _onUpgrade(Database db, int oldV, int newV) async {
    // Tambah kolom baru jika upgrade dari versi lama
    if (oldV < 2) {
      await db.execute("ALTER TABLE users  ADD COLUMN status TEXT NOT NULL DEFAULT 'active'");
      await db.execute("ALTER TABLE events ADD COLUMN rejected_note TEXT");
      await db.execute("ALTER TABLE events ADD COLUMN updated_at TEXT");
    }
    if (oldV < 3) {
      await db.execute("ALTER TABLE tickets ADD COLUMN event_venue TEXT DEFAULT ''");
      await db.execute("ALTER TABLE tickets ADD COLUMN price_per_ticket REAL DEFAULT 0");
    }
  }

  Future<void> _seedData(Database db) async {
    final now = DateTime.now().toIso8601String();

    await db.insert('users', {
      'name': 'Admin EventEast', 'email': 'admin@eventeast.com',
      'password': 'admin123', 'role': 'admin', 'status': 'active', 'created_at': now,
    });
    final orgId = await db.insert('users', {
      'name': 'SoundWave Prod', 'email': 'soundwave@gmail.com',
      'password': 'org123', 'role': 'organizer', 'status': 'active', 'created_at': now,
    });
    await db.insert('users', {
      'name': 'Rock Bandung Co', 'email': 'rockbdg@gmail.com',
      'password': 'org123', 'role': 'organizer', 'status': 'active', 'created_at': now,
    });
    await db.insert('users', {
      'name': 'James Miller', 'email': 'james@gmail.com',
      'password': 'visitor123', 'role': 'visitor', 'status': 'active', 'created_at': now,
    });
    await db.insert('users', {
      'name': 'Siti Rahma', 'email': 'siti@gmail.com',
      'password': 'visitor123', 'role': 'visitor', 'status': 'active', 'created_at': now,
    });

    for (final e in [
      {'title':'Bandung Jazz Festival 2026','description':'Nikmati malam jazz terbaik bersama musisi Indonesia.','genre':'Jazz','date':'22 Juni 2026','venue':'Telkom University','capacity':2000,'price':250000,'status':'approved'},
      {'title':'Bandung Rock Fest','description':'Festival rock terbesar se-Bandung.','genre':'Rock','date':'14 Juni 2026','venue':'GWK Cultural Park','capacity':2000,'price':300000,'status':'pending'},
      {'title':'Electronic Nights DJ','description':'Pesta elektronik sepanjang malam.','genre':'DJ/EDM','date':'2 Juli 2026','venue':'Sabuga Bandung','capacity':1500,'price':350000,'status':'approved'},
      {'title':'Indie Nation Showcase','description':'Panggung indie lokal terbaik.','genre':'Indie','date':'30 Agustus 2026','venue':'Braga, Bandung','capacity':1000,'price':150000,'status':'rejected','rejected_note':'Kapasitas terlalu kecil untuk venue yang diajukan. Harap sesuaikan.'},
      {'title':'K-Pop Night Jakarta','description':'Malam K-Pop bersama artis terbaik.','genre':'Pop','date':'10 Sept 2026','venue':'Jakarta Convention Center','capacity':5000,'price':500000,'status':'revised'},
    ]) {
      await db.insert('events', {
        ...e, 'organizer_id': orgId, 'organizer_name': 'SoundWave Prod',
        'created_at': now, 'updated_at': now,
      });
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // USER OPERATIONS
  // ══════════════════════════════════════════════════════════════════════════

  Future<UserModel?> login(String email, String password) async {
    final db  = await database;
    final res = await db.query('users',
        where: 'email = ? AND password = ? AND status != ?',
        whereArgs: [email.trim(), password.trim(), UserStatus.banned]);
    return res.isEmpty ? null : UserModel.fromMap(res.first);
  }

  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return db.insert('users', user.toMap(), conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<bool> emailExists(String email) async {
    final db  = await database;
    final res = await db.query('users', where: 'email = ?', whereArgs: [email.trim()]);
    return res.isNotEmpty;
  }

  Future<UserModel?> getUserById(int id) async {
    final db  = await database;
    final res = await db.query('users', where: 'id = ?', whereArgs: [id]);
    return res.isEmpty ? null : UserModel.fromMap(res.first);
  }

  /// Semua user kecuali admin — TANPA filter status agar tidak ada yang hilang
  Future<List<UserModel>> getAllUsers() async {
    final db  = await database;
    final res = await db.query('users',
        where: 'role != ?', whereArgs: ['admin'], orderBy: 'created_at DESC');
    return res.map(UserModel.fromMap).toList();
  }

  Future<List<UserModel>> getUsersByRole(String role) async {
    final db  = await database;
    final res = await db.query('users',
        where: 'role = ?', whereArgs: [role], orderBy: 'name ASC');
    return res.map(UserModel.fromMap).toList();
  }

  Future<void> updateUserStatus(int userId, String status) async {
    final db = await database;
    await db.update('users', {'status': status}, where: 'id = ?', whereArgs: [userId]);
  }

  Future<void> deleteUser(int id) async {
    final db = await database;
    await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // ── Counts ─────────────────────────────────────────────────────────────
  Future<int> countUsersByRole(String role) async =>
      Sqflite.firstIntValue(await (await database)
          .rawQuery('SELECT COUNT(*) FROM users WHERE role = ?', [role])) ?? 0;

  Future<int> countBannedUsers() async =>
      Sqflite.firstIntValue(await (await database)
          .rawQuery("SELECT COUNT(*) FROM users WHERE status = 'banned'")) ?? 0;

  // ══════════════════════════════════════════════════════════════════════════
  // EVENT OPERATIONS
  // ══════════════════════════════════════════════════════════════════════════

  Future<int> insertEvent(EventModel event) async {
    final db = await database;
    return db.insert('events', event.toMap());
  }

  Future<List<EventModel>> getAllEvents() async {
    final db  = await database;
    final res = await db.query('events', orderBy: 'updated_at DESC');
    return res.map(EventModel.fromMap).toList();
  }

  Future<List<EventModel>> getEventsByStatus(String status) async {
    final db  = await database;
    final res = await db.query('events',
        where: 'status = ?', whereArgs: [status], orderBy: 'updated_at DESC');
    return res.map(EventModel.fromMap).toList();
  }

  /// Ambil event pending + revised (keduanya perlu diverifikasi admin)
  Future<List<EventModel>> getEventsNeedingReview() async {
    final db  = await database;
    final res = await db.query('events',
        where: "status IN ('pending','revised')", orderBy: 'updated_at DESC');
    return res.map(EventModel.fromMap).toList();
  }

  Future<List<EventModel>> getEventsByOrganizer(int organizerId) async {
    final db  = await database;
    // SEMUA status ditampilkan — termasuk rejected agar organizer bisa re-submit
    final res = await db.query('events',
        where: 'organizer_id = ?', whereArgs: [organizerId], orderBy: 'updated_at DESC');
    return res.map(EventModel.fromMap).toList();
  }

  Future<void> updateEventStatus(int eventId, String status, {String? note}) async {
    final db = await database;
    await db.update('events', {
      'status': status,
      if (note != null) 'rejected_note': note,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = ?', whereArgs: [eventId]);
  }

  Future<void> updateEvent(EventModel event) async {
    final db = await database;
    await db.update('events', event.toMap(), where: 'id = ?', whereArgs: [event.id]);
  }

  Future<void> deleteEvent(int id) async {
    final db = await database;
    await db.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countAllEvents() async =>
      Sqflite.firstIntValue(await (await database)
          .rawQuery('SELECT COUNT(*) FROM events')) ?? 0;

  Future<int> countEventsByStatus(String status) async =>
      Sqflite.firstIntValue(await (await database)
          .rawQuery('SELECT COUNT(*) FROM events WHERE status = ?', [status])) ?? 0;

  // ══════════════════════════════════════════════════════════════════════════
  // TICKET OPERATIONS
  // ══════════════════════════════════════════════════════════════════════════

  Future<int> insertTicket(TicketModel ticket) async {
    final db = await database;
    return db.insert('tickets', ticket.toMap());
  }

  Future<List<TicketModel>> getTicketsByUser(int userId) async {
    final db  = await database;
    final res = await db.query('tickets',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'purchased_at DESC');
    return res.map(TicketModel.fromMap).toList();
  }

  Future<int> countTicketsSold(int eventId) async {
    final db  = await database;
    final res = await db.rawQuery(
        'SELECT COALESCE(SUM(quantity),0) as t FROM tickets WHERE event_id = ?', [eventId]);
    return (res.first['t'] as num?)?.toInt() ?? 0;
  }

  Future<double> totalRevenue() async {
    final db  = await database;
    final res = await db.rawQuery('SELECT COALESCE(SUM(total_price),0) as t FROM tickets');
    return (res.first['t'] as num?)?.toDouble() ?? 0;
  }
}