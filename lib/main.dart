import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/photos.dart';
import 'data/fake_api.dart';
import 'data/store.dart';
import 'presentation/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Startup());
}

class Startup extends StatefulWidget {
  const Startup({super.key, this.directory = getApplicationSupportDirectory});
  final Future<Directory> Function() directory;
  @override
  State<Startup> createState() => _StartupState();
}

class _StartupState extends State<Startup> {
  Store? db, server;
  late FakeApi api;
  bool failed = false;
  String? recovered;
  @override
  void initState() {
    super.initState();
    open();
  }

  Future<void> open() async {
    setState(() => failed = false);
    Store? local;
    try {
      final dir = await widget.directory();
      local = Store.open(File('${dir.path}/visits.sqlite'));
      await local.ready();
      recovered = await Photos().recover(local);
      server = Store.open(File('${dir.path}/simulated.sqlite'));
      api = FakeApi(
        server!,
        connected: () async {
          final links = await Connectivity().checkConnectivity();
          return links.any((link) => link != ConnectivityResult.none);
        },
        settings: File('${dir.path}/demo-mode'),
      );
      await api.restore();
      db = local;
    } catch (_) {
      failed = true;
      try {
        await local?.close();
      } catch (_) {
        /* Preserve the original database for retry. */
      }
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext c) {
    if (db != null) return FieldLog(db: db!, api: api, recovered: recovered);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('FieldLog', style: label),
              const SizedBox(height: 16),
              if (failed) ...[
                const Text("Couldn't open saved visits."),
                TextButton(onPressed: open, child: const Text('Try again')),
              ] else
                const CircularProgressIndicator(
                  semanticsLabel: 'Opening saved visits',
                ),
            ],
          ),
        ),
      ),
    );
  }
}
