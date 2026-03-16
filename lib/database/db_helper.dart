import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart' hide Category;
import '../models/user.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/order_item.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('bakery_shop_v3.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Drop tables to recreate because sqlite doesn't support drop constraint easily
          await db.execute('DROP TABLE IF EXISTS order_items');
          await db.execute('DROP TABLE IF EXISTS orders');
          await db.execute('DROP TABLE IF EXISTS cart_items');
          await db.execute('DROP TABLE IF EXISTS products');
          await db.execute('DROP TABLE IF EXISTS categories');
          await db.execute('DROP TABLE IF EXISTS users');
          await _createDB(db, newVersion);
        }
      },
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // 1. Users Table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        phone TEXT NOT NULL,
        address TEXT NOT NULL,
        role TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // 2. Categories Table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL
      )
    ''');

    // 3. Products Table
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        image TEXT NOT NULL,
        categoryId INTEGER NOT NULL,
        stock INTEGER NOT NULL,
        status TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES categories (id)
      )
    ''');

    // 4. Cart Items Table
    await db.execute('''
      CREATE TABLE cart_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        productId INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (userId) REFERENCES users (id),
        FOREIGN KEY (productId) REFERENCES products (id) ON DELETE CASCADE
      )
    ''');

    // 5. Orders Table
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        totalPrice REAL NOT NULL,
        status TEXT NOT NULL,
        paymentMethod TEXT NOT NULL,
        paymentStatus TEXT NOT NULL,
        shippingAddress TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users (id)
      )
    ''');

    // 6. Order Items Table
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        orderId INTEGER NOT NULL,
        productId INTEGER NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (orderId) REFERENCES orders (id),
        FOREIGN KEY (productId) REFERENCES products (id)
      )
    ''');

    // MOCK DATA SEEDING (Cho việc test nhanh chóng và dễ demo)
    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    // Admin user
    await db.insert('users', {
      'name': 'Admin Manager',
      'email': 'admin@bakery.com',
      'password': 'password123',
      'phone': '0901234567',
      'address': 'Bakery Shop Headquarters',
      'role': 'manager',
      'createdAt': DateTime.now().toIso8601String(),
    });

    // Test Customer
    await db.insert('users', {
      'name': 'Test Customer',
      'email': 'customer@gmail.com',
      'password': 'password123',
      'phone': '0909876543',
      'address': 'Ho Chi Minh City',
      'role': 'customer',
      'createdAt': DateTime.now().toIso8601String(),
    });

    // Categories
    final catLists = [
      {'name': 'Cake', 'description': 'Bánh kem các loại'},
      {'name': 'Cupcake', 'description': 'Bánh cupcake nhỏ nhắn'},
      {'name': 'Bread', 'description': 'Bánh mì nướng'},
      {'name': 'Dessert', 'description': 'Món tráng miệng'},
    ];

    for (var cat in catLists) {
      await db.insert('categories', cat);
    }

    // Products
    final productLists = [
      {
        'name': 'Matcha Mousse Cake',
        'description': 'Bánh Mousse Trà Xanh thơm ngon, không quá ngọt.',
        'price': 250000.0,
        'image':
            'https://images.unsplash.com/photo-1571115177098-24de316f731c?auto=format&fit=crop&q=80&w=800',
        'categoryId': 1,
        'stock': 10,
        'status': 'available',
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'name': 'Strawberry Cupcake',
        'description': 'Cupcake dâu tây tươi.',
        'price': 35000.0,
        'image':
            'https://images.unsplash.com/photo-1576618148400-f54bed99fcfd?auto=format&fit=crop&q=80&w=800',
        'categoryId': 2,
        'stock': 20,
        'status': 'available',
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'name': 'Croissant Pháp',
        'description': 'Bánh sừng bò Pháp bơ lạt.',
        'price': 45000.0,
        'image':
            'https://images.unsplash.com/photo-1555507036-ab1e4006aa0a?auto=format&fit=crop&q=80&w=800',
        'categoryId': 3,
        'stock': 15,
        'status': 'available',
        'createdAt': DateTime.now().toIso8601String(),
      },
      {
        'name': 'Macaron Box (6 pcs)',
        'description': 'Hộp 6 bánh macaron đa dạng vị.',
        'price': 150000.0,
        'image':
            'https://images.unsplash.com/photo-1569864358642-9d1684040f43?auto=format&fit=crop&q=80&w=800',
        'categoryId': 4,
        'stock': 5,
        'status': 'available',
        'createdAt': DateTime.now().toIso8601String(),
      },
    ];

    for (var prod in productLists) {
      await db.insert('products', prod);
    }
  }

  // ============== TẤT CẢ PHƯƠNG THỨC THAO TÁC DB BAO GỒM TRY CATCH CHỐNG CRASH ==============

  // --- Users ---
  Future<User?> getUserByEmail(String email) async {
    try {
      final db = await database;
      final maps = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );
      if (maps.isNotEmpty) return User.fromMap(maps.first);
      return null;
    } catch (e) {
      debugPrint('DBHelper getUserByEmail error: $e');
      return null;
    }
  }

  Future<User?> getUserById(int id) async {
    try {
      final db = await database;
      final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
      if (maps.isNotEmpty) return User.fromMap(maps.first);
      return null;
    } catch (e) {
      debugPrint('DBHelper getUserById error: $e');
      return null;
    }
  }

  Future<int?> insertUser(User user) async {
    try {
      final db = await database;
      return await db.insert(
        'users',
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    } catch (e) {
      debugPrint('DBHelper insertUser error: $e');
      return null;
    }
  }

  Future<bool> updateUser(User user) async {
    try {
      final db = await database;
      final count = await db.update(
        'users',
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
      return count > 0;
    } catch (e) {
      debugPrint('DBHelper updateUser error: $e');
      return false;
    }
  }

  // --- Categories ---
  Future<List<Category>> getCategories() async {
    try {
      final db = await database;
      final maps = await db.query('categories');
      return maps.map((e) => Category.fromMap(e)).toList();
    } catch (e) {
      debugPrint('DBHelper getCategories error: $e');
      return [];
    }
  }

  Future<int?> insertCategory(Category category) async {
    try {
      final db = await database;
      return await db.insert('categories', category.toMap());
    } catch (e) {
      debugPrint('DBHelper insertCategory error: $e');
      return null;
    }
  }

  Future<bool> updateCategory(Category category) async {
    try {
      final db = await database;
      final count = await db.update(
        'categories',
        category.toMap(),
        where: 'id = ?',
        whereArgs: [category.id],
      );
      return count > 0;
    } catch (e) {
      debugPrint('DBHelper updateCategory error: $e');
      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    try {
      final db = await database;
      // Check if there are products using this category
      final products = await db.query(
        'products',
        where: 'categoryId = ?',
        whereArgs: [id],
      );
      if (products.isNotEmpty) {
        return false; // Prevent deletion
      }
      final count = await db.delete(
        'categories',
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      debugPrint('DBHelper deleteCategory error: $e');
      return false;
    }
  }

  // --- Products ---
  Future<List<Product>> getProducts({int? categoryId}) async {
    try {
      final db = await database;
      List<Map<String, Object?>> maps;
      if (categoryId != null) {
        maps = await db.query(
          'products',
          where: 'categoryId = ?',
          whereArgs: [categoryId],
        );
      } else {
        maps = await db.query('products');
      }
      return maps.map((e) => Product.fromMap(e)).toList();
    } catch (e) {
      debugPrint('DBHelper getProducts error: $e');
      return [];
    }
  }

  Future<Product?> getProductById(int id) async {
    try {
      final db = await database;
      final maps = await db.query('products', where: 'id = ?', whereArgs: [id]);
      if (maps.isNotEmpty) return Product.fromMap(maps.first);
      return null;
    } catch (e) {
      debugPrint('DBHelper getProductById error: $e');
      return null;
    }
  }

  Future<int?> insertProduct(Product product) async {
    try {
      final db = await database;
      return await db.insert('products', product.toMap());
    } catch (e) {
      debugPrint('DBHelper insertProduct error: $e');
      return null;
    }
  }

  Future<bool> updateProduct(Product product) async {
    try {
      final db = await database;
      final count = await db.update(
        'products',
        product.toMap(),
        where: 'id = ?',
        whereArgs: [product.id],
      );
      return count > 0;
    } catch (e) {
      debugPrint('DBHelper updateProduct error: $e');
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    try {
      final db = await database;
      // Delete cart items related to this product to avoid orphan data
      await db.delete('cart_items', where: 'productId = ?', whereArgs: [id]);
      final count = await db.delete(
        'products',
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      debugPrint('DBHelper deleteProduct error: $e');
      return false;
    }
  }

  // --- Cart Items ---
  Future<List<CartItem>> getCartItems(int userId) async {
    try {
      final db = await database;
      final maps = await db.query(
        'cart_items',
        where: 'userId = ?',
        whereArgs: [userId],
      );
      return maps.map((e) => CartItem.fromMap(e)).toList();
    } catch (e) {
      debugPrint('DBHelper getCartItems error: $e');
      return [];
    }
  }

  Future<int?> insertCartItem(CartItem item) async {
    try {
      final db = await database;
      // check if exists
      final existing = await db.query(
        'cart_items',
        where: 'userId = ? AND productId = ?',
        whereArgs: [item.userId, item.productId],
      );
      if (existing.isNotEmpty) {
        final existingItem = CartItem.fromMap(existing.first);
        existingItem.quantity += item.quantity;
        await db.update(
          'cart_items',
          {'quantity': existingItem.quantity},
          where: 'id = ?',
          whereArgs: [existingItem.id],
        );
        return existingItem.id;
      }
      return await db.insert('cart_items', item.toMap());
    } catch (e) {
      debugPrint('DBHelper insertCartItem error: $e');
      return null;
    }
  }

  Future<bool> updateCartItemQuantity(int id, int quantity) async {
    try {
      final db = await database;
      final count = await db.update(
        'cart_items',
        {'quantity': quantity},
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      debugPrint('DBHelper updateCartItemQuantity error: $e');
      return false;
    }
  }

  Future<bool> deleteCartItem(int id) async {
    try {
      final db = await database;
      final count = await db.delete(
        'cart_items',
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      debugPrint('DBHelper deleteCartItem error: $e');
      return false;
    }
  }

  Future<bool> clearCart(int userId) async {
    try {
      final db = await database;
      final count = await db.delete(
        'cart_items',
        where: 'userId = ?',
        whereArgs: [userId],
      );
      return count > 0;
    } catch (e) {
      debugPrint('DBHelper clearCart error: $e');
      return false;
    }
  }

  // --- Orders ---
  Future<List<Order>> getOrders({int? userId}) async {
    try {
      final db = await database;
      List<Map<String, Object?>> maps;
      if (userId != null) {
        maps = await db.query(
          'orders',
          where: 'userId = ?',
          whereArgs: [userId],
          orderBy: 'createdAt DESC',
        );
      } else {
        maps = await db.query('orders', orderBy: 'createdAt DESC');
      }
      return maps.map((e) => Order.fromMap(e)).toList();
    } catch (e) {
      debugPrint('DBHelper getOrders error: $e');
      return [];
    }
  }

  Future<Order?> getOrderById(int id) async {
    try {
      final db = await database;
      final maps = await db.query('orders', where: 'id = ?', whereArgs: [id]);
      if (maps.isNotEmpty) return Order.fromMap(maps.first);
      return null;
    } catch (e) {
      debugPrint('DBHelper getOrderById error: $e');
      return null;
    }
  }

  Future<List<OrderItem>> getOrderItems(int orderId) async {
    try {
      final db = await database;
      final maps = await db.query(
        'order_items',
        where: 'orderId = ?',
        whereArgs: [orderId],
      );
      return maps.map((e) => OrderItem.fromMap(e)).toList();
    } catch (e) {
      debugPrint('DBHelper getOrderItems error: $e');
      return [];
    }
  }

  Future<bool> createOrder(Order order, List<CartItem> cartItems) async {
    try {
      final db = await database;
      await db.transaction((txn) async {
        // 1. Insert order
        final orderId = await txn.insert('orders', order.toMap());

        // 2. Insert order items & Reduce Stock
        for (var item in cartItems) {
          // get current product
          final prodMaps = await txn.query(
            'products',
            where: 'id = ?',
            whereArgs: [item.productId],
          );
          if (prodMaps.isEmpty)
            throw Exception('Product not found ${item.productId}');
          final prod = Product.fromMap(prodMaps.first);

          if (prod.stock < item.quantity) {
            throw Exception(
              'Sản phẩm "${prod.name}" không đủ số lượng tồn kho.',
            );
          }

          final orderItem = OrderItem(
            orderId: orderId,
            productId: item.productId,
            price: prod.price,
            quantity: item.quantity,
          );
          await txn.insert('order_items', orderItem.toMap());

          // Deduct stock
          await txn.update(
            'products',
            {'stock': prod.stock - item.quantity},
            where: 'id = ?',
            whereArgs: [prod.id],
          );
        }

        // 3. Clear Cart
        await txn.delete(
          'cart_items',
          where: 'userId = ?',
          whereArgs: [order.userId],
        );
      });
      return true;
    } catch (e) {
      debugPrint('DBHelper createOrder error: $e');
      return false; // Or throw to handle at provider level
    }
  }

  Future<bool> updateOrderStatus(int id, String status) async {
    try {
      final db = await database;
      final count = await db.update(
        'orders',
        {'status': status},
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      debugPrint('DBHelper updateOrderStatus error: $e');
      return false;
    }
  }
}
