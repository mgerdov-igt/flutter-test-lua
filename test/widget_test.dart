import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mqtt_monitor/home_page.dart';
import 'package:mqtt_monitor/mqtt_service.dart';

void main() {
  testWidgets('App renders MQTT Monitor title', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final service = MqttService(
      brokerUri: 'tcp://localhost:1883',
      subscriberId: 'test-subscriber',
    );
    await tester.pumpWidget(
      MaterialApp(home: HomePage(mqttService: service)),
    );
    expect(find.text('MQTT Monitor'), findsOneWidget);
    expect(find.text('Barcode'), findsOneWidget);
    expect(find.text('Printer'), findsOneWidget);
    service.disconnect();
  });
}
