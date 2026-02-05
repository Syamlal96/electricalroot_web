import 'package:flutter/foundation.dart';
import '../data/models/company_profile_model.dart';
import '../services/storage_service.dart';

class CompanyProvider with ChangeNotifier {
  CompanyProfileModel _profile = CompanyProfileModel.defaultProfile();

  CompanyProfileModel get profile => _profile;

  CompanyProvider() {
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    _profile = await StorageService.loadCompanyProfile();
    notifyListeners();
  }

  Future<void> updateProfile(CompanyProfileModel newProfile) async {
    _profile = newProfile;
    await StorageService.saveCompanyProfile(_profile);
    notifyListeners();
  }
}
