import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import '../data/soccer_player.dart';
import '../data/soccer_player_dao.dart';
import '../data/app_database.dart';
import '../l10n/app_localizations.dart';
import 'detail_page.dart';

/// Trang chính của app, hiển thị danh sách cầu thủ và form thêm mới.
///
/// Trang này xử lý toàn bộ logic chính bao gồm:
/// - Khởi tạo database khi mở app
/// - Hiển thị hướng dẫn lần đầu dùng app (dùng EncryptedSharedPreferences)
/// - Form nhập liệu để thêm cầu thủ mới
/// - ListView hiển thị danh sách
/// - Layout tự động thích nghi theo kích thước màn hình (phone/tablet)
class HomePage extends StatefulWidget {
  /// Callback để đổi ngôn ngữ toàn bộ app từ menu ActionBar.
  ///
  /// [onLocaleChange] nhận vào [Locale] mới và cập nhật lên MyApp.
  final void Function(Locale) onLocaleChange;

  /// Tạo HomePage với callback đổi ngôn ngữ bắt buộc
  const HomePage({super.key, required this.onLocaleChange});

  @override
  State<HomePage> createState() => _HomePageState();
}

/// State của [HomePage], quản lý toàn bộ dữ liệu và UI của trang chính
class _HomePageState extends State<HomePage> {
  /// Instance database Floor, null khi chưa khởi tạo xong
  AppDatabase? _database;

  /// DAO để thực hiện các thao tác CRUD với bảng soccer_player
  late final SoccerPlayerDao _playerDao;

  /// Danh sách cầu thủ đang hiển thị trên ListView
  List<SoccerPlayer> _players = [];

  /// Controller cho ô nhập tên cầu thủ
  final _nameController = TextEditingController();

  /// Controller cho ô nhập vị trí thi đấu
  final _positionController = TextEditingController();

  /// Controller cho ô nhập số áo
  final _jerseyController = TextEditingController();

  /// Controller cho ô nhập quốc tịch
  final _nationalityController = TextEditingController();

  /// Cầu thủ đang được chọn, dùng để hiển thị detail panel trên tablet.
  ///
  /// Null khi chưa có cầu thủ nào được chọn (hiển thị icon placeholder).
  SoccerPlayer? _selectedPlayer;

  @override
  void initState() {
    super.initState();
    _initDatabase();
    _checkAndShowInstructions();
  }

  /// Khởi tạo database Floor và load dữ liệu ban đầu.
  ///
  /// Gọi [_loadPlayers] sau khi database sẵn sàng để hiển thị
  /// các cầu thủ đã được lưu từ lần trước.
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

  /// Load tất cả cầu thủ từ database và cập nhật lên UI.
  ///
  /// Gọi sau mỗi lần thêm, xóa, hoặc cập nhật cầu thủ để refresh list.
  Future<void> _loadPlayers() async {
    final players = await _playerDao.findAllPlayers();
    setState(() {
      _players = players;
    });
  }

  /// Kiểm tra xem user đã xem hướng dẫn lần đầu chưa.
  ///
  /// Dùng [EncryptedSharedPreferences] để lưu trạng thái đã xem.
  /// Nếu chưa xem thì gọi [_showInstructionsDialog] để hiện dialog.
  Future<void> _checkAndShowInstructions() async {
    final prefs = EncryptedSharedPreferences();
    final seen = await prefs.getString('instructions_seen');
    if (seen != 'yes') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showInstructionsDialog();
      });
    }
  }

  /// Hiển thị AlertDialog hướng dẫn sử dụng app.
  ///
  /// Dialog này chỉ hiện một lần khi user mở app lần đầu tiên.
  /// Sau khi nhấn "Got it", trạng thái được lưu vào EncryptedSharedPreferences
  /// và sẽ không hiện lại nữa.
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

  /// Thêm cầu thủ mới vào database từ dữ liệu nhập trong form.
  ///
  /// Validate tên không được để trống trước khi lưu.
  /// Sau khi thêm thành công: clear form, refresh list, hiện Snackbar.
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

  /// Xóa một cầu thủ khỏi database sau khi user xác nhận qua AlertDialog.
  ///
  /// Hiện [AlertDialog] xác nhận trước khi thực sự xóa.
  /// Nếu đang xem cầu thủ đó trên tablet panel thì clear selection.
  /// Sau khi xóa: refresh list, hiện Snackbar thông báo.
  ///
  /// [player] là cầu thủ cần xóa.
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

  /// Cập nhật thông tin cầu thủ trong database.
  ///
  /// Gọi từ [DetailPage] sau khi user chỉnh sửa và nhấn Save.
  /// Refresh list và cập nhật [_selectedPlayer] nếu đang ở tablet mode.
  /// Hiện Snackbar sau khi cập nhật thành công.
  ///
  /// [updatedPlayer] là object chứa thông tin mới, phải có id.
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

  /// Build widget form nhập liệu để thêm cầu thủ mới.
  ///
  /// Gồm 4 TextField: tên, vị trí, số áo, quốc tịch và nút Add.
  /// [loc] là object dịch thuật để lấy label text.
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

  /// Build ListView hiển thị danh sách tất cả cầu thủ.
  ///
  /// Hiển thị thông báo nếu list trống.
  /// Mỗi item có: avatar số áo, tên, vị trí và quốc tịch.
  /// Tap vào item: phone → navigate sang [DetailPage], tablet → cập nhật panel.
  ///
  /// [loc] là object dịch thuật.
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

  /// Build panel chi tiết bên phải dành riêng cho tablet layout.
  ///
  /// Hiện icon placeholder khi [_selectedPlayer] là null.
  /// Hiện [DetailPage] embedded khi đã chọn một cầu thủ.
  ///
  /// [loc] là object dịch thuật.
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

  /// Build layout thích nghi theo kích thước màn hình.
  ///
  /// Tablet/landscape (width > 720px): dùng Row với list bên trái
  /// và detail panel bên phải (Master-Detail pattern từ Week 9).
  ///
  /// Phone/portrait: dùng Column với form ở trên, list ở dưới.
  ///
  /// [loc] là object dịch thuật.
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
    // Dispose tất cả controllers để tránh memory leak
    _nameController.dispose();
    _positionController.dispose();
    _jerseyController.dispose();
    _nationalityController.dispose();
    super.dispose();
  }
}
