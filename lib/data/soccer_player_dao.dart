import 'package:floor/floor.dart';
import 'soccer_player.dart';

/// DAO (Data Access Object) for the soccer_player table.
///
/// This interface defines all the database operations we need.
/// Floor generates the actual implementation automatically based on the annotations.
/// Check 'app_database.g.dart' to see the generated code.
@dao
abstract class SoccerPlayerDao {
  /// Gets all players from the database, sorted alphabetically by name.
  ///
  /// Returns an empty list if there are no players saved yet.
  @Query('SELECT * FROM soccer_player ORDER BY name ASC')
  Future<List<SoccerPlayer>> findAllPlayers();

  /// Inserts a new player into the database.
  ///
  /// Floor will auto-assign the [SoccerPlayer.id] after inserting.
  /// Pass a player with id = null.
  @insert
  Future<void> insertPlayer(SoccerPlayer player);

  /// Deletes a player from the database.
  ///
  /// Floor uses [SoccerPlayer.id] to find the right row to delete.
  /// Make sure the player object has a non-null id.
  @delete
  Future<void> deletePlayer(SoccerPlayer player);

  /// Updates an existing player's information.
  ///
  /// Floor matches by [SoccerPlayer.id] to update the correct row.
  @update
  Future<void> updatePlayer(SoccerPlayer player);

  /// Finds a single player by their id.
  ///
  /// Returns null if no player with that [id] exists.
  @Query('SELECT * FROM soccer_player WHERE id = :id')
  Future<SoccerPlayer?> findPlayerById(int id);
}
