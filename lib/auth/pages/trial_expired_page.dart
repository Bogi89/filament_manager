import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/consumer_information_link.dart';
import '../../widgets/subscription_cancellation_link.dart';
import '../../widgets/withdrawal_access_link.dart';
import '../../services/firestore_service.dart';
import '../../services/optional_monitoring_event.dart';
import '../../services/google_play_subscription_service.dart';
import '../../services/paddle_subscription_service.dart';
import '../widgets/account_deletion/account_deletion_entry.dart';
import '../widgets/account_deletion/account_deletion_entry_dependencies.dart';
import 'trial_expired_dependencies.dart';
import '../controllers/trial_expired_controller.dart';

class TrialExpiredPage extends StatefulWidget {
  const TrialExpiredPage({super.key, this.dependencies});

  final TrialExpiredDependencies? dependencies;

  @override
  State<TrialExpiredPage> createState() => _TrialExpiredPageState();
}

class _TrialExpiredPageState extends State<TrialExpiredPage> {
  bool _monthlyLoading = false;
  bool _yearlyLoading = false;
  bool _androidProductsLoading = false;
  bool _webCheckoutOpened = false;
  bool _purchaseCompleted = false;
  late final TrialExpiredDependencies _dependencies;
  late final TrialExpiredController _controller;
  late final AccountDeletionEntryDependencies _entryDependencies;
  StreamSubscription<AccountEntrySession?>? _authSubscription;
  bool get _blocked => _controller.blocked;

  GooglePlaySubscriptionProduct? _monthlyProduct;
  GooglePlaySubscriptionProduct? _yearlyProduct;

  StreamSubscription<UserAccessStatus?>? _accessSubscription;
  StreamSubscription<void>? _checkoutCompletedSubscription;
  StreamSubscription<void>? _googlePlayPurchaseCompletedSubscription;
  StreamSubscription<GooglePlaySubscriptionException>?
  _googlePlayPurchaseFailedSubscription;

  @override
  void initState() {
    super.initState();

    _dependencies = widget.dependencies ?? FirebaseTrialExpiredDependencies();
    if (widget.dependencies == null) {
      trackOptionalMonitoringEvent('premium_page_opened');
    }
    _controller = TrialExpiredController(
      dependencies: _dependencies,
      onChanged: () { if (mounted) setState(() {}); },
      navigate: () {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          _dependencies.openMainNavigation(context);
        }
      },
    );
    _entryDependencies = TrialDeletionDependencies(_dependencies, _controller);
    _authSubscription = _dependencies.authStateChanges().listen((session) {
      _controller.observeSession(session);
      if (mounted) setState(() {});
    }, onError: (Object error) {
      _controller.invalidate();
    });
    if (_dependencies.currentSession != null) {
      _accessSubscription = _dependencies.watchAccessStatus().listen(
        _handleAccessStatus,
        onError: (Object error) { _controller.clearPremium(); },
      );
    }

