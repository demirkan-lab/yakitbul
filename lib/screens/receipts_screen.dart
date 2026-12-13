import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../models/fuel_receipt.dart';
import '../services/receipt_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

class ReceiptsScreen extends StatefulWidget {
  const ReceiptsScreen({super.key});

  @override
  State<ReceiptsScreen> createState() => _ReceiptsScreenState();
}

class _ReceiptsScreenState extends State<ReceiptsScreen> {
  final ReceiptService _service = ReceiptService();
  final ImagePicker _picker = ImagePicker();

  List<FuelReceipt> _receipts = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final receipts = await _service.load();
    if (!mounted) return;
    setState(() {
      _receipts = receipts;
      _loading = false;
    });
  }

  Future<void> _addFrom(ImageSource source) async {
    if (!ReceiptService.supported) {
      _showMessage('Fiş kaydı bu platformda desteklenmiyor.');
      return;
    }

    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 78,
        maxWidth: 1800,
      );
      if (file == null || !mounted) return;

      final note = await _askNote();
      if (note == null || !mounted) return;

      await _service.add(file, note: note);
      await _load();
      if (!mounted) return;
      _showMessage('Yakıt fişi kaydedildi.');
    } catch (error) {
      _showMessage('Fiş kaydedilemedi: $error');
    }
  }

  Future<String?> _askNote() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fiş notu'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Örn. Erbaa Shell, 500 TL',
            prefixIcon: Icon(Icons.edit_note_rounded),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _delete(FuelReceipt receipt) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fişi sil?'),
        content: const Text('Fiş fotoğrafı cihazdan silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _service.delete(receipt);
    await _load();
  }

  Future<void> _share(FuelReceipt receipt) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: 'Yakıt fişim • ${formatDate(receipt.createdAt)}',
          files: [XFile(receipt.imagePath)],
        ),
      );
    } catch (_) {
      _showMessage('Fiş paylaşılamadı.');
    }
  }

  void _preview(FuelReceipt receipt) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      receipt.note.isEmpty
                          ? formatDate(receipt.createdAt)
                          : receipt.note,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Flexible(
              child: FutureBuilder<Uint8List?>(
                future: _service.bytes(receipt),
                builder: (context, snapshot) {
                  final bytes = snapshot.data;
                  if (bytes == null) {
                    return const Padding(
                      padding: EdgeInsets.all(30),
                      child: Text('Fotoğraf bulunamadı.'),
                    );
                  }
                  return Image.memory(bytes, fit: BoxFit.contain);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Kamera ile çek'),
              onTap: () {
                Navigator.pop(context);
                _addFrom(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Galeriden seç'),
              onTap: () {
                Navigator.pop(context);
                _addFrom(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final surface = theme.colorScheme.surface;
    final ink = theme.colorScheme.onSurface;
    final muted = dark ? const Color(0xFF9FB3C8) : kMuted;
    final border = dark ? const Color(0xFF22314A) : const Color(0xFFE5EDF3);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yakıt Fişlerim'),
        actions: [
          IconButton(
            onPressed: _showAddSheet,
            tooltip: 'Fiş ekle',
            icon: const Icon(Icons.add_a_photo_outlined),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _receipts.isEmpty
              ? EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Henüz fiş yok',
                  message:
                      'Aldığın yakıtın fişini fotoğrafla; tarih, not ve görsel '
                      'cihazında saklansın.',
                  action: FilledButton.icon(
                    onPressed: _showAddSheet,
                    icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                    label: const Text('Fiş ekle'),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                  itemCount: _receipts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final receipt = _receipts[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: border),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _preview(receipt),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(11),
                                  child: SizedBox(
                                    width: 68,
                                    height: 68,
                                    child: FutureBuilder<Uint8List?>(
                                      future: _service.bytes(receipt),
                                      builder: (context, snapshot) {
                                        final bytes = snapshot.data;
                                        if (bytes == null) {
                                          return Container(
                                            color: theme.colorScheme.primary
                                                .withValues(alpha: 0.08),
                                            child: Icon(
                                              Icons.receipt_long_outlined,
                                              color:
                                                  theme.colorScheme.primary,
                                            ),
                                          );
                                        }
                                        return Image.memory(
                                          bytes,
                                          fit: BoxFit.cover,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        receipt.note.isEmpty
                                            ? 'Yakıt fişi'
                                            : receipt.note,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: ink,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        formatDate(receipt.createdAt),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _share(receipt),
                                  tooltip: 'Paylaş',
                                  icon: Icon(
                                    Icons.share_outlined,
                                    size: 19,
                                    color: muted,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _delete(receipt),
                                  tooltip: 'Sil',
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 19,
                                    color: Color(0xFFB91C1C),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
