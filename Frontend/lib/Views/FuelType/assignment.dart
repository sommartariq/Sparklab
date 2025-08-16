import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
import 'package:mse_02/Views/FuelType/view_assignment.dart'; // Make sure this file exists
import 'package:mse_02/Widget/Drawer/custom_drawer.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../Api/assignment.dart';
import '../../Api/fueltypes.dart';
import '../../Api/vendor.dart';
import '../../Helper/showTopSnackBar.dart';
import '../../Widget/Bar/appbar.dart';

class Assignment extends StatefulWidget {
  const Assignment({Key? key}) : super(key: key);

  @override
  _AssignmentState createState() => _AssignmentState();
}

class _AssignmentState extends State<Assignment> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<Map<String, dynamic>> _vendors = [];
  List<Map<String, dynamic>> _fuelTypes = [];
  Map<String, dynamic>? _selectedVendor;
  List<Map<String, dynamic>> _selectedFuelTypes = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      _vendors = await VendorApiService().fetchVendors();
      final raw = await FueltypesApiService().fetchFuelTypes();
      _fuelTypes = raw.map((fuel) {
        final rate = fuel['rate'] is num
            ? fuel['rate']
            : double.tryParse(fuel['rate'].toString()) ?? 0.0;
        return {
          'id': fuel['id'],
          'description': fuel['description'] ?? 'Unknown',
          'rate': rate,
          'active': fuel['active'] == 'Y'
        };
      }).toList();
    } catch (e) {
      if (mounted) {
        showTopMessage(context, "Failed to load data", isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _onVendorChanged(Map<String, dynamic>? vendor) {
    setState(() {
      _selectedVendor = vendor;
      _selectedFuelTypes.clear();
    });
  }

  void _onFuelTypeChanged(bool? checked, Map<String, dynamic> fuel) {
    setState(() {
      if (checked == true) {
        _selectedFuelTypes.add({
          ...fuel,
          'customRate': fuel['rate'].toString(),
          'effectiveDate': null,
          'active': fuel['active'],
        });
      } else {
        _selectedFuelTypes.removeWhere((f) => f['id'] == fuel['id']);
      }
    });
  }

  // Future<void> _pickDate(Map<String, dynamic> fuelData) async {
  //   final pickedDate = await showDatePicker(
  //     context: context, // Use context from the class, not parameter
  //     initialDate: DateTime.now(),
  //     firstDate: DateTime(2022),
  //     lastDate: DateTime(2100),
  //   );
  //   if (pickedDate != null && mounted) {
  //     setState(() => fuelData['effectiveDate'] = pickedDate);
  //   }
  // }

  Future<void> _saveSelections() async {
    if (_selectedVendor == null) {
      showTopMessage(context, "Please select a vendor", isError: true);
      return;
    }

    if (_selectedFuelTypes.isEmpty) {
      showTopMessage(context, "Please select at least one fuel type",
          isError: true);
      return;
    }

    final payload = _selectedFuelTypes
        .map((f) => {
              'fuelTypeId': f['id'],
              'rate': f['customRate'],
              // 'effectiveDate': f['effectiveDate'] != null
              //     ? DateFormat('yyyy-MM-dd').format(f['effectiveDate'])
              //     : null,
              'active': f['active'] ? 'Y' : 'N'
            })
        .toList();

    try {
      await AssignmentApi().assignFuelTypes(
        _selectedVendor!['id'].toString(),
        payload,
      );
      if (mounted) {
        showTopMessage(context, "Saved successfully");
      }
    } catch (e) {
      if (mounted) {
        showTopMessage(context, "Failed to save: $e", isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const CustomDrawer(),
      appBar: MyAppBar(scaffoldKey: _scaffoldKey, title: "Assignment"),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AssignedList()),
          );
        },
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        tooltip: 'View Assigned Fuel Types',
        child: const Icon(Icons.list),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<Map<String, dynamic>>(
                    value: _selectedVendor,
                    hint: const Text("Select Vendor"),
                    items: _vendors
                        .map((v) => DropdownMenuItem(
                              value: v,
                              child: Text(
                                  "${v['description'] ?? 'Unknown Vendor'}"),
                            ))
                        .toList(),
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 3.w, vertical: 1.5.h),
                    ),
                    onChanged: _onVendorChanged,
                  ),
                  SizedBox(height: 2.h),
                  if (_selectedVendor != null) ...[
                    Text("Select Fuel Types:",
                        style: TextStyle(
                            fontSize: 18.sp, fontWeight: FontWeight.bold)),
                    SizedBox(height: 1.h),
                    Expanded(
                      child: ListView(
                        children: _fuelTypes.map((fuel) {
                          final isSel = _selectedFuelTypes
                              .any((f) => f['id'] == fuel['id']);
                          final sel = _selectedFuelTypes.firstWhere(
                              (f) => f['id'] == fuel['id'],
                              orElse: () => <String, dynamic>{});

                          return Column(
                            children: [
                              CheckboxListTile(
                                title:
                                    Text("${fuel['description'] ?? 'Unknown'}"),
                                subtitle: Text(
                                    "Base Rate: ${(fuel['rate'] as num).toStringAsFixed(2)}"),
                                value: isSel,
                                onChanged: (c) => _onFuelTypeChanged(c, fuel),
                              ),
                              if (isSel && sel.isNotEmpty)
                                Padding(
                                  padding: EdgeInsets.all(1.h),
                                  child: Column(
                                    children: [
                                      TextFormField(
                                        initialValue:
                                            sel['customRate']?.toString() ?? '',
                                        decoration: const InputDecoration(
                                            labelText: "Custom Rate",
                                            border: OutlineInputBorder()),
                                        keyboardType: TextInputType.number,
                                        onChanged: (v) => sel['customRate'] = v,
                                      ),
                                      // SizedBox(height: 1.h),
                                      // InkWell(
                                      //   onTap: () => _pickDate(sel),
                                      //   child: InputDecorator(
                                      //     decoration: const InputDecoration(
                                      //         labelText: "Effective Date",
                                      //         border: OutlineInputBorder(),
                                      //         suffixIcon:
                                      //             Icon(Icons.calendar_today)),
                                      //     child: Text(sel['effectiveDate'] !=
                                      //             null
                                      //         ? DateFormat('yyyy-MM-dd')
                                      //             .format(sel['effectiveDate'])
                                      //         : 'Select date'),
                                      //   ),
                                      // ),
                                      SizedBox(height: 1.h),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text("Active"),
                                          Switch(
                                            value: sel['active'] ?? false,
                                            onChanged: (val) => setState(
                                                () => sel['active'] = val),
                                            activeTrackColor: Colors.green,
                                          ),
                                        ],
                                      ),
                                      const Divider(),
                                    ],
                                  ),
                                ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    ElevatedButton(
                      onPressed:
                          _selectedFuelTypes.isEmpty ? null : _saveSelections,
                      style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          backgroundColor: const Color(0xFF5D5B8D)),
                      child: Text("Save Assignment",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                              color: Colors.white)),
                    )
                  ],
                ],
              ),
            ),
    );
  }
}
