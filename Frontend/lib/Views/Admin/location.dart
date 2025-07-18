import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mse_02/Api/location.dart';

import '../../Helper/showTopSnackBar.dart';
import '../../Widget/Homepage/ToggleForm.dart';

class Location extends StatefulWidget {
  const Location({super.key});

  @override
  State<Location> createState() => _LocationState();
}

class _LocationState extends State<Location> {
  final TextEditingController controller = TextEditingController();
  final LoactionApiService apiService = LoactionApiService();

  Map<String, bool> toggles = {};
  List<Map<String, dynamic>> locations = [];

  bool isLoading = false;
  bool isEditMode = false;
  String? editingLocationId;

  @override
  void initState() {
    super.initState();
    loadLocations();
  }

  Future<void> loadLocations() async {
    setState(() => isLoading = true);
    try {
      final data = await apiService.fetchLocations();
      print("hello${data}");
      setState(() {
        locations = data;
        for (var location in data) {
          print(
              "Fetched location: ${location['description']} - ID: ${location['id']}");
        }
      });
    } catch (e) {
      print("Error loading locations: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void handleToggleChange(String id, bool isActive) async {
    setState(() => isLoading = true);
    try {
      final index =
          locations.indexWhere((location) => location['id'].toString() == id);
      if (index != -1) {
        final String description = locations[index]['description'] ?? '';

        setState(() {
          locations[index]['active'] = isActive ? 'Y' : 'N';
        });

        await apiService.editLocation(id, description, isActive ? 'Y' : 'N');
      }
    } catch (e) {
      print("Error updating location status: $e");
      await loadLocations();
    } finally {
      setState(() => isLoading = false);
    }
  }

  void handleSave() async {
    setState(() => isLoading = true);

    try {
      if (isEditMode && editingLocationId != null) {
        await apiService.editLocation(
          editingLocationId!,
          controller.text.trim(),
          'Y',
        );

        setState(() {
          isEditMode = false;
          editingLocationId = null;
        });
      } else {
        await apiService.createLocation(
          controller.text.trim(),
          'Y',
        );
      }

      await loadLocations();
      controller.clear();
    } catch (e) {
      print("Error during save: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void startEditing(String id, String description) {
    print("startEditing() called with id: $id, description: $description");
    setState(() {
      isEditMode = true;
      editingLocationId = id;
      controller.text = description;
    });
  }

  void cancelEdit() {
    setState(() {
      isEditMode = false;
      editingLocationId = null;
      controller.clear();
    });
  }

  void handleDelete(String locationId) async {
    if (locationId.isEmpty) {
      print("Error: Location ID is null or empty");
      return;
    }

    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this location?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => isLoading = true);
    try {
      await apiService.deleteLocation(locationId);

      if (editingLocationId == locationId) {
        isEditMode = false;
        editingLocationId = null;
        controller.clear();
      }

      await loadLocations();
      showTopMessage(context, 'Location deleted successfully');
    } catch (e) {
      print("Error deleting location: $e");
      showTopMessage(context, 'Failed to delete location', isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ToggleFormScreen(
          screenTitle: "Location Creation",
          inputLabel: isEditMode ? "Edit Location" : "Create Location",
          inputHint: "Enter Location",
          controller: controller,
          items: locations
              .where((location) => location['description'] != null)
              .map((location) => {
                    'id': location['id'] ?? '',
                    'description': location['description'] ?? '',
                    'active': location['active'] ?? 'N',
                  })
              .toList(),
          toggles: toggles,
          onSave: handleSave,
          onEdit: (id, description) => startEditing(id, description),
          onCancel: isEditMode ? cancelEdit : null,
          onDelete: handleDelete,
          isEditMode: isEditMode,
          saveButtonLabel: isEditMode ? "Update" : "Save",
          onToggleChanged: handleToggleChange,
        ),
        if (isLoading)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}
