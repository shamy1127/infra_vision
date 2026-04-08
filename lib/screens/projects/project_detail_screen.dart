import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/providers/project_provider.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/providers/project_provider.dart'
    show projectServiceProvider;
import 'package:infravision/theme.dart';
import 'package:intl/intl.dart';
import 'package:infravision/models/project_model.dart';
import 'package:url_launcher/url_launcher.dart';

class ProjectDetailScreen extends ConsumerWidget {
  final String projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(projectDetailProvider(projectId));
    final currentUser = ref.watch(currentUserProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: projectAsync.when(
        data: (project) {
          if (project == null) {
            return const Center(child: Text('Project records not found.'));
          }

          final bool isOwner = currentUser?.id == project.ownerId;
          final bool isOngoing = project.status == ProjectStatus.ONGOING;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                backgroundColor: colorScheme.surface,
                leading: IconButton(
                  icon: const CircleAvatar(
                    backgroundColor: Colors.black26,
                    child: Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  onPressed: () => context.pop(),
                ),
                actions: [
                  _HeaderMenu(projectId: projectId),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildHeaderImage(project.bannerImageUrl, colorScheme),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black54],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: AppSpacing.paddingLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ProjectHeaderSection(
                        project: project,
                        textTheme: textTheme,
                        colorScheme: colorScheme,
                      ),
                      const Divider(height: AppSpacing.xl),

                      // Completion Logic Card
                      _buildStatusActionCard(context, ref, project, isOwner,
                          isOngoing, colorScheme, textTheme),

                      const SizedBox(height: AppSpacing.xl),

                      _SectionTitle(
                          title: 'On-Site Location', textTheme: textTheme),
                      const SizedBox(height: AppSpacing.md),
                      _SiteMapPreview(project: project),

                      const SizedBox(height: AppSpacing.xl),

                      _SectionTitle(
                          title: 'Timeline & Status', textTheme: textTheme),
                      const SizedBox(height: AppSpacing.md),
                      _DetailRow(
                          label: 'Project Type', value: project.projectType),
                      _DetailRow(
                        label: 'Status',
                        value: project.status.displayName,
                        valueColor: project.status == ProjectStatus.COMPLETED
                            ? Colors.green
                            : colorScheme.primary,
                      ),
                      _DetailRow(
                        label: 'Deadline',
                        value: DateFormat('MMMM dd, yyyy')
                            .format(project.expectedCompletionDate),
                        valueColor: project.expectedCompletionDate
                                    .isBefore(DateTime.now()) &&
                                isOngoing
                            ? Colors.red
                            : null,
                      ),

                      const SizedBox(height: AppSpacing.xl),
                      _SectionTitle(
                          title: 'Stakeholders', textTheme: textTheme),
                      const SizedBox(height: AppSpacing.md),
                      _StakeholderCard(
                        role: 'Project Owner',
                        name: project.ownerName,
                        subtext: project.ownerEmail,
                        icon: Icons.business_center_outlined,
                        colorScheme: colorScheme,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _StakeholderCard(
                        role: 'Lead Contractor',
                        name: project.contractorCompany,
                        subtext: 'Contact: ${project.contractorContact}',
                        icon: Icons.engineering_outlined,
                        colorScheme: colorScheme,
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildStatusActionCard(
      BuildContext context,
      WidgetRef ref,
      ProjectModel project,
      bool isOwner,
      bool isOngoing,
      ColorScheme colorScheme,
      TextTheme textTheme) {
    if (!isOngoing) {
      return Container(
        padding: AppSpacing.paddingLg,
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: Colors.green.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Project Completed",
                      style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold, color: Colors.green)),
                  Text("This site is verified and closed.",
                      style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (isOwner) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(title: 'Handover Management', textTheme: textTheme),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () => _showCompletionDialog(context, ref, project),
              icon: const Icon(Icons.verified_outlined),
              label: const Text("MARK AS COMPLETED"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md)),
              ),
            ),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  Future<void> _showCompletionDialog(
      BuildContext context, WidgetRef ref, ProjectModel project) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Final Site Handover?'),
        content: Text(
            'Mark "${project.name}" as completed? This will set progress to 100%.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green, foregroundColor: Colors.white),
            child: const Text('YES, COMPLETE'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(projectServiceProvider).completeProject(project.id);
    }
  }

  Widget _buildHeaderImage(String? url, ColorScheme colorScheme) {
    if (url != null && url.startsWith('http')) {
      return Image.network(url, fit: BoxFit.cover);
    }
    return Image.asset(
      'assets/images/Building_construction_site_null_1766026030553.jpg',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: colorScheme.surfaceVariant,
        child: Icon(Icons.architecture, size: 80, color: colorScheme.primary),
      ),
    );
  }
}

class _ProjectHeaderSection extends StatelessWidget {
  final ProjectModel project;
  final TextTheme textTheme;
  final ColorScheme colorScheme;

  const _ProjectHeaderSection(
      {required this.project,
      required this.textTheme,
      required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(project.name,
            style: textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.location_on, color: colorScheme.primary, size: 18),
            const SizedBox(width: 4),
            Expanded(
                child: Text('${project.address}, ${project.city}',
                    style: textTheme.bodyLarge)),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Site Progress',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text('${project.progress.toInt()}%',
                style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: project.progress / 100,
          backgroundColor: colorScheme.surfaceVariant,
          valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
          borderRadius: BorderRadius.circular(10),
          minHeight: 12,
        ),
      ],
    );
  }
}

class _SiteMapPreview extends StatelessWidget {
  final ProjectModel project;
  const _SiteMapPreview({required this.project});

  Future<void> _launchNavigation() async {
    final String url =
        "https://www.google.com/maps/search/?api=1&query=${project.latitude},${project.longitude}";
    final Uri googleMapsUrl = Uri.parse(url);
    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final latLng = LatLng(project.latitude, project.longitude);
    return Column(
      children: [
        Container(
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: GoogleMap(
              initialCameraPosition: CameraPosition(target: latLng, zoom: 15),
              markers: {
                Marker(markerId: const MarkerId('site'), position: latLng)
              },
              liteModeEnabled: false,
              zoomControlsEnabled: false,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _launchNavigation,
            icon: const Icon(Icons.directions),
            label: const Text('OPEN IN GOOGLE MAPS'),
          ),
        ),
      ],
    );
  }
}

class _HeaderMenu extends ConsumerWidget {
  final String projectId;
  const _HeaderMenu({required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.white),
      onSelected: (value) async {
        if (value == 'delete') {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Delete Project?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('CANCEL')),
                TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('DELETE',
                        style: TextStyle(color: Colors.red))),
              ],
            ),
          );
          if (confirmed == true) {
            await ref.read(projectServiceProvider).deleteProject(projectId);
            if (context.mounted) context.pop();
          }
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'archive', child: Text('Archive Site')),
        PopupMenuItem(
            value: 'delete',
            child: Text('Delete Site', style: TextStyle(color: Colors.red))),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final TextTheme textTheme;
  const _SectionTitle({required this.title, required this.textTheme});
  @override
  Widget build(BuildContext context) => Text(title,
      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold));
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  final Color? valueColor;
  const _DetailRow({required this.label, required this.value, this.valueColor});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey)),
            Text(value,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: valueColor)),
          ],
        ),
      );
}

class _StakeholderCard extends StatelessWidget {
  final String role, name, subtext;
  final IconData icon;
  final ColorScheme colorScheme;
  const _StakeholderCard(
      {required this.role,
      required this.name,
      required this.subtext,
      required this.icon,
      required this.colorScheme});
  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        color: colorScheme.surfaceVariant.withOpacity(0.3),
        child: ListTile(
          leading: CircleAvatar(child: Icon(icon, size: 20)),
          title: Text(role,
              style:
                  const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14)),
              Text(subtext, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      );
}
