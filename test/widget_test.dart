import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:time_tracker/main.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('time_tracker_test_');
    Hive.init(tempDir.path);
    await Hive.openBox('time_tracker_box');
  });

  tearDownAll(() {
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    }
  });

  testWidgets('TimeTrackerApp renders empty state smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TimeTrackerApp());

    expect(find.text('Time Tracking'), findsOneWidget);
    expect(find.text('No time entries yet!'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
