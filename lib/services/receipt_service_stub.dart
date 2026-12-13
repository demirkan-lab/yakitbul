import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../models/fuel_receipt.dart';

class ReceiptService {
  static bool get supported => false;

  Future<List<FuelReceipt>> load() async => const [];

  Future<FuelReceipt> add(XFile file, {String note = ''}) {
    throw UnsupportedError('Fiş kaydı bu platformda desteklenmiyor.');
  }

  Future<void> delete(FuelReceipt receipt) async {}

  Future<Uint8List?> bytes(FuelReceipt receipt) async => null;
}
