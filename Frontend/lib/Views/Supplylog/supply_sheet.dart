import 'package:flutter/material.dart';

import '../../Widget/Supplylog/suppy_sheet.dart';

class SupplySheets extends StatelessWidget {
  const SupplySheets({super.key});

  @override
  Widget build(BuildContext context) {
    final Map<String, bool> items = {
      "Pakistan Logistics Services": true,
      "Movex Cargo Service": true,
      "Quick Logistic Service": true,
      "BlueEx Logistic Services": true,
      "AMX Cargo": true,
    };
    return SupplySheet(
      screenTitle: "Supply Log Sheet",
      onSave: () {
        // Save user role logic
      },
      items: items.keys.toList(),
      onEdit: () {},
    );
  }
}
