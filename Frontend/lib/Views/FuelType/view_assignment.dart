import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mse_02/Widget/Drawer/custom_drawer.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../Api/assignment.dart';
import '../../Api/vendor.dart';
import '../../Widget/Bar/appbar.dart';

class AssignedList extends StatefulWidget {
  const AssignedList({Key? key}) : super(key: key);
  @override
  _AssignedListState createState() => _AssignedListState();
}

class _AssignedListState extends State<AssignedList> {
  List<Map<String, dynamic>> _vendors = [];
  Map<String, dynamic>? _selectedVendor;
  List<Map<String, dynamic>> _assigned = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadVendors();
  }

  Future<void> _loadVendors() async {
    setState(() => _loading = true);
    _vendors = await VendorApiService().fetchVendors();
    setState(() => _loading = false);
  }

  Future<void> _fetchAssigned() async {
    if (_selectedVendor == null) return;
    setState(() => _loading = true);
    _assigned = await AssignmentApi()
        .fetchAssignedFuelTypes(_selectedVendor!['id'].toString());
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      drawer: CustomDrawer(),
      appBar: MyAppBar(
          scaffoldKey: GlobalKey<ScaffoldState>(),
          title: "Assigned Fuel Types"),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                children: [
                  DropdownButtonFormField(
                    value: _selectedVendor,
                    hint: const Text("Select Vendor"),
                    items: _vendors
                        .map((v) => DropdownMenuItem(
                            value: v, child: Text("${v['description']}")))
                        .toList(),
                    onChanged: (v) {
                      setState(() => _selectedVendor = v);
                      _fetchAssigned();
                    },
                    decoration:
                        const InputDecoration(border: OutlineInputBorder()),
                  ),
                  SizedBox(height: 2.h),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _assigned.length,
                      itemBuilder: (_, i) {
                        final f = _assigned[i];
                        return Card(
                          child: ListTile(
                            title: Text("${f['fueltype_description']}"),
                            subtitle: Text(
                                "Rate: ${f['rate']}, Date: ${DateFormat('yyyy-MM-dd').format(DateTime.parse(f['effective_date']))}, Active: ${f['active']}"),
                          ),
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
    );
  }
}
