import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Api/vendor.dart';
import '../../Helper/showTopSnackBar.dart';
import '../../Widget/Homepage/ToggleForm.dart';

class Vendor extends StatefulWidget {
  const Vendor({super.key});

  @override
  State<Vendor> createState() => _VendorState();
}

class _VendorState extends State<Vendor> {
  final TextEditingController controller = TextEditingController();
  final VendorApiService apiService = VendorApiService();

  Map<String, bool> toggles = {};
  List<Map<String, dynamic>> vendors = [];

  bool isLoading = false;
  bool isEditMode = false;
  String? editingVendorId;

  @override
  void initState() {
    super.initState();
    loadVendors();
  }

  Future<void> loadVendors() async {
    setState(() => isLoading = true);
    try {
      final data = await apiService.fetchVendors();
      print("hello${data}");
      setState(() {
        vendors = data;
        for (var vendor in data) {
          print(
              "Fetched vendor: ${vendor['description']} - ID: ${vendor['id']}");
        }
      });
    } catch (e) {
      print("Error loading vendors: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void handleToggleChange(String id, bool isActive) async {
    setState(() => isLoading = true);
    try {
      final index =
          vendors.indexWhere((vendor) => vendor['id'].toString() == id);
      if (index != -1) {
        final String description = vendors[index]['description'] ?? '';
        setState(() {
          vendors[index]['active'] = isActive ? 'Y' : 'N';
        });

        await apiService.editVendor(id, description, isActive ? 'Y' : 'N');
      }
    } catch (e) {
      print("Error updating role status: $e");
      await loadVendors();
    } finally {
      setState(() => isLoading = false);
    }
  }

  void handleSave() async {
    setState(() => isLoading = true);

    try {
      if (isEditMode && editingVendorId != null) {
        await apiService.editVendor(
          editingVendorId!,
          controller.text.trim(),
          'Y',
        );

        setState(() {
          isEditMode = false;
          editingVendorId = null;
        });
      } else {
        await apiService.createVendor(
          '',
          controller.text.trim(),
          'Y',
        );
      }

      await loadVendors();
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
      editingVendorId = id;
      controller.text = description;
    });
  }

  void cancelEdit() {
    setState(() {
      isEditMode = false;
      editingVendorId = null;
      controller.clear();
    });
  }

  void handleDelete(String vendorId) async {
    if (vendorId.isEmpty) {
      print("Error: Vendor ID is null or empty");
      return;
    }

    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this vedor?'),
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
      await apiService.deleteVendor(vendorId);
      if (editingVendorId == vendorId) {
        isEditMode = false;
        editingVendorId = null;
        controller.clear();
      }

      await loadVendors();
      showTopMessage(context, 'Vendor deleted successfully');
    } catch (e) {
      print("Error deleting vendor: $e");
      showTopMessage(context, 'Failed to delete vendor', isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ToggleFormScreen(
          screenTitle: "Vendor Creation",
          inputLabel: isEditMode ? "Edit Vendor" : "Create Vendor",
          inputHint: "Enter Vendor",
          controller: controller,
          items: vendors
              .where((vendor) => vendor['description'] != null)
              .map((vendor) => {
                    'id': vendor['id'] ?? '',
                    'description': vendor['description'] ?? '',
                    'active': vendor['active'] ?? 'N',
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
