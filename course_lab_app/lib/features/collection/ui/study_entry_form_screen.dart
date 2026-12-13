import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/api/api_exception.dart';
import '../models/study_entry.dart';
import '../state/collection_notifier.dart';

class StudyEntryFormScreen extends StatefulWidget {
  const StudyEntryFormScreen({super.key, this.initialEntry});

  final StudyEntry? initialEntry;

  @override
  State<StudyEntryFormScreen> createState() => _StudyEntryFormScreenState();
}

class _StudyEntryFormScreenState extends State<StudyEntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _courseIdCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _hoursCtrl;
  late final TextEditingController _dateCtrl;
  late final TextEditingController _notesCtrl;

  late String _status;
  late int _rating;
  late DateTime _targetDate;
  bool _isDirty = false;
  bool _allowPopNow = false;

  bool get _isNew =>
      widget.initialEntry == null || widget.initialEntry!.id.isEmpty;

  @override
  void initState() {
    super.initState();
    final e = widget.initialEntry;
    _courseIdCtrl = TextEditingController(text: e?.courseId ?? 'cs-999');
    _titleCtrl = TextEditingController(text: e?.courseTitle ?? '');
    _hoursCtrl = TextEditingController(text: (e?.hoursLogged ?? 0).toString());
    _targetDate = e?.targetDate ?? DateTime.now().add(const Duration(days: 14));
    _dateCtrl = TextEditingController(text: _formatDate(_targetDate));
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _status = e?.status ?? 'planned';
    _rating = e?.rating ?? 5;
  }

  @override
  void dispose() {
    _courseIdCtrl.dispose();
    _titleCtrl.dispose();
    _hoursCtrl.dispose();
    _dateCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) => d.toIso8601String().split('T').first;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked == null) return;
    setState(() {
      _targetDate = picked;
      _dateCtrl.text = _formatDate(picked);
      _isDirty = true;
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final entry = StudyEntry(
      id: widget.initialEntry?.id ?? '',
      courseId: _courseIdCtrl.text.trim(),
      courseTitle: _titleCtrl.text.trim(),
      status: _status,
      targetDate: _targetDate,
      hoursLogged: double.parse(_hoursCtrl.text.trim()),
      rating: _rating,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    try {
      final saved = await context
          .read<CollectionNotifier>()
          .save(entry, isNew: _isNew);
      if (!mounted) return;
      setState(() => _allowPopNow = true);
      Navigator.of(context).pop(saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved edits.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _allowPopNow = true);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving =
    context.select<CollectionNotifier, bool>((n) => n.isSaving);
    return PopScope(
      canPop: _allowPopNow || !_isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
            title: Text(_isNew ? 'Add Study Entry' : 'Edit Study Entry')),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: () => setState(() => _isDirty = true),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Course Title'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Title is required'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(value: 'planned', child: Text('Planned')),
                    DropdownMenuItem(
                        value: 'in_progress', child: Text('In Progress')),
                    DropdownMenuItem(
                        value: 'completed', child: Text('Completed')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _status = v;
                        _isDirty = true;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dateCtrl,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: const InputDecoration(
                    labelText: 'Target Date',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hoursCtrl,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Hours Logged'),
                  validator: (v) {
                    final parsed = double.tryParse(v ?? '');
                    if (parsed == null || parsed < 0) {
                      return 'Enter valid hours (>= 0)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesCtrl,
                  textInputAction: TextInputAction.done,
                  decoration:
                  const InputDecoration(labelText: 'Notes (optional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: isSaving ? null : _save,
                  child: isSaving
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}