import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'soccer_player.dart';
import 'soccer_player_dao.dart';

// File này được Floor generate tự động sau khi chạy build_runner
part 'app_database.g.dart';

/// Class database chính của app
/// @Database annotation khai báo version và danh sách Entity
@Database(version: 1, entities: [SoccerPlayer])
abstract class AppDatabase extends FloorDatabase {
  /// Getter để truy cập DAO
  SoccerPlayerDao get soccerPlayerDao;
}
