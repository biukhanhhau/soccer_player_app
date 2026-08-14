// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  SoccerPlayerDao? _soccerPlayerDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `soccer_player` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `name` TEXT NOT NULL, `position` TEXT NOT NULL, `jerseyNumber` INTEGER NOT NULL, `nationality` TEXT NOT NULL)');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  SoccerPlayerDao get soccerPlayerDao {
    return _soccerPlayerDaoInstance ??=
        _$SoccerPlayerDao(database, changeListener);
  }
}

class _$SoccerPlayerDao extends SoccerPlayerDao {
  _$SoccerPlayerDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _soccerPlayerInsertionAdapter = InsertionAdapter(
            database,
            'soccer_player',
            (SoccerPlayer item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'position': item.position,
                  'jerseyNumber': item.jerseyNumber,
                  'nationality': item.nationality
                }),
        _soccerPlayerUpdateAdapter = UpdateAdapter(
            database,
            'soccer_player',
            ['id'],
            (SoccerPlayer item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'position': item.position,
                  'jerseyNumber': item.jerseyNumber,
                  'nationality': item.nationality
                }),
        _soccerPlayerDeletionAdapter = DeletionAdapter(
            database,
            'soccer_player',
            ['id'],
            (SoccerPlayer item) => <String, Object?>{
                  'id': item.id,
                  'name': item.name,
                  'position': item.position,
                  'jerseyNumber': item.jerseyNumber,
                  'nationality': item.nationality
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<SoccerPlayer> _soccerPlayerInsertionAdapter;

  final UpdateAdapter<SoccerPlayer> _soccerPlayerUpdateAdapter;

  final DeletionAdapter<SoccerPlayer> _soccerPlayerDeletionAdapter;

  @override
  Future<List<SoccerPlayer>> findAllPlayers() async {
    return _queryAdapter.queryList(
        'SELECT * FROM soccer_player ORDER BY name ASC',
        mapper: (Map<String, Object?> row) => SoccerPlayer(
            id: row['id'] as int?,
            name: row['name'] as String,
            position: row['position'] as String,
            jerseyNumber: row['jerseyNumber'] as int,
            nationality: row['nationality'] as String));
  }

  @override
  Future<SoccerPlayer?> findPlayerById(int id) async {
    return _queryAdapter.query('SELECT * FROM soccer_player WHERE id = ?1',
        mapper: (Map<String, Object?> row) => SoccerPlayer(
            id: row['id'] as int?,
            name: row['name'] as String,
            position: row['position'] as String,
            jerseyNumber: row['jerseyNumber'] as int,
            nationality: row['nationality'] as String),
        arguments: [id]);
  }

  @override
  Future<void> insertPlayer(SoccerPlayer player) async {
    await _soccerPlayerInsertionAdapter.insert(
        player, OnConflictStrategy.abort);
  }

  @override
  Future<void> updatePlayer(SoccerPlayer player) async {
    await _soccerPlayerUpdateAdapter.update(player, OnConflictStrategy.abort);
  }

  @override
  Future<void> deletePlayer(SoccerPlayer player) async {
    await _soccerPlayerDeletionAdapter.delete(player);
  }
}
