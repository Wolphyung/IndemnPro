import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/claim.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  
  DatabaseHelper._init();
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('indemnpro.db');
    return _database!;
  }
  
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    
    return await openDatabase(
      path,
      version: 6,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }
  
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE,
        password TEXT,
        name TEXT,
        role TEXT,
        departement TEXT,
        created_at TEXT
      )
    ''');
    
    await db.execute('''
      CREATE TABLE claims(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        type TEXT,
        amount REAL,
        date TEXT,
        status TEXT,
        description TEXT,
        created_at TEXT,
        image_path TEXT,
        validated_by INTEGER,
        validated_at TEXT
      )
    ''');
    
    await db.execute('''
      CREATE TABLE IF NOT EXISTS comments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        claim_id INTEGER,
        user_id INTEGER,
        comment TEXT,
        created_at TEXT
      )
    ''');
    
    await _insertAllUsers(db);
  }
  
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 6) {
      try {
        await db.execute('ALTER TABLE users ADD COLUMN departement TEXT');
        await db.execute('ALTER TABLE users ADD COLUMN created_at TEXT');
        await db.execute('ALTER TABLE claims ADD COLUMN validated_by INTEGER');
        await db.execute('ALTER TABLE claims ADD COLUMN validated_at TEXT');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS comments(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            claim_id INTEGER,
            user_id INTEGER,
            comment TEXT,
            created_at TEXT
          )
        ''');
      } catch (e) {
        print('Colonnes existantes');
      }
    }
  }
  
  Future<void> _insertAllUsers(Database db) async {
    // Employé
    await db.insert('users', {
      'email': 'jean@rh.mg',
      'password': 'password123',
      'name': 'Jean Dupont',
      'role': 'employe',
      'departement': 'Commercial',
      'created_at': DateTime.now().toIso8601String(),
    });
    
    // Manager
    await db.insert('users', {
      'email': 'marie@manager.mg',
      'password': 'password123',
      'name': 'Marie Martin',
      'role': 'manager',
      'departement': 'Commercial',
      'created_at': DateTime.now().toIso8601String(),
    });
    
    // RH
    await db.insert('users', {
      'email': 'sophie@rh.mg',
      'password': 'password123',
      'name': 'Sophie Dubois',
      'role': 'rh',
      'departement': 'RH',
      'created_at': DateTime.now().toIso8601String(),
    });
    
    // Finance
    await db.insert('users', {
      'email': 'philippe@finance.mg',
      'password': 'password123',
      'name': 'Philippe Bernard',
      'role': 'finance',
      'departement': 'Finance',
      'created_at': DateTime.now().toIso8601String(),
    });
    
    // Directeur
    await db.insert('users', {
      'email': 'thomas@directeur.mg',
      'password': 'password123',
      'name': 'Thomas Lefebvre',
      'role': 'directeur',
      'departement': 'Direction',
      'created_at': DateTime.now().toIso8601String(),
    });
    
    // Admin
    await db.insert('users', {
      'email': 'admin@indemnpro.mg',
      'password': 'admin123',
      'name': 'Administrateur',
      'role': 'admin',
      'departement': 'IT',
      'created_at': DateTime.now().toIso8601String(),
    });
    
    // Demandes de test
    await db.insert('claims', {
      'user_id': 1,
      'type': 'Transport domicile',
      'amount': 45000,
      'date': '2026-05-01',
      'status': 'en_attente',
      'description': 'Déplacement pour réunion client',
      'created_at': DateTime.now().toIso8601String(),
      'image_path': null,
    });
    
    await db.insert('claims', {
      'user_id': 1,
      'type': 'Repas midi',
      'amount': 15000,
      'date': '2026-05-02',
      'status': 'approuve',
      'description': 'Repas avec client',
      'created_at': DateTime.now().toIso8601String(),
      'image_path': null,
    });
    
    await db.insert('claims', {
      'user_id': 2,
      'type': 'Formation',
      'amount': 95000,
      'date': '2026-05-03',
      'status': 'en_attente',
      'description': 'Formation management',
      'created_at': DateTime.now().toIso8601String(),
      'image_path': null,
    });
  }
  
  Future<User?> login(String email, String password) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }
  
  Future<bool> isEmailExists(String email) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return maps.isNotEmpty;
  }
  
  Future<int> updatePassword(String email, String newPassword) async {
    final db = await database;
    return await db.update(
      'users',
      {'password': newPassword},
      where: 'email = ?',
      whereArgs: [email],
    );
  }
  
  Future<int> addClaim(Claim claim) async {
    try {
      final db = await database;
      return await db.insert('claims', claim.toMap());
    } catch (e) {
      print('Erreur: $e');
      return -1;
    }
  }
  
  Future<List<Claim>> getUserClaims(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'claims',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => Claim.fromMap(maps[i]));
  }
  
  Future<List<Claim>> getAllClaims() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'claims',
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => Claim.fromMap(maps[i]));
  }
  
  Future<List<User>> getAllUsers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users', orderBy: 'name');
    return List.generate(maps.length, (i) => User.fromMap(maps[i]));
  }
  
  Future<int> addUser(User user) async {
    final db = await database;
    user.createdAt = DateTime.now().toIso8601String();
    return await db.insert('users', user.toMap());
  }
  
  Future<int> updateUserRole(int userId, String newRole) async {
    final db = await database;
    return await db.update(
      'users',
      {'role': newRole},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }
  
  Future<int> deleteUser(int userId) async {
    final db = await database;
    return await db.delete('users', where: 'id = ?', whereArgs: [userId]);
  }
  
  Future<String> getUserNameById(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      columns: ['name'],
      where: 'id = ?',
      whereArgs: [userId],
    );
    if (maps.isNotEmpty) return maps.first['name'];
    return 'Inconnu';
  }
  
  Future<int> updateClaimStatus(int id, String status, {int? validatedBy}) async {
    final db = await database;
    final Map<String, dynamic> data = {
      'status': status,
      'validated_at': DateTime.now().toIso8601String(),
    };
    if (validatedBy != null) {
      data['validated_by'] = validatedBy;
    }
    return await db.update('claims', data, where: 'id = ?', whereArgs: [id]);
  }
  
  Future<int> addComment(int claimId, int userId, String comment) async {
    final db = await database;
    return await db.insert('comments', {
      'claim_id': claimId,
      'user_id': userId,
      'comment': comment,
      'created_at': DateTime.now().toIso8601String(),
    });
  }
  
  Future<List<Map<String, dynamic>>> getCommentsForClaim(int claimId) async {
    final db = await database;
    return await db.query(
      'comments',
      where: 'claim_id = ?',
      whereArgs: [claimId],
      orderBy: 'created_at ASC',
    );
  }
  
  Future<Map<String, int>> getStatsByRole() async {
    final db = await database;
    final result = <String, int>{};
    final List<Map<String, dynamic>> maps = await db.query('users');
    for (var user in maps) {
      final role = user['role'];
      result[role] = (result[role] ?? 0) + 1;
    }
    return result;
  }
  
  Future<double> getTotalAmountAll() async {
    final db = await database;
    final result = await db.rawQuery('SELECT SUM(amount) as total FROM claims');
    return result.first['total'] as double? ?? 0.0;
  }
  
  Future<int> getTotalClaimsCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM claims');
    return result.first['count'] as int;
  }
}
