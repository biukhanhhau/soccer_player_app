import 'package:flutter/material.dart';
import '../data/soccer_player.dart';
import '../l10n/app_localizations.dart';

/// Trang chi tiết của một cầu thủ bóng đá.
///
/// Widget này có 2 chế độ hoạt động:
/// - **Phone mode** ([isEmbedded] = false): hiển thị trong Scaffold riêng
///   với AppBar, user navigate vào từ ListView
/// - **Tablet mode** ([isEmbedded] = true): nhúng vào panel bên phải
///   của Master-Detail layout trong [HomePage]
///
/// Hỗ trợ 2 chế độ hiển thị:
/// - **View mode**: xem thông tin cầu thủ với các nút Update và Delete
/// - **Edit mode**: chỉnh sửa thông tin với các TextField và nút Save
class DetailPage extends StatefulWidget {
  /// Cầu thủ cần hiển thị thông tin
  final SoccerPlayer player;

  /// Callback được gọi khi user nhấn nút Delete và xác nhận xóa.
  ///
  /// Hàm này async và xử lý việc xóa database + hiện AlertDialog
  /// bên trong [HomePage].
  final Future<void> Function(SoccerPlayer) onDelete;

  /// Callback được gọi khi user lưu thông tin chỉnh sửa.
  ///
  /// [onUpdate] nhận vào [SoccerPlayer] mới với thông tin đã cập nhật.
  final Future<void> Function(SoccerPlayer) onUpdate;

  /// True nếu widget này đang nhúng trong tablet layout.
  ///
  /// Mặc định là false (phone mode). Khi true, widget không bọc
  /// trong Scaffold riêng mà trả thẳng body content.
  final bool isEmbedded;

  /// Callback để đóng detail panel trong tablet mode.
  ///
  /// Chỉ dùng khi [isEmbedded] = true. Gọi khi user nhấn nút Close,
  /// set [HomePage._selectedPlayer] về null.
  final VoidCallback? onClose;

  /// Tạo DetailPage với player và các callback cần thiết
  const DetailPage({
    super.key,
    required this.player,
    required this.onDelete,
    required this.onUpdate,
    this.isEmbedded = false,
    this.onClose,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

/// State của [DetailPage], quản lý chế độ view/edit và form controllers
class _DetailPageState extends State<DetailPage> {
  /// Controller cho ô nhập tên trong edit mode
  late TextEditingController _nameController;

  /// Controller cho ô nhập vị trí trong edit mode
  late TextEditingController _positionController;

  /// Controller cho ô nhập số áo trong edit mode
  late TextEditingController _jerseyController;

  /// Controller cho ô nhập quốc tịch trong edit mode
  late TextEditingController _nationalityController;

  /// True khi đang ở chế độ chỉnh sửa, false khi chỉ xem
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.player.name);
    _positionController = TextEditingController(text: widget.player.position);
    _jerseyController =
        TextEditingController(text: widget.player.jerseyNumber.toString());
    _nationalityController =
        TextEditingController(text: widget.player.nationality);
  }

  @override
  void didUpdateWidget(DetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cập nhật lại form khi user chọn cầu thủ khác trong tablet mode
    if (oldWidget.player.id != widget.player.id) {
      _nameController.text = widget.player.name;
      _positionController.text = widget.player.position;
      _jerseyController.text = widget.player.jerseyNumber.toString();
      _nationalityController.text = widget.player.nationality;
      setState(() {
        _isEditing = false;
      });
    }
  }

  /// Lưu thay đổi của user vào database qua callback [widget.onUpdate].
  ///
  /// Tạo object [SoccerPlayer] mới từ dữ liệu trong controllers,
  /// giữ nguyên [SoccerPlayer.id] để update đúng hàng trong DB.
  /// Sau khi lưu, thoát khỏi edit mode.
  Future<void> _saveChanges() async {
    final jerseyNum = int.tryParse(_jerseyController.text.trim()) ?? 0;

    final updated = SoccerPlayer(
      id: widget.player.id,
      name: _nameController.text.trim(),
      position: _positionController.text.trim(),
      jerseyNumber: jerseyNum,
      nationality: _nationalityController.text.trim(),
    );

    await widget.onUpdate(updated);
    setState(() {
      _isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    Widget body = SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar lớn hiển thị số áo
          Center(
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.blue.shade700,
              child: Text(
                '#${widget.player.jerseyNumber}',
                style: const TextStyle(
                  fontSize: 28,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          if (_isEditing) ...[
            // Edit mode: hiển thị TextFields
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: loc.translate('playerName'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _positionController,
              decoration: InputDecoration(
                labelText: loc.translate('position'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _jerseyController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: loc.translate('jerseyNumber'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _nationalityController,
              decoration: InputDecoration(
                labelText: loc.translate('nationality'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveChanges,
                    child: Text(loc.translate('update')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _isEditing = false),
                    child: Text(loc.translate('cancel')),
                  ),
                ),
              ],
            ),
          ] else ...[
            // View mode: hiển thị thông tin dạng text
            _infoRow(Icons.person, loc.translate('playerName'), widget.player.name),
            _infoRow(Icons.sports_soccer, loc.translate('position'), widget.player.position),
            _infoRow(Icons.tag, loc.translate('jerseyNumber'), '#${widget.player.jerseyNumber}'),
            _infoRow(Icons.flag, loc.translate('nationality'), widget.player.nationality),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => setState(() => _isEditing = true),
                    icon: const Icon(Icons.edit),
                    label: Text(loc.translate('update')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await widget.onDelete(widget.player);
                      if (!widget.isEmbedded && mounted) {
                        // ignore: use_build_context_synchronously
                        Navigator.of(context).pop();
                      }
                    },
                    icon: const Icon(Icons.delete),
                    label: Text(loc.translate('delete')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            // Nút Close chỉ hiện trên tablet mode
            if (widget.isEmbedded) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.close),
                  label: Text(loc.translate('close')),
                ),
              ),
            ],
          ],
        ],
      ),
    );

    // Phone mode: bọc trong Scaffold với AppBar
    if (!widget.isEmbedded) {
      return Scaffold(
        appBar: AppBar(
          title: Text(loc.translate('detailsTitle')),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
        ),
        body: body,
      );
    }

    // Tablet mode: trả thẳng body không cần Scaffold
    return body;
  }

  /// Build một dòng thông tin gồm icon, label và giá trị.
  ///
  /// Dùng để hiển thị từng trường thông tin của cầu thủ trong view mode.
  /// [icon] là biểu tượng đại diện cho trường.
  /// [label] là tên trường (đã được dịch).
  /// [value] là giá trị cần hiển thị.
  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue.shade700),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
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
