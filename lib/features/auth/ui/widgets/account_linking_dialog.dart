import 'package:flutter/material.dart';

class AccountLinkingDialog extends StatelessWidget {
  final String email;
  final String existingProvider;
  final VoidCallback onLinkAccount;
  final VoidCallback onCancel;

  const AccountLinkingDialog({
    super.key,
    required this.email,
    required this.existingProvider,
    required this.onLinkAccount,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Link Accounts?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'An account with $email already exists.',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text('This email is currently signed in with $existingProvider.'),
          const SizedBox(height: 16),
          Text(
            'Would you like to link your Facebook account to your existing $existingProvider account?',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'You\'ll be able to sign in with either provider after linking.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: onCancel, child: const Text('Cancel')),
        FilledButton(
          onPressed: onLinkAccount,
          child: Text('Link with $existingProvider'),
        ),
      ],
    );
  }
}
