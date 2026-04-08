import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:infravision/models/project_model.dart';
import 'package:infravision/models/user_model.dart';
import 'package:infravision/providers/project_provider.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/theme.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class AddProjectScreen extends ConsumerStatefulWidget {
  const AddProjectScreen({super.key});

  @override
  ConsumerState<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends ConsumerState<AddProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _typeController = TextEditingController(text: 'Residential');

  DateTime _startDate = DateTime.now();
  DateTime _expectedCompletionDate =
      DateTime.now().add(const Duration(days: 180));
  bool _isLoading = false;
  List<UserModel> _contractors = [];
  UserModel? _selectedContractor;

  double _lat = 18.6298;
  double _lng = 73.7997;

  @override
  void initState() {
    super.initState();
    _loadContractors();
  }

  Future<void> _loadContractors() async {
    try {
      final contractors =
          await ref.read(authServiceProvider).getAvailableContractors();
      setState(() {
        _contractors = contractors;
      });
    } catch (e) {
      debugPrint("Error fetching contractors: $e");
    }
  }

  /// REFINED: Robust GPS Location Fetching for Web/Mobile
  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      // 1. Check Service
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'Location services are disabled.';

      // 2. Check Permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw 'Permission denied.';
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Permissions are permanently denied. Please enable them in browser settings.';
      }

      // 3. Get Position with Timeout (Crucial for Chrome)
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      setState(() {
        _lat = position.latitude;
        _lng = position.longitude;
      });

      // 4. Reverse Geocode with Fallback
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        ).timeout(const Duration(seconds: 5));

        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          setState(() {
            _cityController.text = p.locality ?? p.subAdministrativeArea ?? '';
            _addressController.text = "${p.street}, ${p.subLocality ?? ''}";
          });
        }
      } catch (e) {
        // Partial Success: Lat/Lng found, but address lookup failed
        debugPrint("Address lookup failed: $e");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text("GPS Captured! Please enter the City name manually."),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("GPS Location Captured!"),
              backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Location Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<List<Location>> _getAddressSuggestions(String pattern) async {
    if (pattern.length < 3 || _cityController.text.isEmpty) return [];

    try {
      String searchQuery =
          "$pattern, ${_cityController.text.trim()}, Maharashtra, India";
      List<Location> locations = await locationFromAddress(searchQuery);
      return locations.take(5).toList();
    } catch (e) {
      return [];
    }
  }

  Future<String> _getReadableAddress(Location loc) async {
    try {
      List<Placemark> p =
          await placemarkFromCoordinates(loc.latitude, loc.longitude);
      if (p.isNotEmpty) {
        final place = p.first;
        return "${place.street}, ${place.subLocality ?? place.locality}";
      }
    } catch (_) {}
    return "Selected Location";
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _expectedCompletionDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      helpText: 'EXPECTED COMPLETION DATE',
    );
    if (picked != null) {
      setState(() => _expectedCompletionDate = picked);
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedContractor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a contractor')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final currentUser = ref.read(currentUserProvider);
    final String projectId = const Uuid().v4();

    final newProject = ProjectModel(
      id: projectId,
      ownerId: currentUser?.id ?? '',
      teamMemberIds: [currentUser?.id ?? '', _selectedContractor!.id],
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      state: 'Maharashtra',
      latitude: _lat,
      longitude: _lng,
      startDate: _startDate,
      expectedCompletionDate: _expectedCompletionDate,
      projectType: _typeController.text.trim(),
      status: ProjectStatus.ONGOING,
      progress: 0.0,
      ownerName: currentUser?.name ?? 'Admin',
      ownerEmail: currentUser?.email ?? '',
      ownerPhone: currentUser?.phone ?? '',
      contractorCompany: _selectedContractor!.name,
      contractorContact: _selectedContractor!.phone,
      teamMembers: [],
      galleryImages: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      await ref.read(projectServiceProvider).addProject(newProject);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Site initialized successfully!'),
              backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Site Setup'),
        leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(context, 'Project Identity'),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _nameController,
                decoration: _inputStyle('Site Name', Icons.business),
                validator: (v) => v!.isEmpty ? 'Please enter a name' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<UserModel>(
                value: _selectedContractor,
                isExpanded: true,
                decoration:
                    _inputStyle('Assign Contractor', Icons.person_search),
                items: _contractors.map((contractor) {
                  return DropdownMenuItem(
                    value: contractor,
                    child: Text('${contractor.name} (${contractor.email})',
                        overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedContractor = val),
                validator: (v) => v == null ? 'Assignment is required' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _typeController,
                decoration: _inputStyle('Project Type', Icons.category),
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildSectionHeader(context, 'Timeline'),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today, color: Colors.blue),
                title: const Text('Expected Completion Date'),
                subtitle: Text(DateFormat('EEEE, MMM d, yyyy')
                    .format(_expectedCompletionDate)),
                trailing: TextButton(
                  onPressed: () => _selectDate(context),
                  child: const Text('CHANGE'),
                ),
              ),
              const Divider(height: 40),
              _buildSectionHeader(context, 'Site Location'),
              const SizedBox(height: AppSpacing.md),

              // REFINED: GPS LOCATION BUTTON
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _getCurrentLocation,
                icon: const Icon(Icons.my_location),
                label: const Text("USE MY CURRENT GPS LOCATION"),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  side: BorderSide(color: colorScheme.primary.withOpacity(0.5)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md)),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              TextFormField(
                controller: _cityController,
                decoration: _inputStyle('City (e.g. Pune)', Icons.map),
                onChanged: (val) => setState(() {}),
                validator: (v) => v!.isEmpty ? 'City is required first' : null,
              ),
              const SizedBox(height: AppSpacing.md),

              TypeAheadField<Location>(
                controller: _addressController,
                builder: (context, controller, focusNode) => TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: _cityController.text.isNotEmpty,
                  decoration: _inputStyle(
                      _cityController.text.isEmpty
                          ? 'Enter City Above First'
                          : 'Search Street in ${_cityController.text}',
                      Icons.location_on),
                  validator: (v) => v!.isEmpty ? 'Address is required' : null,
                ),
                suggestionsCallback: (pattern) =>
                    _getAddressSuggestions(pattern),
                itemBuilder: (context, location) {
                  return FutureBuilder<String>(
                    future: _getReadableAddress(location),
                    builder: (context, snap) => ListTile(
                      leading: const Icon(Icons.location_city, size: 18),
                      title: Text(snap.data ?? "Loading..."),
                    ),
                  );
                },
                onSelected: (location) async {
                  String readable = await _getReadableAddress(location);
                  setState(() {
                    _addressController.text = readable;
                    _lat = location.latitude;
                    _lng = location.longitude;
                  });
                },
              ),

              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md)),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('CREATE & SYNC MAP SITE',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ));
  }

  InputDecoration _inputStyle(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.grey.withOpacity(0.05),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md)),
      );

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _typeController.dispose();
    super.dispose();
  }
}
