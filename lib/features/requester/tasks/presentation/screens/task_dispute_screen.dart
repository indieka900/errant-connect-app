import 'package:errantconnect_mobile/core/network/dio_client.dart';
import 'package:errantconnect_mobile/core/widgets/app_button.dart';
import 'package:errantconnect_mobile/core/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TaskDisputeScreen extends ConsumerStatefulWidget {
  const TaskDisputeScreen({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<TaskDisputeScreen> createState() => _TaskDisputeScreenState();
}

class _TaskDisputeScreenState extends ConsumerState<TaskDisputeScreen> {
  final _reason = TextEditingController();
  final _details = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _reason.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await ref.read(dioProvider).post('/disputes', data: {
        'taskId': widget.taskId,
        'reason': _reason.text.trim(),
        'description': _details.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Dispute opened')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Open dispute')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            AppTextField(controller: _reason, label: 'Reason'),
            const SizedBox(height: 12),
            AppTextField(controller: _details, label: 'Details', maxLines: 4),
            const Spacer(),
            AppButton(
                label: 'Submit dispute', loading: _loading, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
