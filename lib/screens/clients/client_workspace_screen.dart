import 'package:flutter/material.dart';
import '../../models/client_model.dart';
import '../../theme/app_theme.dart';
import 'widgets/quotation_builder.dart';
import '../../services/client_service.dart';

class ClientWorkspaceScreen extends StatefulWidget {
  final Client client;
  final VoidCallback onRefresh;

  const ClientWorkspaceScreen({
    super.key,
    required this.client,
    required this.onRefresh,
  });

  @override
  State<ClientWorkspaceScreen> createState() => _ClientWorkspaceScreenState();
}

class _ClientWorkspaceScreenState extends State<ClientWorkspaceScreen> {
  late Client _currentClient;

  @override
  void initState() {
    super.initState();
    _currentClient = widget.client;
  }

  void _refreshClient() {
    widget.onRefresh();
  }

  @override
  Widget build(BuildContext context) {
    final unitLabel = ClientService.normalizeUnitNumber(_currentClient.unitNumber);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              _currentClient.clientName.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 16),
            ),
            if (unitLabel.isNotEmpty)
              Text(
                unitLabel,
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white70, fontSize: 11),
              ),
          ],
        ),
        centerTitle: true,
        backgroundColor: AppColors.border,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: ClientCardWidget(
          client: _currentClient,
          onRefresh: _refreshClient,
          isSelected: true,
        ),
      ),
    );
  }
}
