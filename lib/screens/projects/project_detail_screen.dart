import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infravision/nav.dart';
import 'package:infravision/screens/dashboard/builder_dashboard.dart';
import 'package:infravision/theme.dart';
import 'package:intl/intl.dart';

class ProjectDetailScreen extends ConsumerWidget {
  final String projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(FutureProvider((ref) async {
      return ref.read(projectServiceProvider).getProjectById(projectId);
    }));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: projectAsync.when(
        data: (project) {
          if (project == null) {
            return Center(child: Text('Project not found'));
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Image.asset(
                    project.bannerImageUrl ??
                        'assets/images/Building_construction_site_null_1766026030553.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: colorScheme.surfaceContainerHighest,
                      child: Icon(Icons.construction,
                          size: 80, color: colorScheme.primary),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: AppSpacing.paddingLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.name,
                        style: textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Icon(Icons.location_on,
                              size: 18, color: colorScheme.primary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${project.address}, ${project.city}, ${project.state}',
                              style: textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      LinearProgressIndicator(
                        value: project.progress / 100,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(colorScheme.primary),
                        minHeight: 8,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${project.progress.toInt()}% Complete',
                        style: textTheme.titleMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text('Project Details',
                          style: textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.md),
                      _DetailRow(label: 'Type', value: project.projectType),
                      _DetailRow(
                          label: 'Status', value: project.status.displayName),
                      _DetailRow(
                          label: 'Start Date',
                          value: DateFormat('MMM dd, yyyy')
                              .format(project.startDate)),
                      _DetailRow(
                          label: 'Expected Completion',
                          value: DateFormat('MMM dd, yyyy')
                              .format(project.expectedCompletionDate)),
                      const SizedBox(height: AppSpacing.xl),
                      Text('Owner Information',
                          style: textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.md),
                      _DetailRow(label: 'Name', value: project.ownerName),
                      _DetailRow(label: 'Phone', value: project.ownerPhone),
                      _DetailRow(label: 'Email', value: project.ownerEmail),
                      const SizedBox(height: AppSpacing.xl),
                      Text('Contractor',
                          style: textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: AppSpacing.md),
                      _DetailRow(
                          label: 'Company', value: project.contractorCompany),
                      _DetailRow(
                          label: 'Contact', value: project.contractorContact),
                      const SizedBox(height: AppSpacing.xl),
                      if (project.teamMembers.isNotEmpty) ...[
                        Text('Team Members',
                            style: textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: AppSpacing.md),
                        ...project.teamMembers.map((member) => Container(
                              margin:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              padding: AppSpacing.paddingMd,
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.3),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: colorScheme.primary,
                                    child: Icon(Icons.person,
                                        color: colorScheme.onPrimary),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(member.name,
                                            style: textTheme.titleMedium
                                                ?.copyWith(
                                                    fontWeight:
                                                        FontWeight.w600)),
                                        Text(member.role,
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                    color: colorScheme.onSurface
                                                        .withValues(
                                                            alpha: 0.6))),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.phone,
                                        color: colorScheme.primary),
                                    onPressed: () {},
                                  ),
                                ],
                              ),
                            )),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                      if (project.galleryImages.isNotEmpty) ...[
                        Text('Gallery',
                            style: textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: AppSpacing.md),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: AppSpacing.sm,
                            mainAxisSpacing: AppSpacing.sm,
                          ),
                          itemCount: project.galleryImages.length,
                          itemBuilder: (context, index) => ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            child: Image.asset(
                              project.galleryImages[index],
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                color: colorScheme.surfaceContainerHighest,
                                child: Icon(Icons.image,
                                    color: colorScheme.primary),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error loading project')),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style:
                  textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
