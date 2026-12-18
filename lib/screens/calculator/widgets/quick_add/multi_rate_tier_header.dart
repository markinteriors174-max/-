import 'package:flutter/material.dart';

class MultiRateTierHeader extends StatelessWidget {
  final String currentRoomName;
  final VoidCallback onAdd;
  final VoidCallback onSync;

  const MultiRateTierHeader({
    super.key,
    required this.currentRoomName,
    required this.onAdd,
    required this.onSync,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFD97706).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Icon(Icons.layers_rounded, color: Color(0xFFD97706), size: 16),
        ),
        const SizedBox(width: 5),
        const Text(
          'MULTI-RATE TIERS',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 12,
            letterSpacing: 0.5,
            color: Color(0xFF2C1810),
          ),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF5EE),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.5)),
            ),
            child: Text(
              currentRoomName,
              style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF5D4037)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const Spacer(),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3E2723),
            foregroundColor: const Color(0xFFFFD54F),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: const BorderSide(color: Color(0xFFD4AF37), width: 1),
            ),
            elevation: 1,
          ),
          icon: const Icon(Icons.add, size: 12),
          label: const Text('Add', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          onPressed: onAdd,
        ),
        const SizedBox(width: 4),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF4E342E),
            side: const BorderSide(color: Color(0xFFBCAAA4), width: 1),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
          icon: const Icon(Icons.sync, size: 12),
          label: const Text('Sync', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          onPressed: onSync,
        ),
        const SizedBox(width: 4),
        IconButton(
          icon: const Icon(Icons.close, color: Colors.grey, size: 18),
          onPressed: () => Navigator.pop(context),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }
}
