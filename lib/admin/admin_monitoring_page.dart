import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'widgets/admin_monitoring_v2_section.dart';

/// Admin overview for aggregate monitoring only.
/// Authorization is enforced by the Firebase callable on the server.
class AdminMonitoringPage extends StatefulWidget {
  const AdminMonitoringPage({super.key});

  @override
  State<AdminMonitoringPage> createState() => _AdminMonitoringPageState();
}

class _AdminMonitoringPageState extends State<AdminMonitoringPage> {
  final FirebaseFunctions _functions = FirebaseFunctions.instanceFor(
    region: 'europe-west1',
  );

  bool _loading = true;
  Map<String, dynamic>? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    Map<String, dynamic>? nextData;
    String? nextError;

    if (FirebaseAuth.instance.currentUser == null) {
      nextError = 'Bitte mit dem Administratorkonto anmelden.';
    } else {
      try {
        final result = await _functions
            .httpsCallable('monitoringV2GetOverview')
            .call();
        if (result.data is Map) {
          nextData = Map<String, dynamic>.from(result.data as Map);
        } else {
          nextError = 'Die Statistikdaten konnten nicht gelesen werden.';
        }
      } on FirebaseFunctionsException catch (error) {
        if (error.code == 'permission-denied' ||
            error.code == 'unauthenticated') {
          nextError = 'Kein Zugriff auf die Administratorstatistik.';
        } else if (error.code == 'not-found') {
          nextError = 'Die Statistikfunktion ist noch nicht bereitgestellt.';
        } else if (error.code == 'failed-precondition') {
          nextError = 'Das Monitoring ist derzeit nicht freigeschaltet.';
        } else {
          nextError = 'Die Statistik ist derzeit nicht erreichbar.';
        }
      } catch (_) {
        nextError = 'Die Statistik ist derzeit nicht erreichbar.';
      }
    }

    if (!mounted) return;
    setState(() {
      _data = nextData;
      _error = nextError;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FilaLog Monitoring'),
        actions: <Widget>[
          IconButton(
            onPressed: _loading ? null : _load,
            tooltip: 'Aktualisieren',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: <Widget>[
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: AdminMonitoringV2Section(
                        data: _data,
                        error: _error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
