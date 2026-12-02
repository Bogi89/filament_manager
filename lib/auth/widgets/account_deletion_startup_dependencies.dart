import 'package:firebase_auth/firebase_auth.dart';

import '../../services/account_deletion_service.dart';
import '../../services/account_deletion_status_service.dart';
import '../../state/app_state.dart';
import '../services/account_deletion_transition_service.dart';

/// Entry point for the deletion UI after its current service call settles.
class AccountDeletionRecoveryHandoff {
  const AccountDeletionRecoveryHandoff(this.enterRecovery);
  final Future<void> Function() enterRecovery;
}

class AccountDeletionStartupDependencies {
  const AccountDeletionStartupDependencies();

  bool get passwordAvailable => _hasProvider('password');
  bool get googleAvailable => _hasProvider('google.com');

  bool _hasProvider(String id) => FirebaseAuth.instance.currentUser
      ?.providerData.any((provider) => provider.providerId == id) ?? false;

  AppState createAppState() => AppState();

  AccountDeletionTransitionService createTransitionService(AppState state) =>
      AccountDeletionTransitionService.forAppState(state);

  AccountDeletionService createDeletionService(
    AppState state,
    AccountDeletionStatusService journal,
  ) => AccountDeletionService.firebase(state, journal);
}
