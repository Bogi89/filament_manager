import 'dart:async';

import '../../state/app_state.dart';

enum AccountDeletionTransitionPhase { idle, retiring, ready, failed }

/// Coordinates a single handoff. The gate owns and disposes the AppState.
/// Call only after the deletion service has settled its current operation.
class AccountDeletionTransitionService {
  AccountDeletionTransitionService({required Future<void> Function() retire})
      : _retire = retire;

  factory AccountDeletionTransitionService.forAppState(AppState state) =>
      AccountDeletionTransitionService(
        retire: state.retireForAccountDeletionRecovery,
      );

  final Future<void> Function() _retire;
  Future<void>? _transition;
  AccountDeletionTransitionPhase _phase = AccountDeletionTransitionPhase.idle;

  AccountDeletionTransitionPhase get phase => _phase;
  bool get blocksNormalOperation =>
      _phase != AccountDeletionTransitionPhase.idle;

  /// A failed retirement is terminal for this instance. Never resume normal
  /// operation or create a replacement AppState after an uncertain retirement.
  Future<void> enterRecovery() {
    final existing = _transition;
    if (existing != null) return existing;

    final completion = Completer<void>();
    _transition = completion.future;
    _phase = AccountDeletionTransitionPhase.retiring;
    unawaited(_run(completion));
    return completion.future;
  }

  Future<void> _run(Completer<void> completion) async {
    try {
      await _retire();
      _phase = AccountDeletionTransitionPhase.ready;
      completion.complete();
    } catch (error, stack) {
      _phase = AccountDeletionTransitionPhase.failed;
      completion.completeError(error, stack);
    }
  }
}
