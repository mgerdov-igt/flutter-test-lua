import 'dart:async';

import 'package:flutter/material.dart';

import 'mqtt_service.dart';

/// Root page: connection status bar + two event panels side by side.
class HomePage extends StatefulWidget {
  final MqttService mqttService;

  const HomePage({super.key, required this.mqttService});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  StreamSubscription<MqttConnectionStatus>? _statusSub;
  StreamSubscription<MqttMessage>? _messageSub;

  MqttConnectionStatus _status = MqttConnectionStatus.disconnected;
  final List<MqttMessage> _barcodeEvents = [];
  final List<MqttMessage> _printerEvents = [];

  static const int _maxEvents = 100;

  @override
  void initState() {
    super.initState();
    _statusSub = widget.mqttService.statusStream.listen((s) {
      setState(() => _status = s);
    });
    _messageSub = widget.mqttService.messageStream.listen((msg) {
      setState(() {
        final list = msg.topic == MonitorTopic.barcode
            ? _barcodeEvents
            : _printerEvents;
        list.insert(0, msg);
        if (list.length > _maxEvents) list.removeLast();
      });
    });
  }

  @override
  void dispose() {
    _statusSub?.cancel();
    _messageSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MQTT Monitor'),
        actions: [_ConnectionChip(status: _status)],
      ),
      body: Row(
        children: [
          Expanded(
            child: _EventPanel(
              title: 'Barcode',
              topic: 'or/dam/barcode',
              icon: Icons.qr_code_scanner,
              color: Colors.blue,
              events: _barcodeEvents,
              onClear: () => setState(() => _barcodeEvents.clear()),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: _EventPanel(
              title: 'Printer',
              topic: 'or/dam/printer',
              icon: Icons.print_outlined,
              color: Colors.teal,
              events: _printerEvents,
              onClear: () => setState(() => _printerEvents.clear()),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Status chip in AppBar ────────────────────────────────────────────────────

class _ConnectionChip extends StatelessWidget {
  final MqttConnectionStatus status;

  const _ConnectionChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      MqttConnectionStatus.connected => ('Connected', Colors.green),
      MqttConnectionStatus.connecting => ('Connecting…', Colors.orange),
      MqttConnectionStatus.disconnected => ('Disconnected', Colors.grey),
      MqttConnectionStatus.error => ('Error', Colors.red),
    };
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Chip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        backgroundColor: color.withValues(alpha: 0.15),
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        padding: EdgeInsets.zero,
        labelPadding: const EdgeInsets.symmetric(horizontal: 8),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

// ── Single topic event panel ─────────────────────────────────────────────────

class _EventPanel extends StatelessWidget {
  final String title;
  final String topic;
  final IconData icon;
  final Color color;
  final List<MqttMessage> events;
  final VoidCallback onClear;

  const _EventPanel({
    required this.title,
    required this.topic,
    required this.icon,
    required this.color,
    required this.events,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: color.withValues(alpha: 0.08),
          child: Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: color,
                    ),
                  ),
                  Text(
                    topic,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                '${events.length} events',
                style:
                    Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: events.isEmpty ? null : onClear,
                icon: const Icon(Icons.clear_all, size: 14),
                label: const Text('Clear'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        // Event list
        Expanded(
          child: events.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 40, color: Colors.grey.shade300),
                      const SizedBox(height: 8),
                      Text(
                        'Waiting for events…',
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  itemCount: events.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, indent: 12, endIndent: 12),
                  itemBuilder: (context, index) {
                    final e = events[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatTime(e.receivedAt),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: Colors.grey),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            e.payload,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    final ms = dt.millisecond.toString().padLeft(3, '0');
    return '$h:$m:$s.$ms';
  }
}
