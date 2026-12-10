// Eenmalige aankoop "alle tafels" via de App Store (StoreKit).
//
// Geen eigen server: Apple regelt betaling en bewijs van aankoop.
// De ontgrendeling wordt lokaal bewaard en kan met "Aankoop herstellen"
// opnieuw worden opgehaald (bijv. na opnieuw installeren of op een iPad).

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'state.dart';

class Purchases extends ChangeNotifier {
  Purchases(this.app);

  /// Moet exact zo heten in App Store Connect (Niet-verbruiksartikel).
  static const productId = 'nl.tafelflitser.app.alletafels';

  final AppState app;

  StreamSubscription<List<PurchaseDetails>>? _sub;
  ProductDetails? product;
  bool available = false;
  bool busy = false;

  /// Vertaalsleutel van de laatste fout, of null.
  String? errorKey;

  bool _started = false;

  InAppPurchase get _iap => InAppPurchase.instance;

  /// Eén keer bij het opstarten: luistert naar (ook eerder onafgemaakte)
  /// aankopen en haalt de prijs op.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      _sub = _iap.purchaseStream.listen(
        _onUpdates,
        onError: (Object _) {
          busy = false;
          errorKey = 'buy.error';
          notifyListeners();
        },
      );
      available = await _iap.isAvailable();
      if (available) await loadProduct();
    } catch (_) {
      available = false;
    }
    notifyListeners();
  }

  Future<void> loadProduct() async {
    try {
      final r = await _iap.queryProductDetails({productId});
      if (r.productDetails.isNotEmpty) product = r.productDetails.first;
    } catch (_) {
      // Prijs blijft onbekend; knop toont dan een foutmelding.
    }
    notifyListeners();
  }

  Future<void> _onUpdates(List<PurchaseDetails> list) async {
    for (final p in list) {
      final status = p.status;
      if (status == PurchaseStatus.pending) {
        busy = true;
      } else if (status == PurchaseStatus.purchased ||
          status == PurchaseStatus.restored) {
        if (p.productID == productId) await app.setUnlocked(true);
        busy = false;
      } else if (status == PurchaseStatus.error) {
        busy = false;
        errorKey = 'buy.error';
      } else {
        busy = false; // geannuleerd
      }
      if (p.pendingCompletePurchase) {
        try {
          await _iap.completePurchase(p);
        } catch (_) {
          // Wordt bij de volgende start opnieuw aangeboden.
        }
      }
    }
    notifyListeners();
  }

  Future<void> buy() async {
    errorKey = null;
    if (product == null && available) await loadProduct();
    final p = product;
    if (p == null) {
      errorKey = 'buy.unavailable';
      notifyListeners();
      return;
    }
    busy = true;
    notifyListeners();
    try {
      final ok = await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: p),
      );
      if (!ok) busy = false;
    } catch (_) {
      busy = false;
      errorKey = 'buy.error';
    }
    notifyListeners();
  }

  Future<void> restore() async {
    errorKey = null;
    busy = true;
    notifyListeners();
    try {
      await _iap.restorePurchases();
    } catch (_) {
      errorKey = 'buy.unavailable';
    }
    busy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
