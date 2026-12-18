import 'dart:io';

import '../domain/visit.dart';
import '../domain/api.dart';
export '../domain/api.dart';

enum Scenario {
  normal('Normal'),
  offline('Offline'),
  slow('Slow response'),
  fail('Fail next request'),
  lost('Accept but lose reply'),
  limited('Rate limited'),
  rejected('Reject visit'),
  malformed('Invalid confirmation');

  const Scenario(this.label);
  final String label;
}

class FakeApi implements VisitApi {
  FakeApi(
    this.server, {
    this.settings,
    this.connected,
    this.delay = const Duration(milliseconds: 850),
  });
  final VisitRepository server;
  final Duration delay;
  final File? settings;
  final Future<bool> Function()? connected;
  Future<void> restore() async {
    try {
      final config = settings;
      if (config != null &&
          await config.exists() &&
          await config.readAsString() == 'offline') {
        mode = Scenario.offline;
      }
    } on FileSystemException {
      /* Demo settings never block local saving. */
    }
  }

  Future<void> select(Scenario value) async {
    mode = value;
    try {
      await settings?.writeAsString(
        value == Scenario.offline ? 'offline' : 'normal',
        flush: true,
      );
    } on FileSystemException {
      /* Keep the setting for this session. */
    }
  }

  Scenario mode = Scenario.normal;
  @override
  Future<Receipt> upload(Visit v) async {
    if (connected != null && !await connected!()) {
      throw const UploadFailure('offline');
    }
    final scenario = mode;
    if (scenario == Scenario.fail || scenario == Scenario.lost) {
      mode = Scenario.normal;
    }
    await Future<void>.delayed(
      scenario == Scenario.slow ? const Duration(seconds: 18) : delay,
    );
    switch (scenario) {
      case Scenario.offline:
        throw const UploadFailure('offline');
      case Scenario.fail:
        throw const UploadFailure('unavailable');
      case Scenario.limited:
        throw const UploadFailure('throttled', wait: Duration(seconds: 30));
      case Scenario.rejected:
        throw const UploadFailure('rejected', permanent: true);
      default:
        break;
    }
    // Independent database commit. A timed-out upload can still reach the server.
    try {
      await server.save(v.entry, v.when);
    } on StateError {
      throw const UploadFailure('conflict', permanent: true);
    }
    if (scenario == Scenario.lost) throw const UploadFailure('unconfirmed');
    return (
      id: v.id,
      digest: scenario == Scenario.malformed ? '' : v.digest,
      token: 'receipt-${v.id}',
    );
  }
}
