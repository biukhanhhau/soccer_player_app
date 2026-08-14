import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import '../data/soccer_player.dart';
import '../data/soccer_player_dao.dart';
import '../data/app_database.dart';
import '../l10n/app_localizations.dart';
import 'detail_page.dart';

/// Main page of the application displaying the player list and input form.
///
/// Handles major app state and logic including:
/// - Database initialization on launch
/// - First-time user instructions via EncryptedSharedPreferences
/// - Input fields for adding players
/// - ListView for displaying items
/// - Responsive layout switching (phone vs tablet master-detail)
class HomePage extends StatefulWidget {
  /// Callback function to update app locale globally from the app bar menu.
  final void Function(Locale) onLocaleChange;

  /// Creates a HomePage with the required locale change callback.
  const HomePage({super.key, required this.onLocaleChange});

  @override
  State<HomePage> createState() => _HomePageState();
}

/// State for [HomePage], managing local data list, database connections, and controllers.
class _HomePageState extends State<HomePage> {
  /// Floor database instance, null until initialized.
  AppDatabase? _database;

  /// DAO instance for executing CRUD queries on the soccer_player table.
  late final SoccerPlayerDao _playerDao;

  /// List of soccer players currently loaded into the UI.
  List<SoccerPlayer> _players = [];

  /// Text controller for player name field.
  final _nameController = TextEditingController();

  /// Text controller for player position field.
  final _positionController = TextEditingController();

  /// Text controller for jersey number field.
  final _jerseyController = TextEditingController();

  /// Text controller for player nationality field.
  final _nationalityController = TextEditingController();

  /// Currently selected player, used for the side panel on tablet layout.
  /// Null if no player is selected.
  SoccerPlayer? _selectedPlayer;

  @override
  void initState() {
    super.initState();
    _initDatabase();
    _checkAndShowInstructions();
  }

  /// Initializes the Floor database and loads stored records.
  Future<void> _initDatabase() async {
    final database = await $FloorAppDatabase
        .databaseBuilder('soccer_player_app.db')
        .build();
    setState(() {
      _database = database;
      _playerDao = database.soccerPlayerDao;
    });
    _loadPlayers();
  }

  /// Fetches all records from database and updates state.
  Future<void> _loadPlayers() async {
    final players = await _playerDao.findAllPlayers();
    setState(() {
      _players = players;
    });
  }

