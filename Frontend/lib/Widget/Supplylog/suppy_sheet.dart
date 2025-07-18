import 'package:flutter/material.dart';
import 'package:mse_02/Widget/Supplylog/date_fields.dart';
import 'package:mse_02/Widget/Supplylog/time_fields.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../Bar/appbar.dart';
import '../Drawer/custom_drawer.dart';

class SupplySheet extends StatelessWidget {
  final String screenTitle;
  final List<String> items;
  final VoidCallback onSave;
  final VoidCallback onEdit;

  SupplySheet({
    super.key,
    required this.screenTitle,
    required this.items,
    required this.onSave,
    required this.onEdit,
  });

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomDrawer(),
      appBar: MyAppBar(
        scaffoldKey: _scaffoldKey,
        title: screenTitle,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Image.asset(
                  'assets/logo/whatsapp-logo.png',
                  height: 4.h,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Get Help',
                  style: TextStyle(
                    color: Colors.redAccent.shade400,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            Text(
              "Location",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
            ),
            Container(
              height: 6.h,
              padding: EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Color(0xffE7E7F2),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.centerLeft,
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                decoration: InputDecoration.collapsed(
                  hintText: 'Select User Location',
                ),
                value: 'Cotton Web',
                items: ['Cotton Web', 'Mill A', 'Mill B'].map((location) {
                  return DropdownMenuItem(
                    value: location,
                    child: Text(location),
                  );
                }).toList(),
                onChanged: (value) {},
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              "Vendor",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
            ),
            Container(
              height: 6.h,
              padding: EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Color(0xffE7E7F2),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.centerLeft,
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                decoration: InputDecoration.collapsed(
                  hintText: 'Select Vendor',
                ),
                value: 'Pakistan Logistics Services',
                items: [
                  'Pakistan Logistics Services',
                  'Movex Cargo Service',
                  'Quick Logistic Service',
                  'BlueEx Logistic Services',
                  "AMX Cargo"
                ].map((location) {
                  return DropdownMenuItem(
                    value: location,
                    child: Text(location),
                  );
                }).toList(),
                onChanged: (value) {},
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              "Date",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
            ),
            DateField(
              icon: Icons.calendar_today,
              size: 24,
              labelText: 'Select Date',
              controller: _dateController,
            ),
            SizedBox(height: 1.h),
            Text(
              "Time",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
              ),
            ),
            TimeField(
              icon: Icons.access_time,
              size: 24,
              labelText: 'Select Time',
              controller: _timeController,
            ),
            SizedBox(height: 1.h),
            Container(
              padding: EdgeInsets.all(8.sp),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.h),
                color: Colors.blue.shade100,
              ),
              width: double.infinity,
              height: 6.h,
              child: Center(
                child: Text(
                  'Supply Log Sheet',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 16.sp,
                  ),
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Column(
              children: List.generate(items.length, (index) {
                final item = items[index];
                return Column(
                  children: [
                    ListTile(
                      title: Text(item),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: onEdit,
                      ),
                    ),
                    const Divider(),
                  ],
                );
              }),
            ),
            SizedBox(height: 2.h),
            ElevatedButton(
              onPressed: onSave,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: const Color(0xFF5D5B8D),
                foregroundColor: Colors.white,
              ),
              child: Text(
                "Save",
                style: TextStyle(fontSize: 16.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
