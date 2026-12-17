import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';

class AddTimeEntryScreen extends StatefulWidget {
  const AddTimeEntryScreen({super.key});

  @override
  State<AddTimeEntryScreen> createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedProjectId;
  String? _selectedTaskId;
  DateTime _selectedDate = DateTime.now();
  final _totalTimeController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<TimeEntryProvider>(context, listen: false);
    if (provider.projects.isNotEmpty) {
      _selectedProjectId = provider.projects.first.id;
    }
    if (provider.tasks.isNotEmpty) {
      _selectedTaskId = provider.tasks.first.id;
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _saveEntry() {
    if (_formKey.currentState!.validate() &&
        _selectedProjectId != null &&
        _selectedTaskId != null) {
      final entry = TimeEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        projectId: _selectedProjectId!,
        taskId: _selectedTaskId!,
        totalTime: double.parse(_totalTimeController.text),
        date: _selectedDate,
        notes: _notesController.text.trim(),
      );

      Provider.of<TimeEntryProvider>(context, listen: false).addTimeEntry(entry);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TimeEntryProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Time Entry'),
        backgroundColor: const Color(0xFF3E8E7E),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedProjectId,
                decoration: const InputDecoration(labelText: 'Project'),
                items: provider.projects.map((p) {
                  return DropdownMenuItem(value: p.id, child: Text(p.name));
                }).toList(),
                onChanged: (val) => setState(() => _selectedProjectId = val),
                validator: (val) => val == null ? 'Please select a project' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedTaskId,
                decoration: const InputDecoration(labelText: 'Task'),
                items: provider.tasks.map((t) {
                  return DropdownMenuItem(value: t.id, child: Text(t.name));
                }).toList(),
                onChanged: (val) => setState(() => _selectedTaskId = val),
                validator: (val) => val == null ? 'Please select a task' : null,
              ),
              const SizedBox(height: 16),
              Text(
                'Date: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton(
                  onPressed: _pickDate,
                  child: const Text('Select Date'),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _totalTimeController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Total Time (in hours)'),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Enter total time';
                  if (double.tryParse(val) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Note'),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton(
                  onPressed: _saveEntry,
                  child: const Text('Save Time Entry'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}