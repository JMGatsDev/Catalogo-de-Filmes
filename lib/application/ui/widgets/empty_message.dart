import 'package:flutter/material.dart';

/// Aviso de lista vazia ou de erro, com uma ação opcional.
class EmptyMessage extends StatelessWidget {
  const EmptyMessage(
      {super.key,
      required this.icon,
      required this.title,
      this.text,
      this.onRetry});
  final IconData icon;
  final String title;
  final String? text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w600)),
            if (text != null) ...[
              const SizedBox(height: 8),
              Text(text!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey)),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                  onPressed: onRetry, child: const Text('Tentar de novo')),
            ],
          ],
        ),
      ),
    );
  }
}
