import 'package:floor/floor.dart';
import 'soccer_player.dart';

/// DAO (Data Access Object) cho bảng `soccer_player`.
///
/// Interface này định nghĩa tất cả các thao tác database cần dùng.
/// Floor sẽ tự động generate class implement từ các annotation bên dưới.
/// Xem file `app_database.g.dart` để thấy code được generate ra.
@dao
abstract class SoccerPlayerDao {
  /// Lấy tất cả cầu thủ trong database, xếp theo tên A đến Z.
  ///
  /// Trả về danh sách rỗng nếu database chưa có dữ liệu nào.
  @Query('SELECT * FROM soccer_player ORDER BY name ASC')
  Future<List<SoccerPlayer>> findAllPlayers();

  /// Thêm một cầu thủ mới vào database.
  ///
  /// Floor sẽ tự gán [SoccerPlayer.id] sau khi insert thành công.
  /// [player] là đối tượng cần lưu, id nên để null.
  @insert
  Future<void> insertPlayer(SoccerPlayer player);

  /// Xóa một cầu thủ khỏi database.
  ///
  /// Floor dùng [SoccerPlayer.id] để tìm đúng hàng cần xóa.
  /// [player] phải có id khác null thì mới xóa được.
  @delete
  Future<void> deletePlayer(SoccerPlayer player);

  /// Cập nhật thông tin của một cầu thủ đã có trong database.
  ///
  /// Floor dùng [SoccerPlayer.id] để tìm đúng hàng cần cập nhật.
  /// [player] phải có id khác null.
  @update
  Future<void> updatePlayer(SoccerPlayer player);

  /// Tìm một cầu thủ theo id.
  ///
  /// Trả về `null` nếu không tìm thấy cầu thủ có id đó.
  /// [id] là khóa chính cần tìm.
  @Query('SELECT * FROM soccer_player WHERE id = :id')
  Future<SoccerPlayer?> findPlayerById(int id);
}
