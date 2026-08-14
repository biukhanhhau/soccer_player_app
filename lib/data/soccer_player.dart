import 'package:floor/floor.dart';

/// Represents a soccer player stored in the database.
///
/// Floor maps this class to the 'soccer_player' table in SQLite.
/// Each instance of this class is one row in that table.
@Entity(tableName: 'soccer_player')
class SoccerPlayer {
  /// Auto-generated primary key.
  ///
  /// This will be null before the player is saved to the database.
  /// Floor assigns the value automatically after inserting.
  @PrimaryKey(autoGenerate: true)
  final int? id;

  /// Full name of the player (e.g. "Cristiano Ronaldo")
  final String name;

  /// Playing position on the field (e.g. "Forward", "Midfielder", "Defender", "Goalkeeper")
  final String position;

  /// Jersey number worn during matches, usually 1-99
  final int jerseyNumber;

  /// Country the player represents (e.g. "Portugal", "Brazil")
  final String nationality;

  /// Creates a new SoccerPlayer instance.
  ///
  /// [id] is optional - leave it null when creating a new player to insert.
  /// All other fields are required.
  SoccerPlayer({
    this.id,
    required this.name,
    required this.position,
    required this.jerseyNumber,
    required this.nationality,
  });
}
