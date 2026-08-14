import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import '../data/soccer_player.dart';
import '../data/soccer_player_dao.dart';
import '../data/app_database.dart';
import '../l10n/app_localizations.dart';
import 'detail_page.dart';

/// Trang chính của app - hiển thị danh sách cầu thủ và form thêm mới
class HomePage extends StatefulWidget {
  /// Callback để đổi ngôn ngữ app từ parent widget
  final void Function(Locale) onLocaleChange;

  const HomePage({super.key, required this.onLocaleChange});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Database và DAO
  AppDatabase? _database;
  late final SoccerPlayerDao _playerDao;

  // Danh sách cầu thủ hiện tại trên UI
  List<SoccerPlayer> _players = [];

  // Controllers cho form nhập liệu
  final _nameController = TextEditingController();
  final _positionController = TextEditingController();
  final _jerseyController = TextEditingController();
  final _nationalityController = TextEditingController();

  // Cầu thủ đang được chọn (dùng cho tablet layout)
  SoccerPlayer? _selectedPlayer;

  @override
  void initState() {
    super.initState();
    _initDatabase();
    _checkAndShowInstructions();
  }

  /// Khởi tạo database, load dữ liệu cũ nếu có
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

  /// Load tất cả cầu thủ từ database vào list
  Future<void> _loadPlayers() async {
    final players = await _playerDao.findAllPlayers();
    setState(() {
      _players = players;
    });
  }

  /// Kiểm tra xem user đã xem hướng dẫn chưa
  /// Dùng EncryptedSharedPreferences để lưu trạng thái
  Future<void> _checkAndShowInstructions() async {
    final prefs = EncryptedSharedPreferences();
    final seen = await prefs.getString('instructions_seen');
    if (seen != 'yes') {
      // Đợi widget build xong rồi mới show dialog
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showInstructionsDialog();
      });
    }
  }

  /// Hiện dialog hướng dẫn sử dụng app
  Future<void> _showInstructionsDialog() async {
    final loc = AppLocalizations.of(context);
    await showDialog(
      context: context,
      barrierDismissible: false, // bắt buộc phải nhấn Got it mới đóng
      builder: (ctx) => AlertDialog(
        title: Text(loc.translate('instructionsTitle')),
        content: Text(loc.translate('instructions')),
        actions: [
          TextButton(
            onPressed: () async {
              // Lưu lại là đã xem rồi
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

  /// Thêm cầu thủ mới vào database và refresh list
  Future<void> _addPlayer() async {
    final loc = AppLocalizations.of(context);

    // Validate - không để trống tên
    if (_nameController.text.trim().isEmpty) return;

    // Parse số áo, nếu gõ lung tung thì để 0
    final jerseyNum = int.tryParse(_jerseyController.text.trim()) ?? 0;

    final newPlayer = SoccerPlayer(
      name: _nameController.text.trim(),
      position: _positionController.text.trim(),
      jerseyNumber: jerseyNum,
      nationality: _nationalityController.text.trim(),
    );

    await _playerDao.insertPlayer(newPlayer);
    await _loadPlayers();

    // Clear form sau khi thêm
    _nameController.clear();
    _positionController.clear();
    _jerseyController.clear();
    _nationalityController.clear();

    // Báo thêm thành công bằng Snackbar
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.translate('playerAdded'))),
      );
    }
  }

  /// Xóa cầu thủ khỏi database sau khi user xác nhận
  Future<void> _deletePlayer(SoccerPlayer player) async {
    final loc = AppLocalizations.of(context);

    // Hiện AlertDialog xác nhận trước khi xóa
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
        // Nếu đang xem player này trên tablet thì clear selection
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

  /// Cập nhật thông tin cầu thủ trong database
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

  /// Build phần form nhập liệu thêm cầu thủ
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

  /// Build danh sách cầu thủ (ListView)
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
            title: Text(player.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${player.position} • ${player.nationality}'),
            onTap: () {
              final size = MediaQuery.of(context).size;
              // Kiểm tra có phải tablet/landscape không - theo Week 9
              final isTablet = size.width > size.height && size.width > 720;

              if (isTablet) {
                // Tablet: hiện detail ngay bên phải
                setState(() {
                  _selectedPlayer = player;
                });
              } else {
                // Phone: navigate sang trang mới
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

  /// Build trang detail cho tablet (hiển thị bên phải ListView)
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

  /// Reactive layout - tự động chọn layout dựa vào kích thước màn hình
  Widget _reactiveLayout(AppLocalizations loc) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > size.height && size.width > 720;

    if (isTablet) {
      // Tablet layout: list bên trái, detail bên phải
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
      // Phone layout: list + form theo chiều dọc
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
          // Menu đổi ngôn ngữ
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
          // Còn đang load database thì hiện loading
          ? const Center(child: CircularProgressIndicator())
          : _reactiveLayout(loc),
    );
  }

  @override
  void dispose() {
    // Nhớ dispose controllers để tránh memory leak
    _nameController.dispose();
    _positionController.dispose();
    _jerseyController.dispose();
    _nationalityController.dispose();
    super.dispose();
  }
}
