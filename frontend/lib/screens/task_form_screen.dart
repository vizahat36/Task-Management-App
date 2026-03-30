import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  String status = 'To-Do';
  String dueDate = '';
  int? blockedBy;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    if (widget.task != null) {
      // EDIT MODE
      titleController.text = widget.task!.title;
      descriptionController.text = widget.task!.description;
      status = widget.task!.status;
      dueDate = widget.task!.dueDate;
      blockedBy = widget.task!.blockedBy;
    } else {
      loadDraft(); // DRAFT LOAD
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('draft_title', titleController.text);
    await prefs.setString('draft_desc', descriptionController.text);
  }

  Future<void> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) {
      return;
    }

    setState(() {
      titleController.text = prefs.getString('draft_title') ?? '';
      descriptionController.text = prefs.getString('draft_desc') ?? '';
    });
  }

  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('draft_title');
    await prefs.remove('draft_desc');
  }

  Future<void> saveTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (dueDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a due date')),
      );
      return;
    }

    setState(() => isSaving = true);

    final provider = Provider.of<TaskProvider>(context, listen: false);

    final Task task = Task(
      id: widget.task?.id,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      dueDate: dueDate,
      status: status,
      blockedBy: blockedBy,
    );

    if (widget.task == null) {
      await provider.addTask(task);
    } else {
      await provider.updateTask(task);
    }

    await clearDraft();

    if (!mounted) {
      return;
    }

    setState(() => isSaving = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final tasks = Provider.of<TaskProvider>(context)
        .tasks
        .where((t) => t.id != widget.task?.id)
        .toList();

    return WillPopScope(
      onWillPop: () async {
        if (widget.task == null) {
          await saveDraft();
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.task == null ? 'Create Task' : 'Edit Task'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                // TITLE
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  onChanged: (_) => saveDraft(),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),

                // DESCRIPTION
                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  minLines: 2,
                  maxLines: 4,
                  onChanged: (_) => saveDraft(),
                ),
                const SizedBox(height: 12),

                // DATE
                ElevatedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(dueDate.isEmpty ? 'Select Due Date' : dueDate),
                  onPressed: isSaving
                      ? null
                      : () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2023),
                            lastDate: DateTime(2100),
                          );

                          if (picked != null) {
                            setState(() {
                              dueDate =
                                  '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                            });
                          }
                        },
                ),
                const SizedBox(height: 12),

                // STATUS
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: ['To-Do', 'In Progress', 'Done']
                      .map(
                        (e) => DropdownMenuItem<String>(
                          value: e,
                          child: Text(e),
                        ),
                      )
                      .toList(),
                  onChanged: isSaving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => status = value);
                          }
                        },
                ),
                const SizedBox(height: 12),

                // BLOCKED BY
                DropdownButtonFormField<int?>(
                  value: blockedBy,
                  decoration:
                      const InputDecoration(labelText: 'Blocked By (Optional)'),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('None'),
                    ),
                    ...tasks.map(
                      (t) => DropdownMenuItem<int?>(
                        value: t.id,
                        child: Text(t.title),
                      ),
                    ),
                  ],
                  onChanged: isSaving
                      ? null
                      : (value) {
                          setState(() => blockedBy = value);
                        },
                ),
                const SizedBox(height: 20),

                // SAVE BUTTON
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : saveTask,
                    child: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
