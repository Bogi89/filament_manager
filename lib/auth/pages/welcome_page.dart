import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/consumer_information_link.dart';
import '../../widgets/withdrawal_access_link.dart';
import '../../widgets/subscription_cancellation_link.dart';

import '../../pages/main_navigation.dart';
import '../../state/app_state.dart';
import '../../services/optional_monitoring_event.dart';
import '../services/guest_service.dart';
import '../widgets/guest_card.dart';
import '../widgets/login_card.dart';
import '../widgets/register_card.dart';
import 'login_page.dart';
import 'register_page.dart';
import '../../legal/imprint_page.dart';
import '../../legal/privacy_policy_page.dart';
import '../../legal/terms_of_service_page.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  bool _isStartingGuest = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = context.watch<AppState>();
    final isEnglish = appState.locale.languageCode == 'en';
    final l10n = AppLocalizations.of(context)!;

    final texts = _WelcomeTexts(l10n: l10n);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/logo/logo_256.png',
                        width: 110,
                        height: 110,
                        errorBuilder: (context, error, stackTrace) {
                          return const FlutterLogo(size: 110);
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'FilaLog',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Smart Filament Management',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.75,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          _FeatureChip(
                            icon: Icons.inventory_2_outlined,
                            label: texts.filaments,
                          ),
                          _FeatureChip(
                            icon: Icons.print_outlined,
                            label: texts.printJobs,
                          ),
                          _FeatureChip(
                            icon: Icons.euro_outlined,
                            label: texts.costs,
                          ),
                          _FeatureChip(
                            icon: Icons.bar_chart_outlined,
                            label: texts.statistics,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      _TrialAndPricingCard(texts: texts),
                      const ConsumerInformationLink(),
                      const WithdrawalAccessLink(),
                      const SizedBox(height: 32),
                      GuestCard(
                        isLoading: _isStartingGuest,
                        onPressed: () async {
                          if (_isStartingGuest) {
                            return;
                          }

                          final navigator = Navigator.of(context);

                          setState(() {
                            _isStartingGuest = true;
                          });

                          try {
                            await GuestService.enableGuestMode();
                            trackOptionalMonitoringEvent('guest_started');

                            if (!mounted) {
                              return;
                            }

                            navigator.pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => const MainNavigation(),
                              ),
                            );
                          } catch (_) {
                            if (mounted) {
                              setState(() {
                                _isStartingGuest = false;
                              });
                            }

                            rethrow;
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                      LoginCard(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const LoginPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      RegisterCard(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RegisterPage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 32),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 20,
                        runSpacing: 8,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const PrivacyPolicyPage(),
                                ),
                              );
                            },
                            child: Text(texts.privacyPolicy),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const ImprintPage(),
                                ),
                              );
                            },
                            child: Text(texts.legalNotice),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const TermsOfServicePage(),
                                ),
                              );
                            },
                            child: Text(texts.termsOfService),
                          ),
                          const SubscriptionCancellationLink(),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: _LanguageSelector(isEnglish: isEnglish),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  final bool isEnglish;

  const _LanguageSelector({required this.isEnglish});

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();

    return PopupMenuButton<String>(
      tooltip: isEnglish ? 'Language' : 'Sprache',
      onSelected: (languageCode) {
        appState.setLocale(Locale(languageCode));
      },
      itemBuilder: (context) {
        return [
          PopupMenuItem<String>(
            value: 'de',
            child: Row(
              children: [
                Icon(
                  Icons.check,
                  size: 18,
                  color: !isEnglish
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                ),
                const SizedBox(width: 8),
                const Text('German'),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'en',
            child: Row(
              children: [
                Icon(
                  Icons.check,
                  size: 18,
                  color: isEnglish
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                ),
                const SizedBox(width: 8),
                const Text('English'),
              ],
            ),
          ),
        ];
      },
      child: Material(
        color: Theme.of(context).cardColor,
        elevation: 2,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.language, size: 20),
              const SizedBox(width: 8),
              Text(isEnglish ? 'English' : 'German'),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrialAndPricingCard extends StatelessWidget {
  final _WelcomeTexts texts;

  const _TrialAndPricingCard({required this.texts});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 620),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.workspace_premium_outlined,
            size: 40,
            color: colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            texts.trialTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            texts.trialDescription,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 16,
            children: [
              if (!kIsWeb)
                _PriceOption(
                  title: texts.monthly,
                  price: texts.monthlyPrice,
                  subtitle: texts.perMonth,
                ),
              _PriceOption(
                title: texts.yearly,
                price: texts.yearlyPrice,
                subtitle: texts.perYear,
                highlighted: true,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            texts.trialFooter,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceOption extends StatelessWidget {
  final String title;
  final String price;
  final String subtitle;
  final bool highlighted;

  const _PriceOption({
    required this.title,
    required this.price,
    required this.subtitle,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: 220,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: highlighted
            ? colorScheme.primary.withValues(alpha: 0.08)
            : theme.scaffoldBackgroundColor.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlighted
              ? colorScheme.primary.withValues(alpha: 0.55)
              : colorScheme.onSurface.withValues(alpha: 0.12),
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            price,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: highlighted ? colorScheme.primary : null,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(avatar: Icon(icon, size: 18), label: Text(label));
  }
}

class _WelcomeTexts {
  final AppLocalizations l10n;

  const _WelcomeTexts({required this.l10n});

  String get filaments => l10n.filaments;

  String get printJobs => l10n.printJobs;

  String get costs => l10n.costs;

  String get statistics => l10n.statistics;

  String get trialTitle => l10n.welcomeTrialTitle;

  String get trialDescription => l10n.welcomeTrialDescription;

  String get monthly => l10n.trialExpiredMonthlyTitle;

  String get monthlyPrice => l10n.trialExpiredMonthlyPrice;

  String get perMonth => l10n.welcomePerMonth;

  String get yearly => l10n.trialExpiredYearlyTitle;

  String get yearlyPrice => l10n.trialExpiredYearlyPrice;

  String get perYear => l10n.welcomePerYear;

  String get trialFooter => l10n.welcomeTrialFooter;

  String get privacyPolicy => l10n.privacyPolicy;

  String get legalNotice => l10n.imprint;

  String get termsOfService => l10n.termsOfService;
}
