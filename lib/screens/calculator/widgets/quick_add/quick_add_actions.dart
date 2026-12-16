import '../../calculator_controller.dart';

class QuickAddActions {
  static void toggleCentral(CalculatorController ctrl, bool val) {
    ctrl.hasCentralDesign = val;
    ctrl.isCenterCeilingOn = val;
    if (!val) {
      ctrl.centralLengthController.clear();
      ctrl.centralWidthController.clear();
      ctrl.centralQuantityController.text = '1';
      ctrl.centralAreaController.clear();
      ctrl.centralRateController.clear();
    } else {
      if (ctrl.centralLengthController.text.trim().isEmpty &&
          ctrl.centralWidthController.text.trim().isEmpty) {
        ctrl.centralUnit = ctrl.unit.isNotEmpty ? ctrl.unit : 'Meter';
        ctrl.customCenterUnit = ctrl.centralUnit;
      }
      if (ctrl.centralRateController.text.trim().isEmpty && ctrl.rateController.text.trim().isNotEmpty) {
        ctrl.centralRateController.text = ctrl.rateController.text.trim();
      }
    }
    ctrl.updateLivePreview();
    ctrl.triggerAutoSave();
    ctrl.notifyUI();
  }

  static void toggleCove(CalculatorController ctrl, bool val) {
    ctrl.hasCove = val;
    ctrl.isCoveCeilingOn = val;
    ctrl.isDesignCeilingOn = val;
    if (!val) {
      ctrl.coveLengthController.clear();
      ctrl.coveWidthController.clear();
      ctrl.coveQuantityController.text = '1';
      ctrl.coveRftController.clear();
      ctrl.coveRateController.clear();
      ctrl.isCoveRateCustomized = false;
      ctrl.coveCurveSqft = 0.0;
    } else {
      if (ctrl.coveLengthController.text.trim().isEmpty && ctrl.coveLength2Controller.text.trim().isEmpty) {
        ctrl.coveUnit = ctrl.unit.isNotEmpty ? ctrl.unit : 'Meter';
      }
      if (ctrl.coveRateController.text.trim().isEmpty && ctrl.rateController.text.trim().isNotEmpty) {
        ctrl.coveRateController.text = ctrl.rateController.text.trim();
      }
    }
    ctrl.updateLivePreview();
    ctrl.triggerAutoSave();
    ctrl.notifyUI();
  }

  static void toggleCeilingDesign(CalculatorController ctrl, bool val) {
    ctrl.isCeilingDesign = val;
    ctrl.isPlainCeilingOn = val;

    if (!val) {
      ctrl.lengthController.clear();
      ctrl.widthController.clear();
      ctrl.quantityController.text = '1';
    }

    ctrl.updateLivePreview();
    ctrl.triggerAutoSave();
    ctrl.notifyUI();
  }

  static void toggleCurtainBox(CalculatorController ctrl, bool val) {
    ctrl.hasCurtainBox = val;
    ctrl.isCurtainBoxOn = val;

    if (!val) {
      ctrl.curtainBoxLengthController.clear();
      ctrl.curtainBoxWidthController.clear();
      ctrl.curtainBoxQuantityController.text = '1';
      ctrl.curtainBoxAreaController.clear();
      ctrl.curtainBoxHasCoveLip = false;
      ctrl.curtainBoxLipWidthController.clear();
      ctrl.extraCurtainBoxRows.clear();
    } else {
      ctrl.curtainBoxUnit = ctrl.unit.isNotEmpty ? ctrl.unit : 'Meter';
      if (ctrl.curtainBoxRateController.text.trim().isEmpty && ctrl.rateController.text.trim().isNotEmpty) {
        ctrl.curtainBoxRateController.text = ctrl.rateController.text.trim();
      }
    }
    ctrl.updateLivePreview();
    ctrl.triggerAutoSave();
    ctrl.notifyUI();
  }
}
