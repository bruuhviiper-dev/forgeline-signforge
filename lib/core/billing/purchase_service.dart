import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'entitlement.dart';

class PurchaseService extends ChangeNotifier {
  static const String productPro      = 'signforge_pro';
  static const String productLifetime = 'signforge_pro_lifetime';

  Entitlement _entitlement = const Entitlement();
  List<ProductDetails> _products = [];
  bool _loading = false;
  String? _error;

  Entitlement get entitlement => _entitlement;
  List<ProductDetails> get products => _products;
  bool get loading => _loading;
  String? get error => _error;
  bool get isPro => _entitlement.isPro;

  StreamSubscription<List<PurchaseDetails>>? _sub;

  Future<void> init() async {
    _entitlement = await Entitlement.fromCache();
    notifyListeners();

    final available = await InAppPurchase.instance.isAvailable();
    if (!available) return;

    _sub = InAppPurchase.instance.purchaseStream.listen(
      _handlePurchases,
      onError: (e) {
        _error = e.toString();
        notifyListeners();
      },
    );
    await _loadProducts();
  }

  Future<void> _loadProducts() async {
    _loading = true;
    notifyListeners();
    try {
      final resp = await InAppPurchase.instance
          .queryProductDetails({productPro, productLifetime});
      _products = resp.productDetails;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> purchase(ProductDetails product) async {
    final param = PurchaseParam(productDetails: product);
    await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
  }

  Future<void> restore() => InAppPurchase.instance.restorePurchases();

  void _handlePurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored) {
        _entitlement = Entitlement(
          isPro:   true,
          source:  p.status == PurchaseStatus.restored
              ? EntitlementSource.restored
              : EntitlementSource.googlePlay,
        );
        await _entitlement.persist();
      }
      if (p.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(p);
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
