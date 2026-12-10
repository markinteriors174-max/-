import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../helpers/client_site_photos_service.dart';
import 'client_site_photos_viewer.dart';

class ClientPhotosBadge extends StatefulWidget {
  final Client client;
  const ClientPhotosBadge({super.key, required this.client});

  @override
  State<ClientPhotosBadge> createState() => _ClientPhotosBadgeState();
}

class _ClientPhotosBadgeState extends State<ClientPhotosBadge> {
  int _count = 0;

  @override
  void initState() {
    super.initState();
    ClientSitePhotosService.revision.addListener(_onRevision);
    _loadCount();
  }

  @override
  void didUpdateWidget(ClientPhotosBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.client.unitNumber != widget.client.unitNumber) _loadCount();
  }

  @override
  void dispose() {
    ClientSitePhotosService.revision.removeListener(_onRevision);
    super.dispose();
  }

  void _onRevision() => _loadCount();

  Future<void> _loadCount() async {
    final local = await ClientSitePhotosService.loadAttachedCount(widget.client);
    if (mounted && local != _count) setState(() => _count = local);
    final synced = await ClientSitePhotosService.hydrateFromCloudIfNeeded(widget.client);
    if (mounted && synced != _count) setState(() => _count = synced);
  }

  @override
  Widget build(BuildContext context) {
    final hasPhotos = _count > 0;
    final label = hasPhotos ? 'Photos ($_count)' : 'Photos';
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => ClientSitePhotosViewer(client: widget.client)));
        _loadCount();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: hasPhotos ? const Color(0xFFE0F2FE) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: hasPhotos ? const Color(0xFF0284C7) : AppColors.border.withValues(alpha: 0.25)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.photo_library_outlined, size: 13, color: hasPhotos ? const Color(0xFF0369A1) : AppColors.border),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: hasPhotos ? const Color(0xFF0369A1) : AppColors.border),
            ),
          ),
        ]),
      ),
    );
  }
}
