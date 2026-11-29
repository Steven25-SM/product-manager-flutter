
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';

class DatabaseHelper {
  // Patrón Singleton: una sola instancia de la base de datos.
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // Obtener la base de datos o crearla si todavía no existe.
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('product_manager.db');
    return _database!;
  }

  // Inicializar el archivo SQLite.
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Crear la tabla de productos.
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        api_id INTEGER UNIQUE,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        stock INTEGER NOT NULL,
        category TEXT NOT NULL,
        image_url TEXT
      )
    ''');
  }

  // CREATE: registrar un producto.
  Future<int> insertProduct(Product product) async {
    final db = await database;

    return await db.insert(
      'products',
      product.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ: obtener todos los productos.
  Future<List<Product>> getAllProducts() async {
    final db = await database;

    final result = await db.query(
      'products',
      orderBy: 'id DESC',
    );

    return result.map((map) => Product.fromMap(map)).toList();
  }

  // READ: obtener un producto por su ID.
  Future<Product?> getProductById(int id) async {
    final db = await database;

    final result = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Product.fromMap(result.first);
  }

  // UPDATE: actualizar un producto.
  Future<int> updateProduct(Product product) async {
    if (product.id == null) {
      throw ArgumentError('El producto necesita un ID para actualizarse.');
    }

    final db = await database;

    return await db.update(
      'products',
      product.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  // DELETE: eliminar un producto.
  Future<int> deleteProduct(int id) async {
    final db = await database;

    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Importar productos de la API evitando duplicados.
  Future<void> importApiProducts(List<Product> products) async {
    final db = await database;

    final batch = db.batch();

    for (final product in products) {
      if (product.apiId == null) continue;

      final values = product.toMap()..remove('id');

      batch.insert(
        'products',
        values,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await batch.commit(noResult: true);
  }

  // Cerrar la conexión con SQLite.
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
