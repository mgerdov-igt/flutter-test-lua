import 'dart:async';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

/// Topics the monitor subscribes to.
enum MonitorTopic {
  barcode('or/dam/barcode'),
  printer('or/dam/printer');

  const MonitorTopic(this.topicName);
  final String topicName;
}

/// Status of the MQTT broker connection.
enum MqttConnectionStatus { disconnected, connecting, connected, error }

/// Received message from the broker.
class MqttMessage {
  final MonitorTopic topic;
  final String payload;
  final DateTime receivedAt;

  MqttMessage({
    required this.topic,
    required this.payload,
    required this.receivedAt,
  });
}

/// Manages the MQTT subscription and exposes streams for the UI.
class MqttService {
  final String brokerUri;
  final String subscriberId;

  static const _reconnectDelay = Duration(seconds: 5);

  MqttServerClient? _client;
  bool _disposed = false;

  final _statusController =
      StreamController<MqttConnectionStatus>.broadcast();
  final _messageController = StreamController<MqttMessage>.broadcast();

  MqttService({required this.brokerUri, required this.subscriberId});

  Stream<MqttConnectionStatus> get statusStream => _statusController.stream;
  Stream<MqttMessage> get messageStream => _messageController.stream;

  Future<void> connect() async {
    if (_disposed) return;
    _emit(_statusController, MqttConnectionStatus.connecting);

    final uri = Uri.tryParse(brokerUri);
    final host = uri?.host ?? brokerUri;
    final port = (uri?.hasPort == true) ? uri!.port : 1883;

    final client = MqttServerClient.withPort(host, subscriberId, port);
    client.logging(on: false);
    client.keepAlivePeriod = 30;
    client.autoReconnect = true;

    client.onConnected = () {
      _emit(_statusController, MqttConnectionStatus.connected);
      for (final t in MonitorTopic.values) {
        client.subscribe(t.topicName, MqttQos.atMostOnce);
      }
    };
    client.onDisconnected = () {
      if (!_disposed) {
        _emit(_statusController, MqttConnectionStatus.disconnected);
        Future.delayed(_reconnectDelay, connect);
      }
    };
    client.onAutoReconnected = () {
      _emit(_statusController, MqttConnectionStatus.connected);
    };

    client.updates?.listen((messages) {
      for (final msg in messages) {
        final topic = _topicFromString(msg.topic);
        if (topic == null) continue;
        final payload = MqttPublishPayload.bytesToStringAsString(
          (msg.payload as MqttPublishMessage).payload.message,
        );
        _emit(
          _messageController,
          MqttMessage(
            topic: topic,
            payload: payload,
            receivedAt: DateTime.now(),
          ),
        );
      }
    });

    try {
      client.connectionMessage = MqttConnectMessage()
          .withClientIdentifier(subscriberId)
          .startClean();
      await client.connect();
      _client = client;
    } catch (_) {
      _emit(_statusController, MqttConnectionStatus.error);
      client.disconnect();
      if (!_disposed) {
        Future.delayed(_reconnectDelay, connect);
      }
    }
  }

  void disconnect() {
    _disposed = true;
    _client?.disconnect();
    _client = null;
    _statusController.close();
    _messageController.close();
  }

  void _emit<T>(StreamController<T> ctrl, T value) {
    if (!ctrl.isClosed) ctrl.add(value);
  }

  MonitorTopic? _topicFromString(String name) {
    for (final t in MonitorTopic.values) {
      if (t.topicName == name) return t;
    }
    return null;
  }
}
