import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Api/role.dart';

import '../../Helper/showTopSnackBar.dart';
import '../../Widget/Homepage/ToggleForm.dart';

class Adminrole extends StatefulWidget {
  const Adminrole({super.key});

  @override
  State<Adminrole> createState() => _AdminroleState();
}

class _AdminroleState extends State<Adminrole> {
  final TextEditingController controller = TextEditingController();
  final RoleApiService apiService = RoleApiService();

  Map<String, bool> toggles = {};
  List<Map<String, dynamic>> roles = [];

  bool isLoading = false;
  bool isEditMode = false;
  String? editingRoleId;

  @override
  void initState() {
    super.initState();
    loadRoles();
  }

  Future<void> loadRoles() async {
    setState(() => isLoading = true);
    try {
      final data = await apiService.fetchRoles();
      print("hello${data}");
      setState(() {
        roles = data;
        for (var role in data) {
          print("Fetched role: ${role['description']} - ID: ${role['id']}");
        }
      });
    } catch (e) {
      print("Error loading roles: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void handleToggleChange(String id, bool isActive) async {
    setState(() => isLoading = true);
    try {
      final index = roles.indexWhere((role) => role['id'].toString() == id);
      if (index != -1) {
        final String description = roles[index]['description'] ?? '';
        setState(() {
          roles[index]['active'] = isActive ? 'Y' : 'N';
        });

        await apiService.editRole(id, description, isActive ? 'Y' : 'N');
      }
    } catch (e) {
      print("Error updating role status: $e");
      await loadRoles();
    } finally {
      setState(() => isLoading = false);
    }
  }

  void handleSave() async {
    setState(() => isLoading = true);

    try {
      if (isEditMode && editingRoleId != null) {
        await apiService.editRole(
          editingRoleId!,
          controller.text.trim(),
          'Y',
        );

        setState(() {
          isEditMode = false;
          editingRoleId = null;
        });
      } else {
        await apiService.createRole(
          '',
          controller.text.trim(),
          'Y',
        );
      }

      await loadRoles();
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
      editingRoleId = id;
      controller.text = description;
    });
  }

  void cancelEdit() {
    setState(() {
      isEditMode = false;
      editingRoleId = null;
      controller.clear();
    });
  }

  void handleDelete(String roleId) async {
    if (roleId.isEmpty) {
      print("Error: Role ID is null or empty");
      return;
    }

    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this role?'),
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
      await apiService.deleteRole(roleId);

      if (editingRoleId == roleId) {
        isEditMode = false;
        editingRoleId = null;
        controller.clear();
      }

      await loadRoles();
      showTopMessage(context, 'Role deleted successfully');
    } catch (e) {
      print("Error deleting role: $e");
      showTopMessage(context, 'Failed to delete role', isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ToggleFormScreen(
          screenTitle: "User Role Creation",
          inputLabel: isEditMode ? "Edit Role" : "Create Role",
          inputHint: "Enter User Role",
          controller: controller,
          items: roles
              .where((role) => role['description'] != null)
              .map((role) => {
                    'id': role['id'] ?? '',
                    'description': role['description'] ?? '',
                    'active': role['active'] ?? 'N',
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
