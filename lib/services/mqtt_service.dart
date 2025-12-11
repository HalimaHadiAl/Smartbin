import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  late MqttServerClient _client;
  final String _server = 'test.mosquitto.org'; // Public MQTT broker for testing
  final int _port = 1883;
  final String _clientId = 'smartbin_flutter_client_${DateTime.now().millisecondsSinceEpoch}';

  final StreamController<MqttReceivedMessage> _messageStreamController = StreamController<MqttReceivedMessage>.broadcast();
  Stream<MqttReceivedMessage> get messageStream => _messageStreamController.stream;

  Future<void> connect() async {
    _client = MqttServerClient(_server, _clientId);
    _client.port = _port;
    _client.logging(on: kDebugMode);

    final connMess = MqttConnectMessage()
        .withClientIdentifier(_clientId)
        // Uncomment if authentication is needed
        // .authenticateAs('username', 'password')
        .withWillTopic('willtopic') // If you set a will, it gets sent on disconnect
        .withWillMessage('Will message')
        .startClean() // Non persistent session
        .withWillQos(MqttQos.atMostOnce);

    _client.connectionMessage = connMess;

    try {
      await _client.connect();
      debugPrint('Connected to MQTT broker');

      // Subscribe to incoming data topic
      _client.subscribe('bin/+/data', MqttQos.atMostOnce);

      // Listen for messages
      _client.updates!.listen((List<MqttReceivedMessage<MqttMessage>> c) {
        for (MqttReceivedMessage<MqttMessage> rec in c) {
          final MqttPublishMessage recMess = rec.payload as MqttPublishMessage;
          final String message = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);

          // Forward the message to subscribers
          _messageStreamController.add(rec);

          debugPrint('Received message: $message from topic: ${rec.topic}');
        }
      });
    } catch (e) {
      debugPrint('MQTT connection failed: $e');
      _client.disconnect();
    }
  }

  void publishOpenCommand(String smartBinId) {
    if (_client.connectionStatus?.state == MqttConnectionState.connected) {
      final MqttClientPayloadBuilder builder = MqttClientPayloadBuilder();
      builder.addString(jsonEncode({'command': 'OPEN', 'smartbin_id': smartBinId}));

      _client.publishMessage('bin/$smartBinId/open', MqttQos.exactlyOnce, builder.payload!);
      debugPrint('Published OPEN command for $smartBinId');
    } else {
      debugPrint('Not connected to MQTT broker');
    }
  }

  void publishCloseCommand(String smartBinId) {
    if (_client.connectionStatus?.state == MqttConnectionState.connected) {
      final MqttClientPayloadBuilder builder = MqttClientPayloadBuilder();
      builder.addString(jsonEncode({'command': 'CLOSE', 'smartbin_id': smartBinId}));

      _client.publishMessage('bin/$smartBinId/close', MqttQos.exactlyOnce, builder.payload!);
      debugPrint('Published CLOSE command for $smartBinId');
    } else {
      debugPrint('Not connected to MQTT broker');
    }
  }

  void subscribeToBinData(String smartBinId) {
    if (_client.connectionStatus?.state == MqttConnectionState.connected) {
      _client.subscribe('bin/$smartBinId/data', MqttQos.atMostOnce);
      debugPrint('Subscribed to data topic for $smartBinId');
    }
  }

  void disconnect() {
    _client.disconnect();
    _messageStreamController.close();
    debugPrint('Disconnected from MQTT broker');
  }

  MqttServerClient get client => _client;
}