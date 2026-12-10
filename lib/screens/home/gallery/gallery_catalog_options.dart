import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/brand_service.dart';
import '../../../services/safe_preferences.dart';
import '../../calculator/brands/ceiling_board_brands.dart';
import '../../calculator/helpers/room_selector_helper.dart';

class GalleryCatalogOptions {
  static const String _customRoomsKey = 'pcm_gallery_custom_rooms_v1';
  static List<String> _customRooms = [];

  /// Reuses the app's existing 150+ room names plus user-added rooms.
  static List<String> get roomNames => <String>{
        ..._customRooms,
        ...RoomSelectorHelper.masterRoomOptions,
      }.toList();

  /// Links directly to existing CeilingBoardBrands & BrandService custom board brands.
  static List<String> get boardNames => <String>{
        ...CeilingBoardBrands.brands,
        ...BrandService.instance.boardBrands,
      }.toList();

  static String categoryForRoom(String roomName) =>
      RoomSelectorHelper.getCategory(roomName);

  static Future<void> loadCustomRooms() async {
    try {
      final prefs = await SafePreferences.getInstance();
      final raw = prefs?.getString(_customRoomsKey);
      if (raw == null || raw.isEmpty) return;
      _customRooms = List<String>.from(jsonDecode(raw) as List);
    } catch (_) {}
  }

  static Future<String?> addCustomRoom(String rawName) async {
    final clean = rawName.trim();
    if (clean.isEmpty) return null;
    if (!roomNames.any((r) => r.toLowerCase() == clean.toLowerCase())) {
      _customRooms = [clean, ..._customRooms];
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_customRoomsKey, jsonEncode(_customRooms));
      } catch (_) {}
    }
    return roomNames.firstWhere((r) => r.toLowerCase() == clean.toLowerCase(), orElse: () => clean);
  }
}
