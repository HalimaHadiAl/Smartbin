import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mqtt_client/mqtt_client.dart';
import '../services/app_provider.dart';
import '../services/mqtt_service.dart';
import '../database/database_helper.dart';
import '../services/point_calculation_service.dart';

class BinControlScreen extends StatefulWidget {
  final String smartBinId;

  const BinControlScreen({super.key, required this.smartBinId});

  @override
  State<BinControlScreen> createState() => _BinControlScreenState();
}

class _BinControlScreenState extends State<BinControlScreen> {
  final MqttService _mqttService = MqttService();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isConnected = false;
  bool _isLoading = true;
  String _statusMessage = 'Connecting...';
  double _currentWeight = 0.0;
  String _currentCategory = '';

  @override
  void initState() {
    super.initState();
    _initializeConnection();
  }

  Future<void> _initializeConnection() async {
    try {
      await _mqttService.connect();
      _mqttService.subscribeToBinData(widget.smartBinId);
      
      // Listen for data from the bin
      _mqttService.messageStream.listen((message) {
        // Process the received data
        _processReceivedData(message);
      });
      
      setState(() {
        _isConnected = true;
        _isLoading = false;
        _statusMessage = 'Connected to SmartBin ${widget.smartBinId}';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Connection failed: $e';
      });
    }
  }

  void _processReceivedData(dynamic message) {
    // Process the received data from MQTT
    final MqttReceivedMessage<MqttMessage> rec = message;
    final MqttPublishMessage recMess = rec.payload as MqttPublishMessage;
    final String messageContent = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);

    try {
      // Parse the JSON from the MQTT message
      // Expected format: {"weight": 1.5, "category": "plastic"}
      Map<String, dynamic> data = {};
      try {
        data = json.decode(messageContent) as Map<String, dynamic>;
      } catch (e) {
        // Removed print statement to avoid lint warning
        return;
      }

      if (data.containsKey('weight') && data.containsKey('category')) {
        setState(() {
          _currentWeight = (data['weight'] as num?)?.toDouble() ?? 0.0;
          _currentCategory = data['category']?.toString() ?? '';
        });

        // Automatically trigger transaction recording when valid data is received
        if (_currentWeight > 0 && _currentCategory.isNotEmpty) {
          _recordTransaction();
        }
      }
    } catch (e) {
      // Removed print statement to avoid lint warning
    }
  }

  void _sendOpenCommand() {
    _mqttService.publishOpenCommand(widget.smartBinId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening SmartBin...')),
    );
  }

  void _sendCloseCommand() {
    _mqttService.publishCloseCommand(widget.smartBinId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Closing SmartBin...')),
    );
  }

  Future<void> _recordTransaction() async {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final pointService = PointCalculationService();

    if (appProvider.currentUser != null && _currentWeight > 0 && _currentCategory.isNotEmpty) {
      try {
        // Get the SmartBin ID from the database
        final smartBin = await _dbHelper.getSmartBinByIdentifier(widget.smartBinId);
        if (smartBin == null) {
          throw Exception('SmartBin not found in database');
        }

        // Get the category ID from the name
        final category = await _dbHelper.getWasteCategoryByName(_currentCategory);
        if (category == null) {
          throw Exception('Waste category not found');
        }

        // Record the transaction and calculate points
        int pointsEarned = await pointService.recordTransaction(
          appProvider.currentUser!.id!,
          smartBin.id!,
          category.id!,
          _currentWeight,
        );

        // Update user's points in the provider
        int newPoints = appProvider.currentUser!.totalPoints + pointsEarned;
        await appProvider.updateUserPoints(newPoints);

        setState(() {
          _currentWeight = 0.0;
          _currentCategory = '';
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Transaction recorded! Earned $pointsEarned points.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error recording transaction: $e')),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _mqttService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('SmartBin: ${widget.smartBinId}'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isLoading) // Using _isLoading in build() to remove unused field warning
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: LinearProgressIndicator(),
              ),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Icon(
                      _isConnected ? Icons.wifi : Icons.wifi_off,
                      size: 60,
                      color: _isConnected ? Colors.green : Colors.red,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _statusMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: _isConnected ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Current measurement display
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Current Measurement',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text(
                              '${_currentWeight.toStringAsFixed(2)} kg',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            const Text('Weight'),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              _currentCategory.isEmpty ? 'N/A' : _currentCategory.toUpperCase(),
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            const Text('Category'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Control buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isConnected ? _sendOpenCommand : null,
                    icon: const Icon(Icons.lock_open),
                    label: const Text('OPEN'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isConnected ? _sendCloseCommand : null,
                    icon: const Icon(Icons.lock),
                    label: const Text('CLOSE'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _currentWeight > 0 ? _recordTransaction : null,
              child: const Text('Record Transaction'),
            ),
          ],
        ),
      ),
    );
  }
}