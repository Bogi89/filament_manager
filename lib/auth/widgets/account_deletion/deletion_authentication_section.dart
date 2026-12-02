import 'package:flutter/material.dart';

import '../../../services/account_deletion_dependencies.dart';

class DeletionAuthenticationSection extends StatelessWidget {
  const DeletionAuthenticationSection({super.key, required this.title,
    required this.description, required this.passwordLabel,
    required this.passwordMethodLabel, required this.googleMethodLabel,
    required this.unavailableMessage, required this.methods,
    required this.selectedMethod, required this.passwordController,
    required this.enabled, required this.onMethodChanged});

  final String title;
  final String description;
  final String passwordLabel;
  final String passwordMethodLabel;
  final String googleMethodLabel;
  final String unavailableMessage;
  final Set<DeletionAuthentication> methods;
  final DeletionAuthentication? selectedMethod;
  final TextEditingController passwordController;
  final bool enabled;
  final ValueChanged<DeletionAuthentication> onMethodChanged;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Text(description),
      const SizedBox(height: 12),
      if (methods.isEmpty) Text(unavailableMessage),
      if (methods.contains(DeletionAuthentication.password))
        _methodButton(DeletionAuthentication.password, passwordMethodLabel),
      if (methods.contains(DeletionAuthentication.google))
        _methodButton(DeletionAuthentication.google, googleMethodLabel),
      if (selectedMethod == DeletionAuthentication.password &&
          methods.contains(DeletionAuthentication.password)) ...[
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('deletionPassword'),
          controller: passwordController,
          enabled: enabled,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          decoration: InputDecoration(labelText: passwordLabel,
            border: const OutlineInputBorder()),
        ),
      ],
    ]);
  }

  Widget _methodButton(DeletionAuthentication method, String label) {
    final selected = selectedMethod == method;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(selected: selected, child: OutlinedButton.icon(
        onPressed: enabled ? () {
          if (selectedMethod != method) {
            passwordController.clear();
            onMethodChanged(method);
          }
        } : null,
        icon: Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off),
        label: Text(label),
      )),
    );
  }
}
