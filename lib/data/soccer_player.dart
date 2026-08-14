import 'package:floor/floor.dart';

/// Đại diện cho một cầu thủ bóng đá trong database.
///
/// Class này được Floor map thành bảng `soccer_player` trong SQLite.
/// Mỗi instance là một hàng trong bảng đó.
@Entity(tableName: 'soccer_player')
class SoccerPlayer {
  /// ID tự động tăng, là khóa chính của bảng.
  ///
  /// Sẽ là `null` khi chưa lưu vào database, sau khi insert
  /// thì Floor sẽ tự gán giá trị.
  @PrimaryKey(autoGenerate: true)
  final int? id;

  /// Tên đầy đủ của cầu thủ.
  ///
  /// Ví dụ: "Cristiano Ronaldo", "Lionel Messi"
  final String name;

  /// Vị trí thi đấu trên sân.
  ///
  /// Ví dụ: "Forward", "Midfielder", "Defender", "Goalkeeper"
  final String position;

  /// Số áo thi đấu của cầu thủ.
  ///
  /// Thường là số từ 1 đến 99.
  final int jerseyNumber;

  /// Quốc tịch của cầu thủ.
  ///
  /// Ví dụ: "Portugal", "Argentina", "Brazil"
  final String nationality;

  /// Tạo một instance SoccerPlayer mới.
  ///
  /// [id] không bắt buộc (null nếu chưa lưu vào DB).
  /// Các trường còn lại đều bắt buộc phải có.
  SoccerPlayer({
    this.id,
    required this.name,
    required this.position,
    required this.jerseyNumber,
    required this.nationality,
  });
}
