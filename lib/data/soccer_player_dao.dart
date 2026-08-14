import 'package:floor/floor.dart';
import 'soccer_player.dart';

/// DAO (Data Access Object) cho bảng soccer_player
/// Đây là interface, Floor sẽ tự generate code thực thi
@dao
abstract class SoccerPlayerDao {
  /// Lấy tất cả cầu thủ trong database, xếp theo tên A-Z
  @Query('SELECT * FROM soccer_player ORDER BY name ASC')
  Future<List<SoccerPlayer>> findAllPlayers();

  /// Thêm một cầu thủ mới vào database
  @insert
  Future<void> insertPlayer(SoccerPlayer player);

  /// Xóa một cầu thủ khỏi database theo object (dùng id để match)
  @delete
  Future<void> deletePlayer(SoccerPlayer player);

  /// Cập nhật thông tin cầu thủ (dùng id để match)
  @update
  Future<void> updatePlayer(SoccerPlayer player);

  /// Lấy một cầu thủ cụ thể theo id
  @Query('SELECT * FROM soccer_player WHERE id = :id')
  Future<SoccerPlayer?> findPlayerById(int id);
}
