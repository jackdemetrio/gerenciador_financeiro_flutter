import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/movimentacao.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('financeiro.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE movimentacoes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        descricao TEXT NOT NULL,
        valor REAL NOT NULL,
        tipo TEXT NOT NULL,
        categoria TEXT NOT NULL,
        data TEXT NOT NULL
      )
    ''');
  }

  // Cadastrar movimentação
  Future<int> inserir(Movimentacao movimentacao) async {
    final db = await instance.database;

    return await db.insert(
      'movimentacoes',
      movimentacao.toMap(),
    );
  }

  // Listar movimentações
  Future<List<Movimentacao>> listar() async {
    final db = await instance.database;

    final resultado = await db.query(
      'movimentacoes',
      orderBy: 'data DESC, id DESC',
    );

    return resultado
        .map((map) => Movimentacao.fromMap(map))
        .toList();
  }

  // Atualizar movimentação
  Future<int> atualizar(Movimentacao movimentacao) async {
    final db = await instance.database;

    return await db.update(
      'movimentacoes',
      movimentacao.toMap(),
      where: 'id = ?',
      whereArgs: [movimentacao.id],
    );
  }

  // Excluir movimentação
  Future<int> excluir(int id) async {
    final db = await instance.database;

    return await db.delete(
      'movimentacoes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}