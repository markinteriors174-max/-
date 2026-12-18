import 'package:flutter/material.dart';
import '../../../../models/rate_tier.dart';
import '../../../../services/brand_service.dart';
import '../../brands/ceiling_board_brands.dart';
import '../../brands/channel_brands.dart';
import '../../brands/brand_selector_helper.dart';
import '../../brands/custom_brand_menu_helper.dart';
import '../../calculator_controller.dart';

class MultiRateTierDropdowns extends StatelessWidget {
  final RateTier tier;
  final CalculatorController ctrl;
  final VoidCallback onStateChanged;

  const MultiRateTierDropdowns({
    super.key,
    required this.tier,
    required this.ctrl,
    required this.onStateChanged,
  });

  @override
  Widget build(BuildContext context) {
    final availableChannels = <String>{...ChannelBrands.getChannelsForCeiling(ctrl.selectedCeilingType), ...BrandService.instance.customChannelBrands, if (tier.channel.isNotEmpty) tier.channel}.toList();
    final availableBoards = <String>{...CeilingBoardBrands.getBrandsForCeiling(ctrl.selectedCeilingType), ...BrandService.instance.customBoardBrands, if (tier.board.isNotEmpty) tier.board}.toList();

    String currentChannel = tier.channel;
    if (!availableChannels.contains(currentChannel) && currentChannel != 'More' && currentChannel != 'Other' && availableChannels.isNotEmpty) {
      currentChannel = availableChannels.first;
    }
    String currentBoard = tier.board;
    if (!availableBoards.contains(currentBoard) && currentBoard != 'More' && currentBoard != 'Other' && availableBoards.isNotEmpty) {
      currentBoard = availableBoards.first;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Channel', style: TextStyle(color: Color(0xFF64748B), fontSize: 9.5, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        DropdownButtonHideUnderline(
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFCBD5E1))),
            child: DropdownButton<String>(
              value: currentChannel,
              isExpanded: true,
              dropdownColor: Colors.white,
              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 9.5, fontWeight: FontWeight.bold),
              items: [
                ...availableChannels.map((c) => DropdownMenuItem(value: c, child: Text(c, maxLines: 1, overflow: TextOverflow.ellipsis))),
                if (CustomBrandMenuHelper.isWebOrDesktop)
                  const DropdownMenuItem(value: CustomBrandMenuHelper.addSentinel, child: Text('+ Add Brand', style: TextStyle(color: Color(0xFFB45309), fontWeight: FontWeight.w900))),
              ],
              onChanged: (newChannel) async {
                if (newChannel == CustomBrandMenuHelper.addSentinel) {
                  final added = await CustomBrandMenuHelper.promptAndSaveCustomBrand(context, isChannel: true);
                  if (added != null) { tier.channel = added; ctrl.updateTierDetails(tier.id, tier.channel, tier.board); onStateChanged(); }
                  return;
                }
                if (newChannel != null) {
                  if (newChannel == 'More' || newChannel == 'Other') {
                    final selected = await BrandSelectorHelper.showBrandPicker(context, title: 'Select Channel Brand (${tier.name})', brands: availableChannels, currentBrand: tier.channel, isChannel: true);
                    if (selected != null && selected.isNotEmpty) { tier.channel = selected; ctrl.updateTierDetails(tier.id, tier.channel, tier.board); onStateChanged(); }
                  } else {
                    tier.channel = newChannel;
                    ctrl.updateTierDetails(tier.id, tier.channel, tier.board);
                    onStateChanged();
                  }
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text('Board', style: TextStyle(color: Color(0xFF64748B), fontSize: 9.5, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        DropdownButtonHideUnderline(
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFCBD5E1))),
            child: DropdownButton<String>(
              value: currentBoard,
              isExpanded: true,
              dropdownColor: Colors.white,
              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 9.5, fontWeight: FontWeight.bold),
              items: [
                ...availableBoards.map((b) => DropdownMenuItem(value: b, child: Text(b, maxLines: 1, overflow: TextOverflow.ellipsis))),
                if (CustomBrandMenuHelper.isWebOrDesktop)
                  const DropdownMenuItem(value: CustomBrandMenuHelper.addSentinel, child: Text('+ Add Brand', style: TextStyle(color: Color(0xFFB45309), fontWeight: FontWeight.w900))),
              ],
              onChanged: (newBoard) async {
                if (newBoard == CustomBrandMenuHelper.addSentinel) {
                  final added = await CustomBrandMenuHelper.promptAndSaveCustomBrand(context, isChannel: false);
                  if (added != null) { tier.board = added; ctrl.updateTierDetails(tier.id, tier.channel, tier.board); onStateChanged(); }
                  return;
                }
                if (newBoard != null) {
                  if (newBoard == 'More' || newBoard == 'Other') {
                    final selected = await BrandSelectorHelper.showBrandPicker(context, title: 'Select Board Brand (${tier.name})', brands: availableBoards, currentBrand: tier.board, isChannel: false);
                    if (selected != null && selected.isNotEmpty) { tier.board = selected; ctrl.updateTierDetails(tier.id, tier.channel, tier.board); onStateChanged(); }
                  } else {
                    tier.board = newBoard;
                    ctrl.updateTierDetails(tier.id, tier.channel, tier.board);
                    onStateChanged();
                  }
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
