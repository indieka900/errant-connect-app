import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/features/requester/tasks/data/datasources/task_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/shared_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final createTaskFormDataProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final shared = ref.watch(sharedRemoteDatasourceProvider);
  final locations = await shared.getLocations();
  final categories = await shared.getTaskCategories();
  return {'locations': locations, 'categories': categories};
});

class CreateTaskScreen extends ConsumerStatefulWidget {
  const CreateTaskScreen({super.key});

  @override
  ConsumerState<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends ConsumerState<CreateTaskScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _budget = TextEditingController();
  String? _categoryId;
  String? _locationId;
  final _proofTypes = <String>{'PHOTO'};
  bool _submitting = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_categoryId == null || _locationId == null) {
      AppToast.error('Select category and location');
      return;
    }
    final budget = double.tryParse(_budget.text.trim());
    if (budget == null || budget <= 0) return;
    setState(() => _submitting = true);
    try {
      final deadline =
          DateTime.now().add(const Duration(days: 7)).toUtc().toIso8601String();
      final task = await ref.read(taskRemoteDatasourceProvider).createTask({
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'categoryId': _categoryId,
        'locationId': _locationId,
        'locationLevel': 'WARD',
        'budget': budget,
        'deadline': deadline,
        'priority': 'NORMAL',
        'requiredProofTypes': _proofTypes.toList(),
      });
      if (!mounted) return;
      AppToast.success('Task posted');
      context.pushReplacement('/tasks/${task['id']}');
    } catch (e) {
      if (mounted) AppToast.error(e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formData = ref.watch(createTaskFormDataProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Create Task')),
      body: formData.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (data) {
          final locations =
              (data['locations'] as List).cast<Map<String, dynamic>>();
          final categories =
              (data['categories'] as List).cast<Map<String, dynamic>>();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Title')),
              const SizedBox(height: 12),
              TextField(
                  controller: _description,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 12),
              TextField(
                  controller: _budget,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Budget (KES)')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'Category'),
                items: categories
                    .map((c) => DropdownMenuItem(
                        value: c['id'] as String,
                        child: Text(c['name'] as String? ?? 'Category')))
                    .toList(),
                onChanged: (v) => setState(() => _categoryId = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _locationId,
                decoration: const InputDecoration(labelText: 'Location'),
                items: locations
                    .map((l) => DropdownMenuItem(
                          value: l['id'] as String,
                          child:
                              Text('${l['county']}, ${l['ward'] ?? l['town']}'),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _locationId = v),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['PHOTO', 'VIDEO', 'RECEIPT', 'GPS', 'WRITTEN_REPORT']
                    .map((type) {
                  final selected = _proofTypes.contains(type);
                  return FilterChip(
                    label: Text(type),
                    selected: selected,
                    onSelected: (v) => setState(() {
                      if (v) {
                        _proofTypes.add(type);
                      } else if (_proofTypes.length > 1) {
                        _proofTypes.remove(type);
                      }
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(
                        'Post task · ${Formatters.currency(double.tryParse(_budget.text) ?? 0)}'),
              ),
            ],
          );
        },
      ),
    );
  }
}
