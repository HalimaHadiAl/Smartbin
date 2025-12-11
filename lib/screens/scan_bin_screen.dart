import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/smartbin.dart';
import '../services/barcode_service.dart';
import '../screens/bin_control_screen.dart';

class ScanBinScreen extends StatefulWidget {
  const ScanBinScreen({super.key});

  @override
  State<ScanBinScreen> createState() => _ScanBinScreenState();
}

class _ScanBinScreenState extends State<ScanBinScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan SmartBin'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.qr_code_scanner,
                size: 120,
                color: Colors.green.shade700,
              ),
              const SizedBox(height: 30),
              const Text(
                'Scan the QR code on the SmartBin to start',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 50),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _scanQRCode,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scan SmartBin QR Code'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: CircularProgressIndicator(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _scanQRCode() async {
    setState(() {
      _isLoading = true;
    });

    try {
      String? smartBinId = await BarcodeScannerService.scanQRCode();

      if (smartBinId != null) {
        // Check if this SmartBin exists in our database, if not, add it
        SmartBin? existingBin = await _dbHelper.getSmartBinByIdentifier(smartBinId);
        if (existingBin == null) {
          SmartBin newBin = SmartBin(binIdentifier: smartBinId);
          await _dbHelper.insertSmartBin(newBin);
        }

        if (mounted) {
          // Navigate to the bin control screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BinControlScreen(smartBinId: smartBinId),
            ),
          );
        }
      }
    } on FormatException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error scanning: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}