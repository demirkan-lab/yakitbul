import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/fuel_receipt.dart';

class ReceiptService {
  static const _key = 'fuel_receipts';

  static bool get supported => true;

  Future<List<FuelReceipt>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    try {
      final list = (jsonDecode(raw) as List)
          .map((item) => FuelReceipt.fromJson(item as Map<String, dynamic>))
          .toList();

      final existing = <FuelReceipt>[];
      for (final receipt in list) {
        if (await File(receipt.imagePath).exists()) {
          existing.add(receipt);
        }
      }
      return existing;
    } catch (_) {
      return [];
    }
  }

  Future<FuelReceipt> add(XFile file, {String note = ''}) async {
    final docs = await getApplicationDocumentsDirectory();
    final folder = Directory('${docs.path}${Platform.pathSeparator}receipts');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final extension = _extension(file.name);
    final target = File(
      '${folder.path}${Platform.pathSeparator}$id$extension',
    );
    await File(file.path).copy(target.path);

    final receipt = FuelReceipt(
      id: id,
      imagePath: target.path,
      createdAt: DateTime.now(),
      note: note.trim(),
    );

    final receipts = await load();
    receipts.insert(0, receipt);
    await _save(receipts);
    return receipt;
  }

  Future<void> delete(FuelReceipt receipt) async {
    try {
      final file = File(receipt.imagePath);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Dosya zaten silinmiş olabilir.
    }

    final receipts = await load();
    receipts.removeWhere((item) => item.id == receipt.id);
    await _save(receipts);
  }

  Future<Uint8List?> bytes(FuelReceipt receipt) async {
    try {
      final file = File(receipt.imagePath);
      if (!await file.exists()) return null;
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  Future<void> _save(List<FuelReceipt> receipts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(receipts.map((item) => item.toJson()).toList()),
    );
  }

  String _extension(String name) {
    final dot = name.lastIndexOf('.');
    if (dot < 0) return '.jpg';
    final ext = name.substring(dot).toLowerCase();
    return ext.length <= 6 ? ext : '.jpg';
  }
}
