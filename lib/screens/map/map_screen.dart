import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/nav.dart';
import 'package:infravision/providers/project_provider.dart'; // Using the reactive stream
import 'package:infravision/theme.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  ProjectStatus? _filterStatus;
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    // Watching the real-time stream of all projects
    final projectsAsync = ref.watch(projectsStreamProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Site Locations',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        backgroundColor: colorScheme.surface,
      ),
      body: Stack(
        children: [
          projectsAsync.when(
            data: (projects) {
              // Client-side filtering for better UX responsiveness
              var filteredProjects = projects;
              if (_filterStatus != null) {
                filteredProjects = filteredProjects
                    .where((p) => p.status == _filterStatus)
                    .toList();
              }

              return FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: LatLng(
                      19.0760, 72.8777), // Centered on Mumbai/Maharashtra
                  initialZoom: 7.0,
                  minZoom: 5.0,
                  maxZoom: 18.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.infravision.app',
                  ),
                  MarkerLayer(
                    markers: filteredProjects.map((project) {
                      return Marker(
                        point: LatLng(project.latitude, project.longitude),
                        width: 45,
                        height: 45,
                        child: GestureDetector(
                          onTap: () => _showProjectSheet(context, project.id),
                          child: _MapMarker(
                            status: project.status,
                            colorScheme: colorScheme,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Map Error: $error')),
          ),

          // Floating Filter Chips
          Positioned(
            top: AppSpacing.md,
            left: AppSpacing.md,
            right: AppSpacing.md,
            child: _MapFilterBar(
              selectedStatus: _filterStatus,
              onStatusSelected: (status) =>
                  setState(() => _filterStatus = status),
            ),
          ),
        ],
      ),
    );
  }

  void _showProjectSheet(BuildContext context, String projectId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ProjectBottomSheet(projectId: projectId),
    );
  }
}

// --- Specialized UI Components ---

class _MapMarker extends StatelessWidget {
  final ProjectStatus status;
  final ColorScheme colorScheme;

  const _MapMarker({required this.status, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.location_on, size: 45, color: colorScheme.primary),
        Positioned(
          top: 8,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: status == ProjectStatus.COMPLETED
                  ? Colors.green
                  : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: colorScheme.primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _MapFilterBar extends StatelessWidget {
  final ProjectStatus? selectedStatus;
  final Function(ProjectStatus?) onStatusSelected;

  const _MapFilterBar(
      {required this.selectedStatus, required this.onStatusSelected});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: colorScheme.surface.withOpacity(0.9),
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)
        ],
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.paddingSm,
        children: [
          _StatusChip(
            label: 'All Sites',
            isSelected: selectedStatus == null,
            onTap: () => onStatusSelected(null),
          ),
          ...ProjectStatus.values.map((status) => _StatusChip(
                label: status.displayName,
                isSelected: selectedStatus == status,
                onTap: () => onStatusSelected(status),
              )),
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
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: colorScheme.primary.withOpacity(0.2),
        checkmarkColor: colorScheme.primary,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm)),
      ),
    );
  }
}

class _ProjectBottomSheet extends ConsumerWidget {
  final String projectId;
  const _ProjectBottomSheet({required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watching the reactive family provider for the specific project
    final projectAsync = ref.watch(projectDetailProvider(projectId));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      padding: AppSpacing.paddingLg,
      child: projectAsync.when(
        data: (project) {
          if (project == null)
            return const Center(child: Text("Project not found"));
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                  child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: colorScheme.outline.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Image.asset(project.bannerImageUrl ?? '',
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                            color: colorScheme.primaryContainer,
                            width: 100,
                            height: 100,
                            child: const Icon(Icons.business))),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(project.name,
                            style: textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        Text('${project.city}, ${project.state}',
                            style: textTheme.bodyMedium),
                        const SizedBox(height: 8),
                        _StatusBadge(
                            status: project.status, colorScheme: colorScheme),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('${project.progress.toInt()}% Complete',
                  style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold, color: colorScheme.primary)),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                  value: project.progress / 100,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10)),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    context.pop();
                    context.push('${AppRoutes.projectDetail}/${project.id}');
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md))),
                  child: const Text('Go to Project Dashboard',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          );
        },
        loading: () => const SizedBox(
            height: 200, child: Center(child: CircularProgressIndicator())),
        error: (e, s) => Text('Error: $e'),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final ProjectStatus status;
  final ColorScheme colorScheme;
  const _StatusBadge({required this.status, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: colorScheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Text(status.displayName,
          style: TextStyle(
              color: colorScheme.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold)),
    );
  }
}
