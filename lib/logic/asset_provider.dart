import 'package:flutter/foundation.dart';
import '../data/models/asset_model.dart';
import '../services/storage_service.dart';

class AssetProvider with ChangeNotifier {
  List<AssetModel> _assets = [];

  AssetProvider() {
    _loadAssets();
  }

  Future<void> _loadAssets() async {
    _assets = await StorageService.loadAssets();
    notifyListeners();
  }

  Future<void> _saveAssets() async {
    await StorageService.saveAssets(_assets);
  }

  List<AssetModel> get assets => _assets;

  double get totalAssetValue => _assets.fold(0.0, (sum, item) => sum + item.currentValue);
  double get totalValue => totalAssetValue;

  void addAsset(AssetModel asset) async {
    _assets.add(asset);
    await _saveAssets();
    notifyListeners();
  }

  void updateAsset(AssetModel asset) async {
    final index = _assets.indexWhere((a) => a.id == asset.id);
    if (index != -1) {
      _assets[index] = asset;
      await _saveAssets();
      notifyListeners();
    }
  }

  void deleteAsset(String id) async {
    _assets.removeWhere((a) => a.id == id);
    await _saveAssets();
    notifyListeners();
  }
}
