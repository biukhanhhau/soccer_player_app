import 'package:floor/floor.dart';

/// Entity class đại diện cho một cầu thủ bóng đá trong database
/// @Entity annotation cho Floor biết đây là một bảng trong SQLite
@Entity(tableName: 'soccer_player')
class SoccerPlayer {
  /// ID tự động tăng, là khóa chính của bảng
  @PrimaryKey(autoGenerate: true)
  final int? id;

  /// Tên đầy đủ của cầu thủ
  final String name;

  /// Vị trí thi đấu, ví dụ: Forward, Midfielder, Defender, Goalkeeper
  final String position;

  /// Số áo thi đấu
  final int jerseyNumber;

  /// Quốc tịch của cầu thủ
  final String nationality;

  SoccerPlayer({
    this.id,
    required this.name,
    required this.position,
    required this.jerseyNumber,
    required this.nationality,
  });
}