    if (_dependencies.isWeb) {
      _checkoutCompletedSubscription = _dependencies.checkoutCompleted
          .listen((_) {
            if (!mounted || !_controller.sameSession) {
              return;
            }

            setState(() {
              _webCheckoutOpened = false;
            });
          });
    } else {
      _googlePlayPurchaseCompletedSubscription = _dependencies.purchaseCompleted
          .listen((_) {
            if (!mounted || !_controller.sameSession) {
              return;
            }

            setState(() {
              _purchaseCompleted = true;
              _monthlyLoading = false;
              _yearlyLoading = false;
            });
          });

      _googlePlayPurchaseFailedSubscription = _dependencies.purchaseFailed
          .listen((error) {
            if (!mounted || !_controller.sameSession) {
              return;
            }

            setState(() {
              _monthlyLoading = false;
              _yearlyLoading = false;
            });

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(error.message)));
          });

      _loadGooglePlayProducts();
    }
  }

  Future<void> _loadGooglePlayProducts() async {
    if (_dependencies.isWeb || _androidProductsLoading) {
      return;
    }

    setState(() {
      _androidProductsLoading = true;
    });

    try {
      final monthlyProduct =
          await _dependencies.getMonthlyProduct();

      final yearlyProduct =
          await _dependencies.getYearlyProduct();

      if (!mounted) {
        return;
      }

      setState(() {
        _monthlyProduct = monthlyProduct;
        _yearlyProduct = yearlyProduct;
      });
    } on GooglePlaySubscriptionException catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() {
          _androidProductsLoading = false;
        });
      }
    }
  }

  Future<void> _startAndroidMonthlySubscription() async {
    if (_blocked || !_controller.sameSession || _monthlyLoading ||
        _yearlyLoading ||
        _androidProductsLoading ||
        _monthlyProduct == null) {
      return;
    }

    setState(() {
      _monthlyLoading = true;
    });

    try {
      if (widget.dependencies == null) {
        trackOptionalMonitoringEvent('premium_purchase_started');
      }
      await _dependencies.purchaseMonthly();
    } on GooglePlaySubscriptionException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _monthlyLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _monthlyLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.premiumSettingsPurchaseStartError,
          ),
        ),
      );
    }
  }

  Future<void> _startAndroidYearlySubscription() async {
    if (_blocked || !_controller.sameSession || _monthlyLoading ||
        _yearlyLoading ||
        _androidProductsLoading ||
        _yearlyProduct == null) {
      return;
    }

    setState(() {
      _yearlyLoading = true;
    });

    try {
      if (widget.dependencies == null) {
        trackOptionalMonitoringEvent('premium_purchase_started');
      }
      await _dependencies.purchaseYearly();
    } on GooglePlaySubscriptionException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _yearlyLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _yearlyLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.premiumSettingsPurchaseStartError,
          ),
        ),
      );
    }
  }

  Future<void> _restoreAndroidPurchases() async {
    if (_blocked || !_controller.sameSession || _monthlyLoading || _yearlyLoading || _androidProductsLoading) {
      return;
    }

    setState(() {
      _androidProductsLoading = true;
    });

    try {
      await _dependencies.restorePurchases();
    } on GooglePlaySubscriptionException catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) {
        return;
      }

      final localizations = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations.trialExpiredRestoreError)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _androidProductsLoading = false;
        });
      }
    }
  }

  void _handleAccessStatus(UserAccessStatus? accessStatus) {
    if (!mounted || !_controller.sameSession) return;
    if (accessStatus == null ||
        (!accessStatus.premiumActive && !accessStatus.manualPremium)) {
      _controller.clearPremium();
      return;
    }
    setState(() {
      _purchaseCompleted = true;
      _webCheckoutOpened = false;
    });
    _controller.confirmPremium();
  }

  Future<void> _startWebYearlySubscription() async {
    if (_blocked || !_controller.sameSession || _yearlyLoading) {
      return;
    }

    final localizations = AppLocalizations.of(context)!;

    setState(() {
      _yearlyLoading = true;
      _webCheckoutOpened = false;
    });

    try {
      if (widget.dependencies == null) {
        trackOptionalMonitoringEvent('premium_purchase_started');
      }
      await _dependencies.startWebYearlySubscription();

      if (!mounted || !_controller.sameSession) {
        return;
      }

      setState(() {
        _webCheckoutOpened = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations.trialExpiredWebCheckoutOpened)),
      );
    } on PaddleSubscriptionException catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.trialExpiredWebCheckoutStartError),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _yearlyLoading = false;
        });
      }
    }
  }

  void _openLogin() {
    if (!_blocked && _controller.sameSession && _dependencies.currentSession == null) {
      unawaited(_dependencies.openLogin(context));
    }
  }

  void _openRegister() {
    if (!_blocked && _controller.sameSession && _dependencies.currentSession == null) {
      unawaited(_dependencies.openRegistration(context));
    }
  }

  Future<void> _switchAccount() async {
    if (!_controller.beginSwitch()) return;
    final uid = _dependencies.currentSession?.uid;
    try {
      await _dependencies.disableGuestMode();
      if (!mounted || !_controller.sameSession ||
          _dependencies.currentSession?.uid != uid) {
        return;
      }
      await _dependencies.signOut(uid);
      if (!mounted || _dependencies.currentSession != null) return;
      _dependencies.returnToRoot(context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
        AppLocalizations.of(context)!.signOutFailed(error.toString()),
      )));
    } finally {
      _controller.endSwitch();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _authSubscription?.cancel();
    _accessSubscription?.cancel();
    _checkoutCompletedSubscription?.cancel();
    _googlePlayPurchaseCompletedSubscription?.cancel();
    _googlePlayPurchaseFailedSubscription?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final localizations = AppLocalizations.of(context)!;
    final user = _dependencies.currentSession;
    final isWeb = _dependencies.isWeb;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_purchaseCompleted) ...[
                    Icon(
                      Icons.check_circle_outline,
                      size: 80,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(height: 32),
                    Text(
                      localizations.trialExpiredPurchaseSuccessTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      localizations.trialExpiredPurchaseSuccessMessage,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ] else ...[
                    Icon(
                      Icons.hourglass_disabled_outlined,
                      size: 80,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(height: 32),
                    Text(
                      localizations.trialExpiredTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      localizations.trialExpiredSubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user == null
                          ? localizations.trialExpiredLoginHint
                          : localizations.trialExpiredPremiumHint,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 32),
                  ],
                  if (!_purchaseCompleted) ...[
                    const ConsumerInformationLink(),
                  ],
                  const WithdrawalAccessLink(),
                  const SubscriptionCancellationLink(),
                  const SizedBox(height: 12),
                  if (!_purchaseCompleted && user == null) ...[
                    FilledButton.icon(
                      onPressed: _openLogin,
                      icon: const Icon(Icons.login),
                      label: Text(localizations.trialExpiredLoginButton),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _openRegister,
                      icon: const Icon(Icons.person_add_outlined),
                      label: Text(localizations.trialExpiredRegisterButton),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      localizations.trialExpiredLoginRequiredInfo,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                  ] else if (isWeb && !_purchaseCompleted) ...[
                    _SubscriptionOption(
                      title: localizations.trialExpiredYearlyTitle,
                      price: localizations.trialExpiredYearlyPrice,
                      period: localizations.trialExpiredYearlyPeriod,
                      highlighted: true,
                      loading: _yearlyLoading,
                      enabled: !_blocked && !_yearlyLoading,
                      onPressed: _startWebYearlySubscription,
                    ),
                    if (_webCheckoutOpened) ...[
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer.withValues(
                            alpha: 0.35,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.open_in_new, color: colorScheme.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                localizations.trialExpiredWebCheckoutOpenedInfo,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      localizations.trialExpiredWebManagementInfo,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: _blocked ? null : _switchAccount,
                      icon: const Icon(Icons.switch_account_outlined),
                      label: Text(localizations.signOut),
                    ),
                  ] else if (!isWeb && !_purchaseCompleted && user != null) ...[
                    _SubscriptionOption(
                      title: localizations.trialExpiredMonthlyTitle,
                      price:
                          _monthlyProduct?.price ??
                          localizations.trialExpiredMonthlyPrice,
                      period: localizations.trialExpiredMonthlyPeriod,
                      highlighted: false,
                      loading: _monthlyLoading,
                      enabled:
                          !_blocked && !_androidProductsLoading &&
                          !_monthlyLoading &&
                          !_yearlyLoading &&
                          _monthlyProduct != null,
                      onPressed: _startAndroidMonthlySubscription,
                    ),
                    const SizedBox(height: 16),
                    _SubscriptionOption(
                      title: localizations.trialExpiredYearlyTitle,
                      price:
                          _yearlyProduct?.price ??
                          localizations.trialExpiredYearlyPrice,
                      period: localizations.trialExpiredYearlyPeriod,
                      highlighted: true,
                      badge: localizations.trialExpiredYearlyBadge,
                      loading: _yearlyLoading,
                      enabled:
                          !_blocked && !_androidProductsLoading &&
                          !_monthlyLoading &&
                          !_yearlyLoading &&
                          _yearlyProduct != null,
                      onPressed: _startAndroidYearlySubscription,
                    ),

                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: _blocked || _androidProductsLoading
                          ? null
                          : _restoreAndroidPurchases,
                      icon: _androidProductsLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.restore),
                      label: Text(localizations.trialExpiredRestorePurchases),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      localizations.trialExpiredAndroidManagementInfo,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: _blocked ? null : _switchAccount,
                      icon: const Icon(Icons.switch_account_outlined),
                      label: Text(localizations.signOut),
                    ),
                  ],
                  if (user != null && !user.isAnonymous) ...[
                    const SizedBox(height: 16),
                    AccountDeletionEntry(
                      key: const ValueKey('trial-account-deletion'),
                      enabled: !_blocked,
                      dependencies: _entryDependencies,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SubscriptionOption extends StatelessWidget {
  final String title;
  final String price;
  final String period;
  final String? badge;
  final bool highlighted;
  final bool loading;
  final bool enabled;
  final VoidCallback onPressed;

  const _SubscriptionOption({
    required this.title,
    required this.price,
    required this.period,
    required this.highlighted,
    required this.loading,
    required this.enabled,
    required this.onPressed,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: highlighted
          ? colorScheme.primary.withValues(alpha: 0.08)
          : theme.cardColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: highlighted
                  ? colorScheme.primary.withValues(alpha: 0.65)
                  : colorScheme.onSurface.withValues(alpha: 0.15),
              width: highlighted ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (badge != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          badge!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      price,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: highlighted ? colorScheme.primary : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      period,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              if (loading)
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(strokeWidth: 3),
                )
              else
                Icon(
                  Icons.arrow_forward_rounded,
                  color: enabled
                      ? highlighted
                            ? colorScheme.primary
                            : colorScheme.onSurface.withValues(alpha: 0.7)
                      : colorScheme.onSurface.withValues(alpha: 0.3),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
