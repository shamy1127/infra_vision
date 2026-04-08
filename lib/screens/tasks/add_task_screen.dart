import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/models/task_model.dart';
import 'package:infravision/models/project_model.dart';
import 'package:infravision/models/user_model.dart';
import 'package:infravision/providers/task_provider.dart';
import 'package:infravision/providers/project_provider.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/theme.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class AddTaskScreen extends ConsumerStatefulWidget {
  const AddTaskScreen({super.key});

  @override
  ConsumerState<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends ConsumerState<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final List<TextEditingController> _checklistItemControllers = [
    TextEditingController()
  ];

  ProjectModel? _selectedProject;
  UserModel? _selectedContractor;
  List<UserModel> _availableContractors = [];
  TaskPriority _priority = TaskPriority.MEDIUM;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  bool _isLoading = false;

  void _addChecklistItem() =>
      setState(() => _checklistItemControllers.add(TextEditingController()));

  /// Dynamically updates the contractor list based on the selected project
  Future<void> _updateContractorList(ProjectModel project) async {
    final allContractors =
        await ref.read(authServiceProvider).getAvailableContractors();
    // Only show contractors who are already assigned to this site's team
    final linkedContractors = allContractors
        .where((c) => project.teamMemberIds.contains(c.id))
        .toList();

    setState(() {
      _availableContractors = linkedContractors;
      _selectedContractor =
          linkedContractors.isNotEmpty ? linkedContractors.first : null;
    });
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate() ||
        _selectedProject == null ||
        _selectedContractor == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select a project site and contractor')));
      return;
    }

    setState(() => _isLoading = true);
    final currentUser = ref.read(currentUserProvider);

    final taskId = const Uuid().v4();
    final newTask = TaskModel(
      id: taskId,
      projectId: _selectedProject!.id,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      priority: _priority,
      assignedTo: _selectedContractor!.id, // Explicit assignment
      createdBy: currentUser?.id ?? '',
      dueDate: _dueDate,
      status: TaskStatus.PENDING,
      progress: 0.0,
      checklist: _checklistItemControllers
          .where((c) => c.text.isNotEmpty)
          .map((c) => ChecklistItem(title: c.text.trim()))
          .toList(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      // 1. Create the Task
      await ref.read(taskServiceProvider).addTask(newTask);

      // 2. NEW: Create a SYSTEM LOG entry for the project history
      final logEntry = TaskComment(
        id: const Uuid().v4(),
        userId: currentUser?.id ?? 'system',
        userName: 'InfraVision System',
        comment:
            'SYSTEM LOG: New task "${newTask.title}" assigned to ${_selectedContractor!.name} by ${currentUser?.name ?? 'Builder'}.',
        createdAt: DateTime.now(),
      );

      // We add this log as the first comment on the task to initialize history
      await ref.read(taskServiceProvider).addTaskComment(taskId, logEntry);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Task deployed and activity logged!'),
            backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Deployment error: $e'),
            backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectsAsync = ref.watch(projectsStreamProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Deploy Site Task')),
      body: projectsAsync.when(
        data: (projects) => SingleChildScrollView(
          padding: AppSpacing.paddingLg,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. SELECT PROJECT
                DropdownButtonFormField<ProjectModel>(
                  value: _selectedProject,
                  decoration:
                      _inputStyle('Select Project Site', Icons.location_city),
                  items: projects
                      .map((p) =>
                          DropdownMenuItem(value: p, child: Text(p.name)))
                      .toList(),
                  onChanged: (val) {
                    setState(() => _selectedProject = val);
                    if (val != null) _updateContractorList(val);
                  },
                  validator: (v) => v == null ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                // 2. SELECT CONTRACTOR
                DropdownButtonFormField<UserModel>(
                  value: _selectedContractor,
                  decoration:
                      _inputStyle('Assign to Contractor', Icons.person_search),
                  hint: const Text('Select a linked contractor'),
                  items: _availableContractors
                      .map((c) =>
                          DropdownMenuItem(value: c, child: Text(c.name)))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedContractor = val),
                  validator: (v) => v == null ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                // 3. TASK IDENTITY
                TextFormField(
                    controller: _titleController,
                    decoration: _inputStyle(
                        'Task Title (e.g., Slab Casting)', Icons.task_alt),
                    validator: (v) => v!.isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                TextFormField(
                    controller: _descController,
                    maxLines: 2,
                    decoration:
                        _inputStyle('Work Description', Icons.description)),
                const SizedBox(height: 16),

                // 4. PRIORITY & DATE
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<TaskPriority>(
                        value: _priority,
                        decoration:
                            _inputStyle('Priority', Icons.priority_high),
                        items: TaskPriority.values
                            .map((p) =>
                                DropdownMenuItem(value: p, child: Text(p.name)))
                            .toList(),
                        onChanged: (val) => setState(() => _priority = val!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                              context: context,
                              initialDate: _dueDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now()
                                  .add(const Duration(days: 365)));
                          if (date != null) setState(() => _dueDate = date);
                        },
                        child: InputDecorator(
                            decoration:
                                _inputStyle('Due Date', Icons.calendar_today),
                            child: Text(
                                DateFormat('MMM dd, yyyy').format(_dueDate))),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 5. GRANULAR CHECKLIST
                const Text('Work Checklist Items',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                ..._checklistItemControllers.map((controller) => Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextFormField(
                          controller: controller,
                          decoration: InputDecoration(
                              hintText: 'e.g., Mix ratio check',
                              suffixIcon: const Icon(
                                  Icons.check_box_outline_blank,
                                  size: 20))),
                    )),
                TextButton.icon(
                    onPressed: _addChecklistItem,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Checklist Step')),

                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('DEPLOY & LOG TASK'),
                  ),
                ),
              ],
            ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  InputDecoration _inputStyle(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );
}
