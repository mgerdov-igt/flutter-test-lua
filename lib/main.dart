import 'package:flutter/material.dart';

import 'home_page.dart';
import 'mqtt_service.dart';

// Broker URI and subscriber ID — edit to match your broker.
const String _brokerUri = 'tcp://localhost:1883';
const String _subscriberId = 'aor-subscriber';

void main() {
  final service = MqttService(brokerUri: _brokerUri, subscriberId: _subscriberId);
  service.connect();
  runApp(MqttMonitorApp(mqttService: service));
}

class MqttMonitorApp extends StatefulWidget {
  final MqttService mqttService;

  const MqttMonitorApp({super.key, required this.mqttService});

  @override
  State<MqttMonitorApp> createState() => _MqttMonitorAppState();
}

class _MqttMonitorAppState extends State<MqttMonitorApp> {
  @override
  void dispose() {
    widget.mqttService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MQTT Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: HomePage(mqttService: widget.mqttService),
    );
  }
}
