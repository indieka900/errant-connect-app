import 'package:errantconnect_mobile/core/utils/app_toast.dart';
import 'package:errantconnect_mobile/core/utils/formatters.dart';
import 'package:errantconnect_mobile/core/utils/validators.dart';
import 'package:errantconnect_mobile/core/widgets/app_button.dart';
import 'package:errantconnect_mobile/core/widgets/app_card.dart';
import 'package:errantconnect_mobile/core/widgets/app_text_field.dart';
import 'package:errantconnect_mobile/core/widgets/error_view.dart';
import 'package:errantconnect_mobile/core/widgets/loading_view.dart';
import 'package:errantconnect_mobile/features/requester/tasks/data/datasources/task_remote_datasource.dart';
import 'package:errantconnect_mobile/features/shared/data/datasources/shared_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _budget = TextEditingController();
  String? _categoryId;
  String? _locationId;
  String _priority = 'NORMAL';
  int _deadlineDays = 7;
  final _proofTypes = <String>{'PHOTO'};
  bool _submitting = false;
  bool _suggestingPrice = false;

  @override
  void initState() {
    super.initState();
    _budget.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _suggestPrice() async {
    if (_categoryId == null || _locationId == null) {
      AppToast.error('Choose a category and location first');
      return;
    }
    setState(() => _suggestingPrice = true);
    try {
      final result = await ref.read(taskRemoteDatasourceProvider).suggestPrice({
        'categoryId': _categoryId,
        'locationId': _locationId,
        'locationLevel': 'WARD',
      });
      final suggested =
          result['suggestedPrice'] ?? result['price'] ?? result['amount'];
      if (suggested is num) {
        _budget.text = suggested.round().toString();
        AppToast.success('Suggested budget added');
      } else {
        AppToast.error('No price suggestion available yet');
      }
    } catch (e) {
      AppToast.error(e.toString());
    } finally {
      if (mounted) setState(() => _suggestingPrice = false);
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null || _locationId == null) {
      AppToast.error('Select category and location');
      return;
    }
    final budget = double.parse(_budget.text.trim());
    setState(() => _submitting = true);
    try {
      final deadline = DateTime.now()
          .add(Duration(days: _deadlineDays))
          .toUtc()
          .toIso8601String();
      final task = await ref.read(taskRemoteDatasourceProvider).createTask({
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'categoryId': _categoryId,
        'locationId': _locationId,
        'locationLevel': 'WARD',
        'budget': budget,
        'deadline': deadline,
        'priority': _priority,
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

  String? _budgetValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Budget is required';
    final budget = double.tryParse(value.trim());
    if (budget == null || budget <= 0) return 'Enter a valid amount';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final formData = ref.watch(createTaskFormDataProvider);
    final budget = double.tryParse(_budget.text.trim()) ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Create task')),
      body: formData.when(
        loading: () => const LoadingView(message: 'Loading task options...'),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(createTaskFormDataProvider),
        ),
        data: (data) {
          final locations =
              (data['locations'] as List).cast<Map<String, dynamic>>();
          final categories =
              (data['categories'] as List).cast<Map<String, dynamic>>();
          return SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Text(
                    'Tell helpers what you need done.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    controller: _title,
                    label: 'Task title',
                    hint: 'Pick up groceries in Westlands',
                    prefixIcon: Icons.assignment_outlined,
                    textInputAction: TextInputAction.next,
                    enabled: !_submitting,
                    validator: (v) => Validators.required(v, field: 'Title'),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _description,
                    label: 'Description',
                    hint: 'Add pickup details, timing, and any instructions.',
                    prefixIcon: Icons.notes_outlined,
                    maxLines: 5,
                    enabled: !_submitting,
                    validator: (v) =>
                        Validators.required(v, field: 'Description'),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _categoryId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category_outlined, size: 20),
                    ),
                    items: categories
                        .map(
                          (c) => DropdownMenuItem(
                            value: c['id'] as String,
                            child: Text(c['name'] as String? ?? 'Category'),
                          ),
                        )
                        .toList(),
                    validator: (value) =>
                        value == null ? 'Category is required' : null,
                    onChanged: _submitting
                        ? null
                        : (v) => setState(() => _categoryId = v),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _locationId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      prefixIcon: Icon(Icons.location_on_outlined, size: 20),
                    ),
                    items: locations
                        .map(
                          (l) => DropdownMenuItem(
                            value: l['id'] as String,
                            child: Text(
                              '${l['county'] ?? ''}${l['ward'] != null ? ', ${l['ward']}' : ''}${l['town'] != null ? ', ${l['town']}' : ''}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    validator: (value) =>
                        value == null ? 'Location is required' : null,
                    onChanged: _submitting
                        ? null
                        : (v) => setState(() => _locationId = v),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _budget,
                    label: 'Budget (KES)',
                    prefixIcon: Icons.payments_outlined,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                    ],
                    enabled: !_submitting,
                    validator: _budgetValidator,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Current budget: ${Formatters.currency(budget)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _submitting || _suggestingPrice
                            ? null
                            : _suggestPrice,
                        icon: _suggestingPrice
                            ? const SizedBox(
                                height: 16,
                                width: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.auto_awesome_outlined, size: 18),
                        label: const Text('Suggest'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Timeline',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 12),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 1, label: Text('1 day')),
                            ButtonSegment(value: 3, label: Text('3 days')),
                            ButtonSegment(value: 7, label: Text('7 days')),
                          ],
                          selected: {_deadlineDays},
                          onSelectionChanged: _submitting
                              ? null
                              : (value) =>
                                  setState(() => _deadlineDays = value.first),
                        ),
                        const SizedBox(height: 16),
                        Text('Priority',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 12),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'LOW', label: Text('Low')),
                            ButtonSegment(
                                value: 'NORMAL', label: Text('Normal')),
                            ButtonSegment(value: 'HIGH', label: Text('High')),
                          ],
                          selected: {_priority},
                          onSelectionChanged: _submitting
                              ? null
                              : (value) =>
                                  setState(() => _priority = value.first),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Required proof',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      'PHOTO',
                      'VIDEO',
                      'RECEIPT',
                      'GPS',
                      'WRITTEN_REPORT'
                    ].map((type) {
                      final selected = _proofTypes.contains(type);
                      return FilterChip(
                        label: Text(type.replaceAll('_', ' ')),
                        selected: selected,
                        onSelected: _submitting
                            ? null
                            : (v) => setState(() {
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
                  AppButton(
                    label: 'Post task',
                    icon: Icons.send_outlined,
                    loading: _submitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
