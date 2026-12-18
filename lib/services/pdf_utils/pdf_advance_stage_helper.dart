class PdfAdvanceStageData {
  final double auto55Amt;
  final double effectiveAdvanceAmt;
  final bool isCustomAdvance;
  final String advancePercentLabel;
  final String installPercentLabel;
  final String finalPercentLabel;
  final double installationStageAmt;
  final double finalStageAmt;
  final bool isAdvancePaid;
  final bool isInstallationPaid;
  final bool isFinalPaid;
  final double advanceUpiAmt;
  final double installUpiAmt;
  final double finalUpiAmt;
  final bool showAdvanceQr;
  final bool showInstallQr;
  final bool showFinalQr;
  final bool showAdvanceStage;
  final bool showInstallStage;
  final bool showFinalStage;

  bool get showAnyStage => showAdvanceStage || showInstallStage || showFinalStage;

  const PdfAdvanceStageData({
    required this.auto55Amt,
    required this.effectiveAdvanceAmt,
    required this.isCustomAdvance,
    required this.advancePercentLabel,
    this.installPercentLabel = '30',
    this.finalPercentLabel = '15',
    required this.installationStageAmt,
    required this.finalStageAmt,
    required this.isAdvancePaid,
    required this.isInstallationPaid,
    required this.isFinalPaid,
    required this.advanceUpiAmt,
    required this.installUpiAmt,
    required this.finalUpiAmt,
    required this.showAdvanceQr,
    required this.showInstallQr,
    required this.showFinalQr,
    this.showAdvanceStage = true,
    this.showInstallStage = true,
    this.showFinalStage = true,
  });

  factory PdfAdvanceStageData.compute({
    required double grandTotal,
    required double totalPaidAmount,
    required double remainingTotal,
    double? customAdvanceAmount,
    double? customInstallAmount,
    bool showAdvanceStage = true,
    bool showInstallStage = true,
    bool showFinalStage = true,
  }) {
    final safeGrand = (grandTotal.isFinite && grandTotal > 0) ? grandTotal : 0.0;
    final auto55 = double.parse((safeGrand * 0.55).toStringAsFixed(2));
    final hasCustom = customAdvanceAmount != null && customAdvanceAmount.isFinite && customAdvanceAmount >= 0;
    final advAmt = hasCustom ? double.parse(customAdvanceAmount.clamp(0.0, safeGrand).toStringAsFixed(2)) : auto55;
    final remAfterAdv = (safeGrand - advAmt) > 0 ? (safeGrand - advAmt) : 0.0;
    final hasCustomInst = customInstallAmount != null && customInstallAmount.isFinite && customInstallAmount >= 0;
    final installAmt = hasCustomInst
        ? double.parse(customInstallAmount.clamp(0.0, remAfterAdv).toStringAsFixed(2))
        : (hasCustom
            ? double.parse((remAfterAdv * (30.0 / 45.0)).toStringAsFixed(2))
            : double.parse((safeGrand * 0.30).toStringAsFixed(2)));
    final finalAmt = double.parse(((safeGrand - advAmt - installAmt) > 0 ? (safeGrand - advAmt - installAmt) : 0.0).toStringAsFixed(2));
    final pct = safeGrand > 0 ? ((advAmt / safeGrand) * 100).clamp(0, 100).toStringAsFixed(0) : '55';
    final instPct = safeGrand > 0 ? ((installAmt / safeGrand) * 100).clamp(0, 100).toStringAsFixed(0) : '30';
    final finPct = safeGrand > 0 ? ((finalAmt / safeGrand) * 100).clamp(0, 100).toStringAsFixed(0) : '15';

    final advPaid = grandTotal > 0 && totalPaidAmount > 0 && totalPaidAmount >= advAmt - 0.01 && advAmt > 0;
    final instPaid = advPaid && totalPaidAmount >= (advAmt + installAmt - 0.01) && installAmt > 0;
    final finPaid = grandTotal > 0 && totalPaidAmount > 0 && remainingTotal <= 0.01;

    final advDue = advPaid ? 0.0 : ((advAmt - totalPaidAmount) > 0 ? (advAmt - totalPaidAmount) : 0.0);
    final advPayable = advDue > 0 ? advDue : advAmt;
    final advUpi = advPayable > remainingTotal ? remainingTotal : advPayable;

    final paidTowardsInstall = (totalPaidAmount - advAmt) > 0 ? (totalPaidAmount - advAmt) : 0.0;
    final instDue = instPaid ? 0.0 : ((installAmt - paidTowardsInstall) > 0 ? (installAmt - paidTowardsInstall) : 0.0);
    final instPayable = instDue > 0 ? instDue : installAmt;
    final instUpi = instPayable > remainingTotal ? remainingTotal : instPayable;

    final finPayable = remainingTotal > 0 ? remainingTotal : finalAmt;
    return PdfAdvanceStageData(
      auto55Amt: auto55,
      effectiveAdvanceAmt: advAmt,
      isCustomAdvance: hasCustom,
      advancePercentLabel: hasCustom ? '$pct%' : '55%',
      installPercentLabel: '$instPct%',
      finalPercentLabel: '$finPct%',
      installationStageAmt: installAmt,
      finalStageAmt: finalAmt,
      isAdvancePaid: advPaid,
      isInstallationPaid: instPaid,
      isFinalPaid: finPaid,
      advanceUpiAmt: advUpi,
      installUpiAmt: instUpi,
      finalUpiAmt: finPayable,
      showAdvanceQr: !advPaid && remainingTotal > 0.01,
      showInstallQr: advPaid && !instPaid && remainingTotal > 0.01,
      showFinalQr: advPaid && instPaid && !finPaid && remainingTotal > 0.01,
      showAdvanceStage: showAdvanceStage,
      showInstallStage: showInstallStage,
      showFinalStage: showFinalStage,
    );
  }
}
