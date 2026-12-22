import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class StoreDatabase {
  StoreDatabase._();
  static final instance = StoreDatabase._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final root = await getDatabasesPath();
    _database = await openDatabase(
      p.join(root, 'rasa_nusantara.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE products (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL, sku TEXT NOT NULL UNIQUE, category TEXT NOT NULL,
          price INTEGER NOT NULL, stock INTEGER NOT NULL, emoji TEXT NOT NULL,
          active INTEGER NOT NULL DEFAULT 1
        )''');
        await db.execute('''CREATE TABLE sales (
          id INTEGER PRIMARY KEY AUTOINCREMENT, created_at TEXT NOT NULL,
          subtotal INTEGER NOT NULL, discount INTEGER NOT NULL, total INTEGER NOT NULL,
          payment_method TEXT NOT NULL, amount_received INTEGER NOT NULL,
          change_due INTEGER NOT NULL, sync_status TEXT NOT NULL DEFAULT 'local'
        )''');
        await db.execute('''CREATE TABLE members (
          id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL,
          phone TEXT NOT NULL UNIQUE, points INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL
        )''');
        await db.execute('''ALTER TABLE sales ADD COLUMN member_id INTEGER''');
        await db.execute(
          '''ALTER TABLE sales ADD COLUMN points_earned INTEGER NOT NULL DEFAULT 0''',
        );
        await db.execute(
          '''ALTER TABLE sales ADD COLUMN points_redeemed INTEGER NOT NULL DEFAULT 0''',
        );
        await db.execute(
          '''ALTER TABLE sales ADD COLUMN wholesale_discount INTEGER NOT NULL DEFAULT 0''',
        );
        await db.execute(
          '''ALTER TABLE sale_items ADD COLUMN discount_amount INTEGER NOT NULL DEFAULT 0''',
        );
        await db.execute('''CREATE TABLE sale_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT, sale_id INTEGER NOT NULL,
          product_id INTEGER NOT NULL, product_name TEXT NOT NULL,
          quantity INTEGER NOT NULL, unit_price INTEGER NOT NULL,
          line_total INTEGER NOT NULL,
          FOREIGN KEY(sale_id) REFERENCES sales(id)
        )''');
        final batch = db.batch();
        for (final product in starterProducts) {
          batch.insert('products', product);
        }
        await batch.commit(noResult: true);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''CREATE TABLE members (
            id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL,
            phone TEXT NOT NULL UNIQUE, points INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
          )''');
          await db.execute('ALTER TABLE sales ADD COLUMN member_id INTEGER');
          await db.execute(
            'ALTER TABLE sales ADD COLUMN points_earned INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE sales ADD COLUMN points_redeemed INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE sales ADD COLUMN wholesale_discount INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE sale_items ADD COLUMN discount_amount INTEGER NOT NULL DEFAULT 0',
          );
        }
      },
    );
    return _database!;
  }

  static final starterProducts = <Map<String, Object>>[
    {
      'name': 'Bakpia Pathok',
      'sku': 'BP-001',
      'category': 'Camilan',
      'price': 35000,
      'stock': 24,
      'emoji': '🥮',
    },
    {
      'name': 'Dodol Mangga',
      'sku': 'DD-014',
      'category': 'Manisan',
      'price': 28000,
      'stock': 18,
      'emoji': '🥭',
    },
    {
      'name': 'Keripik Tempe',
      'sku': 'KT-008',
      'category': 'Camilan',
      'price': 22000,
      'stock': 31,
      'emoji': '🍘',
    },
    {
      'name': 'Lapis Legit Mini',
      'sku': 'LL-002',
      'category': 'Kue',
      'price': 48000,
      'stock': 9,
      'emoji': '🍰',
    },
    {
      'name': 'Kopi Rempah',
      'sku': 'KR-003',
      'category': 'Minuman',
      'price': 32000,
      'stock': 16,
      'emoji': '☕',
    },
    {
      'name': 'Kacang Oven',
      'sku': 'KO-006',
      'category': 'Camilan',
      'price': 26000,
      'stock': 12,
      'emoji': '🥜',
    },
  ];

  Future<List<Map<String, Object?>>> products() async {
    final db = await database;
    return db.query(
      'products',
      where: 'active = 1',
      orderBy: 'name COLLATE NOCASE',
    );
  }

  Future<void> saveProduct({
    int? id,
    required String name,
    required String sku,
    required String category,
    required int price,
    required int stock,
  }) async {
    final db = await database;
    final row = {
      'name': name.trim(),
      'sku': sku.trim().toUpperCase(),
      'category': category.trim(),
      'price': price,
      'stock': stock,
      'emoji': '🎁',
    };
    if (id == null) {
      await db.insert('products', row);
    } else {
      await db.update('products', row, where: 'id = ?', whereArgs: [id]);
    }
  }

  Future<List<Map<String, Object?>>> recentSales({int limit = 100}) async {
    final db = await database;
    return db.query('sales', orderBy: 'created_at DESC', limit: limit);
  }

  Future<List<Map<String, Object?>>> members() async {
    final db = await database;
    return db.query('members', orderBy: 'name COLLATE NOCASE');
  }

  Future<void> saveMember({
    int? id,
    required String name,
    required String phone,
  }) async {
    final db = await database;
    final values = {'name': name.trim(), 'phone': phone.trim()};
    if (id == null) {
      await db.insert('members', {
        ...values,
        'created_at': DateTime.now().toIso8601String(),
      });
    } else {
      await db.update('members', values, where: 'id=?', whereArgs: [id]);
    }
  }

  Future<Map<String, Object?>> todaySummary() async {
    final db = await database;
    final day = DateTime.now().toIso8601String().substring(0, 10);
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(total),0) AS total, COUNT(*) AS count FROM sales WHERE substr(created_at,1,10)=?',
      [day],
    );
    return rows.single;
  }

  Future<List<Map<String, Object?>>> todayBestSellers() async {
    final db = await database;
    final day = DateTime.now().toIso8601String().substring(0, 10);
    return db.rawQuery(
      '''
      SELECT sale_items.product_name AS name,
        SUM(sale_items.quantity) AS quantity,
        SUM(sale_items.line_total) AS revenue
      FROM sale_items JOIN sales ON sales.id = sale_items.sale_id
      WHERE substr(sales.created_at, 1, 10) = ?
      GROUP BY sale_items.product_name
      ORDER BY quantity DESC, revenue DESC LIMIT 3
    ''',
      [day],
    );
  }

  Future<List<Map<String, Object?>>> itemsForSale(int saleId) async {
    final db = await database;
    return db.query('sale_items', where: 'sale_id = ?', whereArgs: [saleId]);
  }

  Future<int> checkout({
    required List<CartEntry> items,
    required String paymentMethod,
    required int amountReceived,
    required int discount,
    int? memberId,
    int pointsToRedeem = 0,
  }) async {
    final db = await database;
    return db.transaction((txn) async {
      var subtotal = 0;
      for (final item in items) {
        final rows = await txn.query(
          'products',
          where: 'id=?',
          whereArgs: [item.productId],
        );
        if (rows.isEmpty || (rows.first['stock'] as int) < item.quantity) {
          throw StateError('Stok ${item.name} tidak mencukupi.');
        }
        subtotal += item.unitPrice * item.quantity;
      }
      var wholesaleDiscount = 0;
      for (final item in items) {
        wholesaleDiscount += wholesaleDiscountFor(
          item.unitPrice,
          item.quantity,
        );
      }
      final manualDiscount = discount
          .clamp(0, subtotal - wholesaleDiscount)
          .toInt();
      final memberRows = memberId == null
          ? <Map<String, Object?>>[]
          : await txn.query('members', where: 'id=?', whereArgs: [memberId]);
      if (memberId != null && memberRows.isEmpty) {
        throw StateError('Member tidak ditemukan.');
      }
      final pointsBalance = memberRows.isEmpty
          ? 0
          : memberRows.first['points'] as int;
      if (pointsToRedeem < 0 ||
          pointsToRedeem % 100 != 0 ||
          pointsToRedeem > pointsBalance) {
        throw StateError(
          'Penukaran poin harus kelipatan 100 dan tidak melebihi saldo.',
        );
      }
      if (pointsToRedeem > 0 && memberId == null) {
        throw StateError('Pilih member untuk menukar poin.');
      }
      final beforeRedemption = subtotal - wholesaleDiscount - manualDiscount;
      if (pointsToRedeem * 100 > beforeRedemption) {
        throw StateError('Nilai penukaran melebihi total belanja.');
      }
      final total = beforeRedemption - pointsToRedeem * 100;
      if (amountReceived < total) {
        throw StateError('Uang diterima kurang dari total.');
      }
      final change = amountReceived - total;
      final pointsEarned = memberId == null ? 0 : total ~/ 10000;
      final saleId = await txn.insert('sales', {
        'created_at': DateTime.now().toIso8601String(),
        'subtotal': subtotal,
        'discount': manualDiscount + wholesaleDiscount,
        'wholesale_discount': wholesaleDiscount,
        'member_id': memberId,
        'points_earned': pointsEarned,
        'points_redeemed': pointsToRedeem,
        'total': total,
        'payment_method': paymentMethod,
        'amount_received': amountReceived,
        'change_due': change,
        'sync_status': 'local',
      });
      for (final item in items) {
        final itemDiscount = wholesaleDiscountFor(
          item.unitPrice,
          item.quantity,
        );
        await txn.insert('sale_items', {
          'sale_id': saleId,
          'product_id': item.productId,
          'product_name': item.name,
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
          'line_total': item.unitPrice * item.quantity - itemDiscount,
          'discount_amount': itemDiscount,
        });
        await txn.rawUpdate('UPDATE products SET stock=stock-? WHERE id=?', [
          item.quantity,
          item.productId,
        ]);
      }
      if (memberId != null) {
        await txn.rawUpdate('UPDATE members SET points=points-?+? WHERE id=?', [
          pointsToRedeem,
          pointsEarned,
          memberId,
        ]);
      }
      return saleId;
    });
  }
}

int wholesaleDiscountRate(int quantity) => quantity >= 24
    ? 15
    : quantity >= 12
    ? 10
    : 0;

int wholesaleDiscountFor(int unitPrice, int quantity) =>
    (unitPrice * quantity * wholesaleDiscountRate(quantity)) ~/ 100;

class CartEntry {
  const CartEntry({
    required this.productId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
  });
  final int productId;
  final String name;
  final int unitPrice;
  final int quantity;
  int get wholesaleDiscount => wholesaleDiscountFor(unitPrice, quantity);
  int get totalAfterWholesale => unitPrice * quantity - wholesaleDiscount;
}
