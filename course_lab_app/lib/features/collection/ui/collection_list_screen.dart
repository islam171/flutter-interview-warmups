import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/resource_state_view.dart';
import '../models/study_entry.dart';
import '../state/collection_notifier.dart';

class CollectionListScreen extends StatelessWidget {
  const CollectionListScreen({super.key});

  Future<void> _openForm(BuildContext context, [StudyEntry? entry]) async {
    final saved = await Navigator.of(context).pushNamed<StudyEntry>(
      AppRoutes.entryForm,
      arguments: entry,
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved "${saved.courseTitle}"')),
    );
  }

  Future<void> _confirmDelete(BuildContext context, StudyEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove from study plan?'),
        content: Text('Delete "${entry.courseTitle}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<CollectionNotifier>().remove(entry.id);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CollectionNotifier>();
    return Scaffold(
      body: ResourceStateView(
        isLoading: notifier.isLoading,
        error: notifier.error,
        isEmpty: notifier.items.isEmpty,
        emptyMessage: 'Your study plan is empty.',
        emptyActionLabel: 'Add first course',
        onEmptyAction: () => _openForm(context),
        onRetry: () => context.read<CollectionNotifier>().load(),
        child: ListView.builder(
          itemCount: notifier.items.length,
          itemBuilder: (context, index) {
            final entry = notifier.items[index];
            return ListTile(
              title: Text(entry.courseTitle),
              subtitle: Text('${entry.status} • ${entry.hoursLogged}h • ${entry.daysRemaining}d left'),
              onTap: () => _openForm(context, entry),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, entry),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
