import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'soccer_player.dart';
import 'soccer_player_dao.dart';

// File .g.dart này được Floor tự generate sau khi chạy build_runner
part 'app_database.g.dart';

/// Database chính của app, dùng thư viện Floor.
///
/// Floor là một wrapper của SQLite cho Flutter, tương tự Room trên Android.
/// Annotation [@Database] khai báo version và danh sách các Entity (bảng).
///
/// Cách dùng:
/// ```dart
/// final database = await $FloorAppDatabase
///     .databaseBuilder('soccer_player_app.db')
///     .build();
/// final dao = database.soccerPlayerDao;
/// ```
@Database(version: 1, entities: [SoccerPlayer])
abstract class AppDatabase extends FloorDatabase {
  /// Getter để lấy DAO của bảng soccer_player.
  ///
  /// Dùng DAO này để thực hiện các thao tác CRUD với database.
  SoccerPlayerDao get soccerPlayerDao;
}
