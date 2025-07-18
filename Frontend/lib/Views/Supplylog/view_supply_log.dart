import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../Api/supplylog.dart';
import '../../Widget/Bar/appbar.dart';
import '../../Widget/Drawer/custom_drawer.dart';
import 'YourSupplyLogsListWidget.dart';

class ViewSupplyLog extends StatefulWidget {
  const ViewSupplyLog({super.key});

  @override
  State<ViewSupplyLog> createState() => _ViewSupplyLogState();
}

class _ViewSupplyLogState extends State<ViewSupplyLog> {
  final SupplylogApi _supplylogApi = SupplylogApi();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<Map<String, dynamic>> _supplyLogs = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadSupplyLogs();
  }

  Future<void> _loadSupplyLogs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final logs = await _supplylogApi.fetchSupplyLog();
      setState(() {
        _supplyLogs = logs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load supply logs: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  // ignore: unused_element
  Future<void> _refreshSupplyLogs() async {
    await _loadSupplyLogs();
  }

  void _showImageDialog(String imageUrl, String title) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                CachedNetworkImage(
                  imageUrl: imageUrl,
                  placeholder: (context, url) =>
                      const CircularProgressIndicator(),
                  errorWidget: (context, url, error) => const Icon(
                    Icons.error,
                    size: 50,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSupplyLogDetails(Map<String, dynamic> supplyLog) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Supply Log Details',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 16),

                    // Details Cards
                    _buildDetailCard('Date & Time', [
                      _buildDetailRow('Date', supplyLog['date'] ?? 'N/A'),
                      _buildDetailRow('Time', supplyLog['time'] ?? 'N/A'),
                    ]),

                    const SizedBox(height: 16),

                    _buildDetailCard('Vehicle Information', [
                      _buildDetailRow('Vehicle Number',
                          supplyLog['invoicenumber'] ?? 'N/A'),
                      _buildDetailRow('Vehicle Weight',
                          '${supplyLog['vehicleweight'] ?? 'N/A'} kg'),
                      _buildDetailRow(
                          'Vendor ID', supplyLog['vendor_id'] ?? 'N/A'),
                    ]),

                    const SizedBox(height: 16),

                    // Images Section
                    _buildDetailCard('Images', [
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildImagePreview(
                              'Vehicle Photo',
                              supplyLog['vehiclephoto'] ?? '',
                              Icons.local_shipping,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildImagePreview(
                              'Weight Slip',
                              supplyLog['weightslip'] ?? '',
                              Icons.receipt,
                            ),
                          ),
                        ],
                      ),
                    ]),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailCard(String title, List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview(
      String title, String imageUrl, IconData fallbackIcon) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            if (imageUrl.isNotEmpty) {
              _showImageDialog(imageUrl, title);
            }
          },
          child: Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: imageUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      errorWidget: (context, url, error) => Icon(
                        fallbackIcon,
                        size: 40,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : Icon(
                    fallbackIcon,
                    size: 40,
                    color: Colors.grey,
                  ),
          ),
        ),
      ],
    );
  }

  // ignore: unused_element
  Widget _buildSupplyLogCard(Map<String, dynamic> supplyLog) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showSupplyLogDetails(supplyLog),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Vehicle: ${supplyLog['invoicenumber'] ?? 'N/A'}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${supplyLog['vehicleweight'] ?? 'N/A'} kg',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today,
                      size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    supplyLog['date'] ?? 'N/A',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.access_time,
                      size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    supplyLog['time'] ?? 'N/A',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.business, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    'Vendor ID: ${supplyLog['vendor_id']?.toString() ?? 'N/A'}',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        key: _scaffoldKey,
        drawer: CustomDrawer(),
        appBar: MyAppBar(
          scaffoldKey: _scaffoldKey,
          title: "Supply Logs",
        ),
        body: _buildBody());
  }

  Widget _buildBody() {
    if (_isLoading) {
      if (_errorMessage.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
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
              SizedBox(height: 2.h),
              Text(
                _errorMessage,
                style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        );
      } else {
        // ⏳ Loading state
        return const Center(
          child: CircularProgressIndicator(),
        );
      }
    } else {
      if (_supplyLogs.isEmpty) {
        // 📭 Empty state
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 64,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'No supply logs found',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add your first supply log to get started',
                style: TextStyle(
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        );
      } else {
        // ✅ Data loaded state
        return YourSupplyLogsListWidget(supplyLogs: _supplyLogs);
      }
    }
  }
}
