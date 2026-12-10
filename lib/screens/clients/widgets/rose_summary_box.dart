import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../widgets/site_rose_summary_box.dart';

class RoseSummaryBox extends StatelessWidget {
  final Client client;
  final VoidCallback onUpdated;

  const RoseSummaryBox({super.key, required this.client, required this.onUpdated});

  @override
  Widget build(BuildContext context) {
    return SiteRoseSummaryBox(client: client, onUpdated: onUpdated);
  }
}
