import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_boot_helper.dart';
import 'offline_firestore_guard.dart';
import 'safe_preferences.dart';

class CompanyBankDetails {
  final String bankName, accountName, accountNumber, ifsc, upiId;
  const CompanyBankDetails({
    required this.bankName,
    required this.accountName,
    required this.accountNumber,
    required this.ifsc,
    required this.upiId,
  });
}

class CompanyBankSettingsService {
  static const String collection = 'app_settings';
  static const String docId = 'company_bank_details';

  static const String defaultBankName = 'Airtel Payments Bank';
  static const String defaultAccountName = 'Madhusudhan as';
  static const String defaultAccountNumber = 'A/c no. 9383406185';
  static const String defaultIfsc = 'IFSC: AIRP0000001';
  static const String defaultUpiId = 'asmadhu298@okaxis';

  static String _pick(dynamic val, String fallback) {
    final s = (val ?? '').toString().trim();
    return s.isNotEmpty ? s : fallback;
  }

  static Future<CompanyBankDetails> loadAndSync() async {
    final prefs = await SafePreferences.getInstance();
    var bankName = _pick(prefs?.getString('bank_name'), defaultBankName);
    var accountName = _pick(prefs?.getString('bank_account_name'), defaultAccountName);
    var accountNumber = _pick(prefs?.getString('bank_account_number'), defaultAccountNumber);
    var ifsc = _pick(prefs?.getString('bank_ifsc'), defaultIfsc);
    var upiId = _pick(prefs?.getString('bank_upi_id'), defaultUpiId);

    if (Firebase.apps.isNotEmpty && OfflineFirestoreGuard.isOnline) {
      try {
        final doc = await FirebaseFirestore.instance.collection(collection).doc(docId).get().timeout(const Duration(seconds: 4));
        if (doc.exists && doc.data() != null) {
          final d = doc.data()!;
          bankName = _pick(d['bankName'], bankName);
          accountName = _pick(d['accountName'], accountName);
          accountNumber = _pick(d['accountNumber'], accountNumber);
          ifsc = _pick(d['ifsc'], ifsc);
          upiId = _pick(d['upiId'], upiId);
        } else {
          await _pushCloud(bankName, accountName, accountNumber, ifsc, upiId);
        }
        OfflineFirestoreGuard.recordSuccess();
      } catch (e) {
        OfflineFirestoreGuard.recordError('BankSettings.load', e);
      }
    }
    await _saveLocal(bankName, accountName, accountNumber, ifsc, upiId);
    return CompanyBankDetails(bankName: bankName, accountName: accountName, accountNumber: accountNumber, ifsc: ifsc, upiId: upiId);
  }

  static Future<void> save({required String bankName, required String accountName, required String accountNumber, required String ifsc, required String upiId}) async {
    final b = _pick(bankName, defaultBankName);
    final a = _pick(accountName, defaultAccountName);
    final n = _pick(accountNumber, defaultAccountNumber);
    final i = _pick(ifsc, defaultIfsc);
    final u = _pick(upiId, defaultUpiId);
    await _saveLocal(b, a, n, i, u);
    await _pushCloud(b, a, n, i, u);
  }

  static Future<void> _saveLocal(String b, String a, String n, String i, String u) async {
    final prefs = await SafePreferences.getInstance();
    await prefs?.setString('bank_name', b);
    await prefs?.setString('bank_account_name', a);
    await prefs?.setString('bank_account_number', n);
    await prefs?.setString('bank_ifsc', i);
    await prefs?.setString('bank_upi_id', u);
  }

  static Future<void> _pushCloud(String b, String a, String n, String i, String u) async {
    if (Firebase.apps.isEmpty || !OfflineFirestoreGuard.isOnline) return;
    try {
      await FirebaseBootHelper.ensureAuthSession();
      await FirebaseFirestore.instance.collection(collection).doc(docId).set({
        'bankName': b,
        'accountName': a,
        'accountNumber': n,
        'ifsc': i,
        'upiId': u,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)).timeout(const Duration(seconds: 5));
      OfflineFirestoreGuard.recordSuccess();
    } catch (e) {
      OfflineFirestoreGuard.recordError('BankSettings.save', e);
    }
  }
}
