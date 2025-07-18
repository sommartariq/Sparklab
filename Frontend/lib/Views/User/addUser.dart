import 'package:flutter/material.dart';
import 'package:mse_02/Views/User/viewUser.dart';
import '../../Api/register.dart';
import '../../Helper/showTopSnackBar.dart';
import '../../Widget/User/usermanagement.dart';
import '../../Api/location.dart';
import '../../Api/role.dart';

class Adduser extends StatefulWidget {
  final Map<String, dynamic>? user; // If present = edit mode

  const Adduser({super.key, this.user});

  @override
  State<Adduser> createState() => _AdduserState();
}

class _AdduserState extends State<Adduser> {
  final GlobalKey<UsermanagementState> _userManagementKey =
      GlobalKey<UsermanagementState>();
  final AuthRegisterService _authService = AuthRegisterService();
  // ignore: unused_field
  bool _isLoading = false;

  // Pre-fetch data to avoid delays
  List<Map<String, dynamic>> _roles = [];
  List<Map<String, dynamic>> _locations = [];
  bool _dataLoaded = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      // Fetch roles and locations once
      final roleService = RoleApiService();
      final locationService = LoactionApiService();

      final results = await Future.wait([
        roleService.fetchRoles(),
        locationService.fetchLocations(),
      ]);

      _roles = results[0];
      _locations = results[1];

      setState(() {
        _dataLoaded = true;
      });

      // If in edit mode, prefill immediately after data loads
      if (widget.user != null) {
        _prefillForm();
      }
    } catch (e) {
      print('Error loading initial data: $e');
      setState(() {
        _dataLoaded = true; // Allow UI to show even if data fails
      });
    }
  }

  void _prefillForm() {
    if (_userManagementKey.currentState == null) {
      // If widget isn't ready yet, wait a bit and try again
      Future.delayed(Duration(milliseconds: 100), _prefillForm);
      return;
    }

    final user = widget.user!;

    // Find role and location names
    final roleName = _roles.firstWhere(
          (r) => r['id'] == user['role_id'],
          orElse: () => {'description': ''},
        )['description'] ??
        '';

    final locationName = _locations.firstWhere(
          (l) => l['id'] == user['location_id'],
          orElse: () => {'description': ''},
        )['description'] ??
        '';

    // Prefill the form immediately
    _userManagementKey.currentState!.prefillForm(
      email: user['email'] ?? '',
      username: user['username'] ?? '',
      role: roleName,
      location: locationName,
    );
  }

  Future<void> _handleSaveOrUpdate() async {
    final userManagementState = _userManagementKey.currentState;

    if (userManagementState == null || !userManagementState.validateForm()) {
      showTopMessage(context, 'Please fill all required fields correctly',
          isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final formData = userManagementState.getFormData();
      final roleId = _getRoleId(formData['role']);
      final locationId = _getLocationId(formData['location']);

      if (roleId == null || locationId == null) {
        showTopMessage(context, 'Invalid role or location selected',
            isError: true);
        return;
      }

      Map<String, dynamic> result;

      if (widget.user == null) {
        // Create user
        result = await _authService.registerUser(
          username: formData['username'],
          email: formData['email'],
          password: formData['password'],
          roleId: roleId,
          locationId: locationId,
        );
      } else {
        // Update user
        result = await _authService.updateUser(
          username: formData['username'],
          id: widget.user!['id'],
          email: formData['email'],
          password: formData['password'],
          roleId: roleId,
          locationId: locationId,
        );
      }

      if (result['success']) {
        showTopMessage(
          context,
          widget.user == null
              ? 'User created successfully!'
              : 'User updated successfully!',
          isError: false,
        ).then((_) {
          Navigator.pop(context, true);
        });
        return;
      } else {
        showTopMessage(context, result['message'] ?? 'Operation failed',
            isError: true);
      }
    } catch (e) {
      showTopMessage(context, 'Error: ${e.toString()}', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  int? _getRoleId(String roleName) {
    try {
      return _roles.firstWhere(
          (r) => r['description'] == roleName && r['active'] == 'Y',
          orElse: () => {})['id'];
    } catch (_) {
      return null;
    }
  }

  int? _getLocationId(String locationName) {
    try {
      return _locations.firstWhere(
          (l) => l['description'] == locationName && l['active'] == 'Y',
          orElse: () => {})['id'];
    } catch (_) {
      return null;
    }
  }

  void _navigateToListScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const Viewuser(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.user != null;

    if (!_dataLoaded) {
      return Container(
        color: Colors.black.withOpacity(0.3),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Stack(
      children: [
        Usermanagement(
          key: _userManagementKey,
          screenTitle: isEditMode ? "Edit User" : "Create User",
          onSave: _handleSaveOrUpdate,
          initialData: null,
          isEditMode: isEditMode,
          preloadedRoles: _roles,
          preloadedLocations: _locations,
        ),
        if (!isEditMode)
          Positioned(
            bottom: 80,
            right: 20,
            child: FloatingActionButton(
              heroTag: "viewUsers",
              onPressed: _navigateToListScreen,
              backgroundColor: Colors.green,
              child: const Icon(Icons.list, color: Colors.white),
              tooltip: 'View All Users',
            ),
          ),
      ],
    );
  }
}
