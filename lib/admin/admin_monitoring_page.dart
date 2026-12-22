import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations_de.dart';
import 'widgets/admin_monitoring_v2_section.dart';
import 'models/monitoring_overview.dart';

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
  MonitoringOverview? _data;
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

    MonitoringOverview? nextData;
    String? nextError;

    if (FirebaseAuth.instance.currentUser == null) {
      nextError = 'error0';
    } else {
      try {
        final result = await _functions
            .httpsCallable('monitoringV2GetOverview')
            .call();
        if (result.data is Map) {
          nextData = MonitoringOverview.fromResponse(result.data);
        } else {
          nextError = 'error1';
        }
      } on FormatException {
        nextError = 'error1';
      } on FirebaseFunctionsException catch (error) {
        if (error.code == 'permission-denied' ||
            error.code == 'unauthenticated') {
          nextError = 'error2';
        } else if (error.code == 'not-found') {
          nextError = 'error3';
        } else if (error.code == 'failed-precondition') {
          nextError = 'error4';
        } else {
          nextError = 'error5';
        }
      } catch (_) {
        nextError = 'error5';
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
    final l10n = AppLocalizationsDe();
    final error = switch (_error) {
      'error0' => l10n.monitoringV2Error0,
      'error1' => l10n.monitoringV2Error1,
      'error2' => l10n.monitoringV2Error2,
      'error3' => l10n.monitoringV2Error3,
      'error4' => l10n.monitoringV2Error4,
      'error5' => l10n.monitoringV2Error5,
      _ => null,
    };
    return Scaffold(
      appBar: AppBar(
        title: const Text('FilaLog Monitoring'),
        actions: <Widget>[
          IconButton(
            onPressed: _loading ? null : _load,
            tooltip: l10n.monitoringV2Refresh,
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
                        error: error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
