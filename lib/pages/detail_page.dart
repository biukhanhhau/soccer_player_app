import 'package:flutter/material.dart';
import '../data/soccer_player.dart';
import '../l10n/app_localizations.dart';

/// Trang chi tiết của một cầu thủ
/// Có thể dùng độc lập (phone) hoặc nhúng vào layout (tablet)
class DetailPage extends StatefulWidget {
  /// Cầu thủ cần hiển thị
  final SoccerPlayer player;

  /// Callback khi user nhấn Delete
  final Future<void> Function(SoccerPlayer) onDelete;

  /// Callback khi user nhấn Update
  final Future<void> Function(SoccerPlayer) onUpdate;

  /// True nếu trang này đang nhúng trong tablet layout
  final bool isEmbedded;

  /// Callback để đóng panel (chỉ dùng khi isEmbedded = true)
  final VoidCallback? onClose;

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

class _DetailPageState extends State<DetailPage> {
  // Controllers cho form edit
  late TextEditingController _nameController;
  late TextEditingController _positionController;
  late TextEditingController _jerseyController;
  late TextEditingController _nationalityController;

  /// Có đang ở chế độ chỉnh sửa không
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    // Điền thông tin cầu thủ vào các controller
    _nameController = TextEditingController(text: widget.player.name);
    _positionController = TextEditingController(text: widget.player.position);
    _jerseyController = TextEditingController(text: widget.player.jerseyNumber.toString());
    _nationalityController = TextEditingController(text: widget.player.nationality);
  }

  @override
  void didUpdateWidget(DetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cập nhật lại form nếu player thay đổi (tablet mode)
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

  /// Lưu thông tin đã chỉnh sửa
  Future<void> _saveChanges() async {
    final jerseyNum = int.tryParse(_jerseyController.text.trim()) ?? 0;

    // Tạo object mới với id cũ để update đúng record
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
          // Avatar lớn với số áo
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
            // Chế độ chỉnh sửa - hiện các TextField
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
            // Chế độ xem - hiện thông tin dạng text
            _infoRow(Icons.person, loc.translate('playerName'), widget.player.name),
            _infoRow(Icons.sports_soccer, loc.translate('position'), widget.player.position),
            _infoRow(Icons.tag, loc.translate('jerseyNumber'), '#${widget.player.jerseyNumber}'),
            _infoRow(Icons.flag, loc.translate('nationality'), widget.player.nationality),
            const SizedBox(height: 24),

            // Nút Update và Delete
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
                      // Nếu là phone mode thì quay lại list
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

            // Nút Close - chỉ hiện trong tablet mode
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

    // Nếu là phone mode thì bọc trong Scaffold với AppBar riêng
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

    // Tablet mode: không cần Scaffold, trả về body thẳng
    return body;
  }

  /// Widget hiển thị một dòng thông tin có icon và label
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
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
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
