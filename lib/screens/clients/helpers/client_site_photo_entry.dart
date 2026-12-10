import '../../../utils/calculator_utils.dart';
import '../../home/gallery/gallery_room_design_line.dart';

class ClientSitePhotoEntry {
  final String entryId;
  final String photoId;
  final String originGalleryPhotoId;
  final String source;
  final String roomName;
  final double width;
  final double length;
  final String unitLabel;
  final double rate;
  final double amount;
  final String boardName;
  final String clientName;
  final String attachedAt;
  final bool isSiteProgress;
  final List<GalleryRoomDesignLine> designs;

  const ClientSitePhotoEntry({
    this.entryId = '',
    required this.photoId,
    this.originGalleryPhotoId = '',
    required this.source,
    required this.roomName,
    this.width = 0,
    this.length = 0,
    this.unitLabel = 'm',
    this.rate = 0,
    this.amount = 0,
    this.boardName = '',
    this.clientName = '',
    this.attachedAt = '',
    this.isSiteProgress = false,
    this.designs = const [],
  });

  factory ClientSitePhotoEntry.fromMap(Map<String, dynamic> map, {String fallbackClient = ''}) {
    final rawDesigns = map['designs'];
    final parsedDesigns = rawDesigns is List
        ? rawDesigns.whereType<Map>().map((d) => GalleryRoomDesignLine.fromMap(Map<String, dynamic>.from(d))).toList()
        : const <GalleryRoomDesignLine>[];
    return ClientSitePhotoEntry(
      entryId: (map['entryId'] ?? map['_docId'] ?? '').toString(),
      photoId: (map['photoId'] ?? map['id'] ?? '').toString(),
      originGalleryPhotoId: (map['originGalleryPhotoId'] ?? '').toString(),
      source: (map['source'] ?? map['url'] ?? '').toString(),
      roomName: (map['roomName'] ?? 'Site Room').toString(),
      width: (map['width'] as num?)?.toDouble() ?? 0,
      length: (map['length'] as num?)?.toDouble() ?? 0,
      unitLabel: (map['unit'] ?? map['unitLabel'] ?? 'm').toString(),
      rate: (map['rate'] as num?)?.toDouble() ?? 0,
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      boardName: (map['boardName'] ?? '').toString(),
      clientName: (map['clientName'] ?? fallbackClient).toString(),
      attachedAt: (map['attachedAt'] ?? '').toString(),
      designs: parsedDesigns,
    );
  }

  String get uniqueKey => entryId.isNotEmpty
      ? entryId
      : '${photoId.isNotEmpty ? photoId : source}|$roomName|$attachedAt';

  String get dimensionsText {
    if (width <= 0 || length <= 0) return '';
    final isFt = unitLabel.toLowerCase().contains('ft');
    final u = isFt ? 'ft' : 'm';
    final area = width * length;
    final m2 = isFt ? area * 0.092903 : area;
    final sqft = isFt ? area : area * 10.7639104;
    return 'W: ${width.toStringAsFixed(2)}$u × L: ${length.toStringAsFixed(2)}$u • ${m2.toStringAsFixed(2)} m² (${sqft.toStringAsFixed(1)} sq.ft)';
  }

  String get rateText {
    if (rate <= 0) return '';
    final r = rate % 1 == 0 ? rate.toStringAsFixed(0) : rate.toStringAsFixed(2);
    return 'Rate: ₹$r';
  }

  String get priceText => amount > 0 ? 'Total: ₹${CalculatorUtils.formatIndianCurrency(amount)}' : '';
}
