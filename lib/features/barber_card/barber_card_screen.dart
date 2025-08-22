import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../preview/preview_controller.dart';
import 'barber_card_controller.dart';

class BarberCardScreen extends ConsumerStatefulWidget {
  const BarberCardScreen({super.key});

  @override
  ConsumerState<BarberCardScreen> createState() => _BarberCardScreenState();
}

class _BarberCardScreenState extends ConsumerState<BarberCardScreen> {
  @override
  void initState() {
    super.initState();
    // Generate card when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final previewState = ref.read(previewControllerProvider);
      ref
          .read(barberCardControllerProvider.notifier)
          .generateBarberCard(previewState.styleSettings);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cardState = ref.watch(barberCardControllerProvider);
    final previewState = ref.watch(previewControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Barber Card'),
        actions: [
          if (cardState.status == BarberCardStatus.completed) ...[
            IconButton(
              onPressed: () => _copyToClipboard(cardState.data!),
              icon: const Icon(Icons.copy),
              tooltip: 'Copy notes',
            ),
            IconButton(
              onPressed: () => _shareCard(cardState.data!),
              icon: const Icon(Icons.share),
              tooltip: 'Share card',
            ),
          ],
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card container
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Theme.of(context).dividerColor,
                    width: 1,
                  ),
                ),
                child: _buildCardContent(cardState, previewState),
              ),
            ),

            const SizedBox(height: 20),

            // Action buttons
            if (cardState.status == BarberCardStatus.completed) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _copyToClipboard(cardState.data!),
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy notes'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _shareCard(cardState.data!),
                      icon: const Icon(Icons.share),
                      label: const Text('Share card'),
                    ),
                  ),
                ],
              ),
            ] else if (cardState.status == BarberCardStatus.error) ...[
              FilledButton(
                onPressed: () {
                  final previewState = ref.read(previewControllerProvider);
                  ref
                      .read(barberCardControllerProvider.notifier)
                      .generateBarberCard(previewState.styleSettings);
                },
                child: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCardContent(BarberCardState cardState, previewState) {
    switch (cardState.status) {
      case BarberCardStatus.generating:
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Generating barber card...'),
            ],
          ),
        );

      case BarberCardStatus.error:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error,
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              const Text('Failed to generate barber card'),
              const SizedBox(height: 8),
              Text(
                cardState.error ?? 'Unknown error',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );

      case BarberCardStatus.completed:
        final data = cardState.data!;
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.content_cut,
                      color: Theme.of(context).colorScheme.onPrimary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Barber Card',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Professional cutting guide',
                          style: TextStyle(
                            color:
                                Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Guard information
              Row(
                children: [
                  Expanded(
                    child: _InfoCard(
                      title: 'Start Guard',
                      value: data.guardStart,
                      icon: Icons.looks_one,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoCard(
                      title: 'End Guard',
                      value: data.guardEnd,
                      icon: Icons.looks_two,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoCard(
                      title: 'Height',
                      value: data.heightLabel,
                      icon: Icons.height,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Style Summary',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(data.summary),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Instructions
              const Text(
                'Cutting Instructions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceVariant
                      .withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  data.instructions,
                  style: const TextStyle(
                    height: 1.6,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
        );

      case BarberCardStatus.idle:
        return const Center(
          child: CircularProgressIndicator(),
        );
    }
  }

  void _copyToClipboard(BarberCardData data) {
    final text = '''
BARBER CARD

Guards: ${data.guardStart} → ${data.guardEnd}
Height: ${data.heightLabel}

${data.summary}

INSTRUCTIONS:
${data.instructions}
''';

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied to clipboard')),
    );
  }

  void _shareCard(BarberCardData data) {
    final text = '''
My Hair Style Guide 💇‍♂️

${data.summary}

Guards: ${data.guardStart} → ${data.guardEnd}
Height: ${data.heightLabel}

Instructions:
${data.instructions}

Generated by Hair Style App
''';

    Share.share(text, subject: 'Hair Style Guide');
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
