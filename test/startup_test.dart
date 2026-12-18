import 'dart:async';
import 'dart:io';

import 'package:fieldlog/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opening failure stays recoverable without clearing data', (
    t,
  ) async {
    var calls = 0;
    final second = Completer<Directory>();
    await t.pumpWidget(
      Startup(
        directory: () async {
          if (++calls == 1) throw const FileSystemException();
          return second.future;
        },
      ),
    );
    await t.pumpAndSettle();
    expect(find.text("Couldn't open saved visits."), findsOneWidget);
    await t.tap(find.text('Try again'));
    await t.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    second.completeError(const FileSystemException());
    await t.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
    expect(calls, 2);
  });
}
