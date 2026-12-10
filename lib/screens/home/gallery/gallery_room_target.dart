import '../../../models/client_model.dart';
import 'gallery_room_design_line.dart';

class GalleryRoomTarget {
  final Client? client;
  final String roomName;
  final double width;
  final double length;
  final String unitLabel;
  final double rate;
  final double amount;
  final int? itemIndex;
  final List<GalleryRoomDesignLine> designs;

  const GalleryRoomTarget({
    this.client,
    required this.roomName,
    required this.width,
    required this.length,
    required this.unitLabel,
    this.rate = 0,
    required this.amount,
    this.itemIndex,
    this.designs = const [],
  });
}
