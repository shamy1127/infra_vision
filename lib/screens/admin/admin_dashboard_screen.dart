import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/models/project_model.dart';
import 'package:infravision/providers/project_provider.dart';
import 'package:infravision/theme.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allProjectsAsync = ref.watch(allProjectsProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Global Site Monitor'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: allProjectsAsync.when(
        data: (projects) => ListView.builder(
          padding: AppSpacing.paddingMd,
          itemCount: projects.length,
          itemBuilder: (context, index) {
            final project = projects[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(project.name,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.indigo.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(project.city,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.indigo)),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _AssignmentRow(
                      label: "BUILDER",
                      name: project.ownerName,
                      icon: Icons.business,
                      color: Colors.blue,
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: Icon(Icons.south, size: 16, color: Colors.grey),
                    ),
                    _AssignmentRow(
                      label: "CONTRACTOR",
                      name: project.contractorCompany,
                      icon: Icons.engineering,
                      color: Colors.orange,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading global data: $e')),
      ),
    );
  }
}

class _AssignmentRow extends StatelessWidget {
  final String label, name;
  final IconData icon;
  final Color color;

  const _AssignmentRow(
      {required this.label,
      required this.name,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold)),
            Text(name,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }
}
