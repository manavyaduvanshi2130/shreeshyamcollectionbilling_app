import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/bill.dart';
import '../models/customer.dart';
import '../models/product.dart';
import '../models/payment.dart';

class DBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'shree_shyam_collection.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE bills ADD COLUMN amountPaid REAL DEFAULT 0.0');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE payments(
          id TEXT PRIMARY KEY,
          customerId TEXT NOT NULL,
          billId TEXT,
          amount REAL NOT NULL,
          date TEXT NOT NULL,
          type TEXT NOT NULL,
          FOREIGN KEY (customerId) REFERENCES customers (id),
          FOREIGN KEY (billId) REFERENCES bills (id)
        )
      ''');
    }
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Create customers table
    await db.execute('''
      CREATE TABLE customers(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        mobile TEXT NOT NULL,
        borrowBalance REAL DEFAULT 0.0
      )
    ''');

    // Create bills table
    await db.execute('''
      CREATE TABLE bills(
        id TEXT PRIMARY KEY,
        customerName TEXT NOT NULL,
        customerMobile TEXT NOT NULL,
        totalAmount REAL NOT NULL,
        discount REAL DEFAULT 0.0,
        paymentMethod TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        amountPaid REAL DEFAULT 0.0
      )
    ''');

    // Create products table
    await db.execute('''
      CREATE TABLE products(
        id TEXT PRIMARY KEY,
        billId TEXT NOT NULL,
        name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        rate REAL NOT NULL,
        amount REAL NOT NULL,
        FOREIGN KEY (billId) REFERENCES bills (id)
      )
    ''');

    // Create payments table
    await db.execute('''
      CREATE TABLE payments(
        id TEXT PRIMARY KEY,
        customerId TEXT NOT NULL,
        billId TEXT,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        type TEXT NOT NULL,
        FOREIGN KEY (customerId) REFERENCES customers (id),
        FOREIGN KEY (billId) REFERENCES bills (id)
      )
    ''');
  }

  // Customer operations
  static Future<void> insertCustomer(Customer customer) async {
    final db = await database;
    await db.insert('customers', customer.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<Customer>> getCustomers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('customers');
    return List.generate(maps.length, (i) => Customer.fromMap(maps[i]));
  }

  static Future<Customer?> getCustomerByMobile(String mobile) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('customers', where: 'mobile = ?', whereArgs: [mobile]);
    if (maps.isNotEmpty) {
      return Customer.fromMap(maps.first);
    }
    return null;
  }

  static Future<void> updateCustomer(Customer customer) async {
    final db = await database;
    await db.update('customers', customer.toMap(), where: 'id = ?', whereArgs: [customer.id]);
  }

  // Bill operations
  static Future<void> insertBill(Bill bill) async {
    final db = await database;
    await db.insert('bills', {
      'id': bill.id,
      'customerName': bill.customerName,
      'customerMobile': bill.customerMobile,
      'totalAmount': bill.totalAmount,
      'discount': bill.discount,
      'paymentMethod': bill.paymentMethod,
      'createdAt': bill.createdAt.toIso8601String(),
      'amountPaid': bill.amountPaid,
    });

    // Insert products
    for (var product in bill.products) {
      await db.insert('products', {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'billId': bill.id,
        'name': product.name,
        'quantity': product.quantity,
        'rate': product.rate,
        'amount': product.amount,
      });
    }
  }

  static Future<List<Bill>> getBills() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('bills');
    List<Bill> bills = [];

    for (var map in maps) {
      List<Product> products = await getProductsForBill(map['id']);
      bills.add(Bill(
        id: map['id'],
        customerName: map['customerName'],
        customerMobile: map['customerMobile'],
        products: products,
        totalAmount: map['totalAmount'],
        discount: map['discount'],
        paymentMethod: map['paymentMethod'],
        createdAt: DateTime.parse(map['createdAt']),
        amountPaid: map['amountPaid'] ?? 0.0,
      ));
    }

    return bills;
  }

  static Future<List<Product>> getProductsForBill(String billId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'billId = ?',
      whereArgs: [billId],
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  // Payment operations
  static Future<void> insertPayment(Payment payment) async {
    final db = await database;
    await db.insert('payments', payment.toMap());
  }

  static Future<List<Payment>> getPaymentsForCustomer(String customerId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('payments', where: 'customerId = ?', whereArgs: [customerId], orderBy: 'date DESC');
    return List.generate(maps.length, (i) => Payment.fromMap(maps[i]));
  }

  static Future<List<Payment>> getAllPayments() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('payments', orderBy: 'date DESC');
    return List.generate(maps.length, (i) => Payment.fromMap(maps[i]));
  }

  static Future<Bill?> getLatestBillForCustomer(String mobile) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('bills', where: 'customerMobile = ?', whereArgs: [mobile], orderBy: 'createdAt DESC', limit: 1);
    if (maps.isNotEmpty) {
      List<Product> products = await getProductsForBill(maps.first['id']);
      return Bill(
        id: maps.first['id'],
        customerName: maps.first['customerName'],
        customerMobile: maps.first['customerMobile'],
        products: products,
        totalAmount: maps.first['totalAmount'],
        discount: maps.first['discount'],
        paymentMethod: maps.first['paymentMethod'],
        createdAt: DateTime.parse(maps.first['createdAt']),
        amountPaid: maps.first['amountPaid'] ?? 0.0,
      );
    }
    return null;
  }

  static Future<void> updateBill(Bill bill) async {
    final db = await database;
    await db.update('bills', {
      'customerName': bill.customerName,
      'customerMobile': bill.customerMobile,
      'totalAmount': bill.totalAmount,
      'discount': bill.discount,
      'paymentMethod': bill.paymentMethod,
      'createdAt': bill.createdAt.toIso8601String(),
      'amountPaid': bill.amountPaid,
    }, where: 'id = ?', whereArgs: [bill.id]);

    // Delete existing products
    await db.delete('products', where: 'billId = ?', whereArgs: [bill.id]);

    // Insert new products
    for (var product in bill.products) {
      await db.insert('products', {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'billId': bill.id,
        'name': product.name,
        'quantity': product.quantity,
        'rate': product.rate,
        'amount': product.amount,
      });
    }
  }
}
