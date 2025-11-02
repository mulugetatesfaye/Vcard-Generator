import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Generic error screen for displaying error messages
class ErrorScreen extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final VoidCallback? onRetry;
  final String? retryButtonText;

  const ErrorScreen({
    super.key,
    this.title = 'Oops!',
    required this.message,
    this.icon = Icons.error_outline,
    this.onRetry,
    this.retryButtonText = 'Try Again',
  });

  /// Factory constructor for network errors
  factory ErrorScreen.network({VoidCallback? onRetry}) {
    return ErrorScreen(
      title: 'No Internet Connection',
      message: 'Please check your internet connection and try again.',
      icon: Icons.wifi_off,
      onRetry: onRetry,
    );
  }

  /// Factory constructor for not found errors
  factory ErrorScreen.notFound({String? itemName, VoidCallback? onRetry}) {
    return ErrorScreen(
      title: 'Not Found',
      message: '${itemName ?? 'Item'} could not be found.',
      icon: Icons.search_off,
      onRetry: onRetry,
      retryButtonText: 'Go Back',
    );
  }

  /// Factory constructor for permission errors
  factory ErrorScreen.permission({VoidCallback? onRetry}) {
    return ErrorScreen(
      title: 'Permission Required',
      message:
          'This feature requires permission. Please grant the necessary permissions.',
      icon: Icons.block,
      onRetry: onRetry,
      retryButtonText: 'Grant Permission',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Error Icon
                Icon(
                  icon,
                  size: 100,
                  color: colorScheme.error,
                ).animate().scale(duration: 600.ms),

                const SizedBox(height: 32),

                // Title
                Text(
                  title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 200.ms),

                const SizedBox(height: 16),

                // Message
                Text(
                  message,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 400.ms),

                const SizedBox(height: 48),

                // Retry Button
                if (onRetry != null)
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: Text(retryButtonText ?? 'Try Again'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ).animate().scale(delay: 600.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
