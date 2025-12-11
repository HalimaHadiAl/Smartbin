import 'dart:async';
import 'package:barcode_scan2/barcode_scan2.dart';

class BarcodeScannerService {
  static Future<String?> scanQRCode() async {
    try {
      var options = const ScanOptions(
        strings: {
          'cancel': 'Cancel',
          'flash_on': 'Flash on',
          'flash_off': 'Flash off',
        },
      );

      var result = await BarcodeScanner.scan(options: options);

      if (result.type == ResultType.Barcode) {
        String scannedData = result.rawContent;

        // Validate SmartBin ID format (e.g., SMARTBIN04)
        if (_isValidSmartBinId(scannedData)) {
          return scannedData;
        } else {
          // Return error message instead of showing dialog here
          throw FormatException('Invalid SmartBin ID format. Expected format: SmartBin01, SmartBin02, etc.');
        }
      }
      return null;
    } on FormatException {
      // Re-throw to be handled by caller
      rethrow;
    } catch (e) {
      // Re-throw to be handled by caller
      rethrow;
    }
  }

  static bool _isValidSmartBinId(String id) {
    // Check if the ID matches the expected format (e.g., SmartBin01, SmartBin02, etc.)
    RegExp regExp = RegExp(r'^SmartBin\d{1,3}$', caseSensitive: false);
    return regExp.hasMatch(id);
  }
}