import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/models/project_model.dart';
import 'package:infravision/nav.dart';
import 'package:infravision/providers/project_provider.dart'; // Using the reactive stream provider
import 'package:infravision/theme.dart';

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  ProjectStatus? _selectedStatus;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watching the real-time stream of all projects the user is authorized to see
    final projectsAsync = ref.watch(projectsStreamProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Project Portfolio',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        backgroundColor: colorScheme.surface,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search and Filter Header
          _buildSearchAndFilter(colorScheme),

          Expanded(
            child: projectsAsync.when(
              data: (projects) {
                // Apply Search and Status Filtering
                final filteredProjects = projects.where((p) {
                  final matchesStatus =
                      _selectedStatus == null || p.status == _selectedStatus;
                  final matchesSearch =
                      p.name.toLowerCase().contains(_searchQuery) ||
                          p.city.toLowerCase().contains(_searchQuery) ||
                          p.state.toLowerCase().contains(_searchQuery);
                  return matchesStatus && matchesSearch;
                }).toList();

                if (filteredProjects.isEmpty) {
                  return _EmptyProjectsState(
                      colorScheme: colorScheme, textTheme: textTheme);
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  physics: const BouncingScrollPhysics(),
                  itemCount: filteredProjects.length,
                  itemBuilder: (context, index) {
                    return _ProjectListItem(project: filteredProjects[index]);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) =>
                  Center(child: Text('Sync Error: $error')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter(ColorScheme colorScheme) {
    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
            bottom: BorderSide(color: colorScheme.outline.withOpacity(0.1))),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by site name or city...',
              prefixIcon: Icon(Icons.search, color: colorScheme.primary),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      })
                  : null,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md)),
              filled: true,
              fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.3),
            ),
            onChanged: (value) =>
                setState(() => _searchQuery = value.toLowerCase()),
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _StatusChip(
                  label: 'All Sites',
                  isSelected: _selectedStatus == null,
                  onTap: () => setState(() => _selectedStatus = null),
                ),
                const SizedBox(width: AppSpacing.sm),
                ...ProjectStatus.values.map((status) => Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: _StatusChip(
                        label: status.displayName,
                        isSelected: _selectedStatus == status,
                        onTap: () => setState(() => _selectedStatus = status),
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusChip(
      {required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: colorScheme.primary.withOpacity(0.15),
      checkmarkColor: colorScheme.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: BorderSide(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outline.withOpacity(0.2)),
      ),
    );
  }
}

class _ProjectListItem extends StatelessWidget {
  final ProjectModel project;
  const _ProjectListItem({required this.project});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: InkWell(
        onTap: () => context.push('${AppRoutes.projectDetail}/${project.id}'),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProjectBanner(project, colorScheme),
            Padding(
              padding: AppSpacing.paddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(project.name,
                            style: textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      _ProjectStatusBadge(status: project.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _IconLabel(
                      icon: Icons.location_on_outlined,
                      label: '${project.city}, ${project.state}',
                      colorScheme: colorScheme),
                  _IconLabel(
                      icon: Icons.category_outlined,
                      label: project.projectType,
                      colorScheme: colorScheme),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Progress',
                          style: textTheme.labelLarge
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      Text('${project.progress.toInt()}%',
                          style: textTheme.labelLarge?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: project.progress / 100,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(colorScheme.primary),
                    borderRadius: BorderRadius.circular(10),
                    minHeight: 8,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectBanner(ProjectModel project, ColorScheme colorScheme) {
    return ClipRRect(
      borderRadius:
          const BorderRadius.vertical(top: Radius.circular(AppRadius.md)),
      child: Image.asset(
        project.bannerImageUrl ??
            'assets/images/Building_construction_site_null_1766026030553.jpg',
        height: 140,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: 140,
          color: colorScheme.primaryContainer.withOpacity(0.3),
          child: Icon(Icons.architecture, size: 60, color: colorScheme.primary),
        ),
      ),
    );
  }
}

class _ProjectStatusBadge extends StatelessWidget {
  final ProjectStatus status;
  const _ProjectStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case ProjectStatus.ONGOING:
        color = Colors.green;
        break;
      case ProjectStatus.ON_HOLD:
        color = Colors.orange;
        break;
      case ProjectStatus.COMPLETED:
        color = Colors.blue;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Text(status.displayName,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

class _IconLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  final ColorScheme colorScheme;
  const _IconLabel(
      {required this.icon, required this.label, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: colorScheme.onSurface.withOpacity(0.5)),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: colorScheme.onSurface.withOpacity(0.7), fontSize: 13)),
        ],
      ),
    );
  }
}

class _EmptyProjectsState extends StatelessWidget {
  final ColorScheme colorScheme;
  final TextTheme textTheme;
  const _EmptyProjectsState(
      {required this.colorScheme, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.business_center_outlined,
              size: 80, color: colorScheme.primary.withOpacity(0.2)),
          const SizedBox(height: AppSpacing.md),
          Text('No matching projects found.',
              style: textTheme.titleMedium
                  ?.copyWith(color: colorScheme.onSurface.withOpacity(0.5))),
        ],
      ),
    );
  }
}