  /// Checks if instructions were already shown to user using EncryptedSharedPreferences.
  Future<void> _checkAndShowInstructions() async {
    final prefs = EncryptedSharedPreferences();
    final seen = await prefs.getString('instructions_seen');
    if (seen != 'yes') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showInstructionsDialog();
      });
    }
  }

  /// Displays instructions AlertDialog on first app launch.
  Future<void> _showInstructionsDialog() async {
    final loc = AppLocalizations.of(context);
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('instructionsTitle')),
        content: Text(loc.translate('instructions')),
        actions: [
          TextButton(
            onPressed: () async {
              final prefs = EncryptedSharedPreferences();
              await prefs.setString('instructions_seen', 'yes');
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(loc.translate('gotIt')),
          ),
        ],
      ),
    );
  }

  /// Adds a new player to the database using values from the text fields.
  Future<void> _addPlayer() async {
    final loc = AppLocalizations.of(context);
    if (_nameController.text.trim().isEmpty) return;

    final jerseyNum = int.tryParse(_jerseyController.text.trim()) ?? 0;

    final newPlayer = SoccerPlayer(
      name: _nameController.text.trim(),
      position: _positionController.text.trim(),
      jerseyNumber: jerseyNum,
      nationality: _nationalityController.text.trim(),
    );

    await _playerDao.insertPlayer(newPlayer);
    await _loadPlayers();

    _nameController.clear();
    _positionController.clear();
    _jerseyController.clear();
    _nationalityController.clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.translate('playerAdded'))),
      );
    }
  }

  /// Deletes a player from the database after confirmation via AlertDialog.
  Future<void> _deletePlayer(SoccerPlayer player) async {
    final loc = AppLocalizations.of(context);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('deleteConfirmTitle')),
        content: Text(loc.translate('deleteConfirmMessage')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(loc.translate('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              loc.translate('delete'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _playerDao.deletePlayer(player);
      setState(() {
        if (_selectedPlayer?.id == player.id) {
          _selectedPlayer = null;
        }
      });
      await _loadPlayers();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.translate('playerDeleted'))),
        );
      }
    }
  }

  /// Updates an existing player's record in the database.
  Future<void> _updatePlayer(SoccerPlayer updatedPlayer) async {
    final loc = AppLocalizations.of(context);
    await _playerDao.updatePlayer(updatedPlayer);
    setState(() {
      _selectedPlayer = updatedPlayer;
    });
    await _loadPlayers();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.translate('playerUpdated'))),
      );
    }
  }

  /// Builds the entry form for adding new soccer players.
  Widget _buildAddForm(AppLocalizations loc) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: loc.translate('playerName'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _positionController,
              decoration: InputDecoration(
                labelText: loc.translate('position'),
                border: const OutlineInputBorder(),
                hintText: 'Forward, Midfielder, Defender...',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _jerseyController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: loc.translate('jerseyNumber'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _nationalityController,
                    decoration: InputDecoration(
                      labelText: loc.translate('nationality'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _addPlayer,
              icon: const Icon(Icons.add),
              label: Text(loc.translate('addPlayer')),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the scrollable list of soccer players.
  Widget _buildPlayerList(AppLocalizations loc) {
    if (_players.isEmpty) {
      return Center(child: Text(loc.translate('noPlayers')));
    }

    return ListView.builder(
      itemCount: _players.length,
      itemBuilder: (ctx, index) {
        final player = _players[index];
        final isSelected = _selectedPlayer?.id == player.id;

        return Card(
          color: isSelected ? Colors.blue.shade50 : null,
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue,
              child: Text(
                '#${player.jerseyNumber}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(player.name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${player.position} • ${player.nationality}'),
            onTap: () {
              final size = MediaQuery.of(context).size;
              final isTablet = size.width > size.height && size.width > 720;

              if (isTablet) {
                setState(() {
                  _selectedPlayer = player;
                });
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DetailPage(
                      player: player,
                      onDelete: _deletePlayer,
                      onUpdate: _updatePlayer,
                    ),
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }

  /// Builds the right-side detail view panel for tablet layout mode.
  Widget _buildDetailPanel(AppLocalizations loc) {
    if (_selectedPlayer == null) {
      return const Center(
        child: Icon(Icons.sports_soccer, size: 80, color: Colors.grey),
      );
    }

    return DetailPage(
      player: _selectedPlayer!,
      onDelete: _deletePlayer,
      onUpdate: (updated) async {
        await _updatePlayer(updated);
      },
      isEmbedded: true,
      onClose: () {
        setState(() {
          _selectedPlayer = null;
        });
      },
    );
  }

  /// Builds responsive layout depending on screen width/orientation.
  Widget _reactiveLayout(AppLocalizations loc) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > size.height && size.width > 720;

    if (isTablet) {
      return Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              children: [
                _buildAddForm(loc),
                Expanded(child: _buildPlayerList(loc)),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            flex: 3,
            child: _buildDetailPanel(loc),
          ),
        ],
      );
    } else {
      return Column(
        children: [
          _buildAddForm(loc),
          Expanded(child: _buildPlayerList(loc)),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('appTitle')),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            tooltip: loc.translate('language'),
            onSelected: (lang) {
              widget.onLocaleChange(Locale(lang));
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'en',
                child: Text(loc.translate('english')),
              ),
              PopupMenuItem(
                value: 'fr',
                child: Text(loc.translate('french')),
              ),
            ],
          ),
        ],
      ),
      body: _database == null
          ? const Center(child: CircularProgressIndicator())
          : _reactiveLayout(loc),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _positionController.dispose();
    _jerseyController.dispose();
    _nationalityController.dispose();
    super.dispose();
  }
}
