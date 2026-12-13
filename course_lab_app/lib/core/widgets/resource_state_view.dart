import 'package:flutter/material.dart';
import '../api/api_exception.dart';

class ResourceStateView extends StatelessWidget {
  const ResourceStateView({
    super.key,
    required this.isLoading,
    required this.error,
    required this.isEmpty,
    required this.emptyMessage,
    required this.emptyActionLabel,
    required this.onEmptyAction,
    required this.onRetry,
    required this.child,
  });

  final bool isLoading;
  final ApiException? error;
  final bool isEmpty;
  final String emptyMessage;
  final String emptyActionLabel;
  final VoidCallback onEmptyAction;
  final VoidCallback onRetry;
  final Widget child;

  String _describeError(ApiException err) {
    return switch (err) {
      NoConnectionException(:final message) => 'Нет сети: $message',
      UnauthorizedException(:final message) => 'Требуется вход: $message',
      NotFoundException(:final message) => 'Не найдено: $message',
      ServerException(:final statusCode) => 'Ошибка сервера ($statusCode). Попробуйте позже.',
      BadResponseException(:final message) => 'Некорректный ответ сервера: $message',
      ClientRequestException(:final message) => message,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(_describeError(error!), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emptyMessage, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onEmptyAction,
                child: Text(emptyActionLabel),
              ),
            ],
          ),
        ),
      );
    }
    return child;
  }
}
