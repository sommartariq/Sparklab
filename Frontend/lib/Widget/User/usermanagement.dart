import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api/WhatsAppSupport.dart';
import '../../Api/location.dart';
import '../../Api/role.dart';
import '../Auth/auth_password_fields.dart';
import '../Auth/auth_text_fields.dart';
import '../Bar/appbar.dart';
import '../Drawer/custom_drawer.dart';

class Usermanagement extends StatefulWidget {
  final String screenTitle;
  final VoidCallback onSave;
  final Map<String, dynamic>? initialData;
  final bool isEditMode;
  final List<Map<String, dynamic>>? preloadedRoles;
  final List<Map<String, dynamic>>? preloadedLocations;

  const Usermanagement({
    super.key,
    required this.screenTitle,
    required this.onSave,
    this.initialData,
    required this.isEditMode,
    this.preloadedRoles,
    this.preloadedLocations,
  });

  @override
  State<Usermanagement> createState() => UsermanagementState();
}

class UsermanagementState extends State<Usermanagement> {
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _usernameFocus = FocusNode();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _usernameController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? _selectedLocation;
  String? _selectedRole;
  List<String> _locations = [];
  List<String> _roles = [];
  bool _dataLoaded = false;

  void prefillForm({
    required String email,
    required String role,
    required String location,
    required String username,
  }) {
    _emailController.text = email;
    _usernameController.text = username;
    setState(() {
      _selectedRole = role.isEmpty ? null : role;
      _selectedLocation = location.isEmpty ? null : location;
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.preloadedRoles != null && widget.preloadedLocations != null) {
      _loadPreloadedData();
    } else {
      _fetchDropdownData().then((_) => _prefillIfNeeded());
    }
  }

  void _loadPreloadedData() {
    setState(() {
      _locations = widget.preloadedLocations!
          .where((loc) => loc['active'] == 'Y')
          .map((loc) => loc['description'].toString())
          .toList();

      _roles = widget.preloadedRoles!
          .where((role) => role['active'] == 'Y')
          .map((role) => role['description'].toString())
          .toList();

      _dataLoaded = true;
    });

    _prefillIfNeeded();
  }

  void _prefillIfNeeded() {
    if (widget.initialData == null) return;

    _emailController.text = widget.initialData!['email'] ?? '';
    _usernameController.text = widget.initialData!['username'] ?? '';
    _passwordController.text = '';

    setState(() {
      _selectedLocation = widget.initialData!['location'];
      _selectedRole = widget.initialData!['role'];
    });
  }

  Future<void> _fetchDropdownData() async {
    try {
      final locationService = LoactionApiService();
      final roleService = RoleApiService();

      final results = await Future.wait([
        locationService.fetchLocations(),
        roleService.fetchRoles(),
      ]);

      setState(() {
        _locations = results[0]
            .where((loc) => loc['active'] == 'Y')
            .map((loc) => loc['description'].toString())
            .toList();

        _roles = results[1]
            .where((role) => role['active'] == 'Y')
            .map((role) => role['description'].toString())
            .toList();

        _dataLoaded = true;
        _selectedLocation ??= widget.initialData?['location'];
        _selectedRole ??= widget.initialData?['role'];
      });
    } catch (e) {
      print('Failed to load data: $e');
      setState(() {
        _dataLoaded = true;
      });
    }
  }

  bool validateForm() {
    return _formKey.currentState?.validate() ?? false;
  }

  Map<String, dynamic> getFormData() {
    return {
      'username': _usernameController.text.trim(),
      'email': _emailController.text.trim(),
      'password': _passwordController.text,
      'location': _selectedLocation,
      'role': _selectedRole,
    };
  }

  void clearForm() {
    _usernameController.clear();
    _emailController.clear();
    _passwordController.clear();
    setState(() {
      _selectedLocation = null;
      _selectedRole = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomDrawer(),
      appBar: MyAppBar(
        scaffoldKey: _scaffoldKey,
        title: widget.screenTitle,
      ),
      body: !_dataLoaded
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16.sp),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel("Username"),
                      AuthTextField(
                        size: 15,
                        icon: Icons.person_outline,
                        keyboardType: TextInputType.text,
                        labelText: "Username",
                        obscureText: false,
                        controller: _usernameController,
                        focusNode: _usernameFocus,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) {
                          FocusScope.of(context).requestFocus(_emailFocus);
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your username.';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 2.h),
                      _buildLabel("Email"),
                      AuthTextField(
                        size: 15,
                        icon: Icons.alternate_email,
                        keyboardType: TextInputType.emailAddress,
                        labelText: "Email",
                        obscureText: false,
                        controller: _emailController,
                        focusNode: _emailFocus,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) {
                          FocusScope.of(context).requestFocus(_passwordFocus);
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Please enter your email.';
                          if (!value.contains('@'))
                            return 'Please enter a valid email.';
                          return null;
                        },
                      ),
                      SizedBox(height: 2.h),
                      _buildLabel("Password"),
                      AuthPassField(
                        size: 15,
                        icon: Icons.password_outlined,
                        keyboardType: TextInputType.text,
                        labelText: "Password",
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => (),
                        validator: (value) {
                          if (!widget.isEditMode &&
                              (value == null || value.isEmpty)) {
                            return 'Password is required';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 2.h),
                      _buildLabel("Location"),
                      _buildDropdown(
                        _locations,
                        _selectedLocation,
                        (value) => setState(() => _selectedLocation = value),
                        'Select User Location',
                        (value) =>
                            value == null ? 'Please select a location' : null,
                      ),
                      SizedBox(height: 2.h),
                      _buildLabel("Role"),
                      _buildDropdown(
                        _roles,
                        _selectedRole,
                        (value) => setState(() => _selectedRole = value),
                        'Select Role',
                        (value) =>
                            value == null ? 'Please select a role' : null,
                      ),
                      SizedBox(height: 2.h),
                      ElevatedButton(
                        onPressed: widget.onSave,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          backgroundColor: const Color(0xFF5D5B8D),
                          foregroundColor: Colors.white,
                        ),
                        child: Text("Save", style: TextStyle(fontSize: 16.sp)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
    );
  }

  Widget _buildDropdown(
    List<String> items,
    String? selectedValue,
    void Function(String?)? onChanged,
    String hint,
    String? Function(String?)? validator,
  ) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        filled: true,
        fillColor: const Color(0xffE7E7F2),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      value: selectedValue,
      hint: Text(hint),
      items: items.map((item) {
        return DropdownMenuItem(value: item, child: Text(item));
      }).toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }
}
