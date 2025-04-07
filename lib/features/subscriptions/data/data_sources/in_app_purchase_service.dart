import 'dart:async';
import 'dart:io';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

class InAppPurchaseService {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  // IDs de tus productos (cambia por los IDs que registraste en Google Play)
  static const String _kSilverSubscriptionId = 'subscription_silver';
  static const String _kGoldSubscriptionId = 'subscription_gold';

  static const List<String> _kProductIds = <String>[
    _kSilverSubscriptionId,
    _kGoldSubscriptionId,
  ];

  List<ProductDetails> _products = [];
  List<PurchaseDetails> _purchases = [];

  // Stream para notificar cambios en las compras
  final _purchaseController =
      StreamController<List<PurchaseDetails>>.broadcast();
  Stream<List<PurchaseDetails>> get purchaseStream =>
      _purchaseController.stream;

  // Stream para notificar cambios en los productos
  final _productsController =
      StreamController<List<ProductDetails>>.broadcast();
  Stream<List<ProductDetails>> get productsStream => _productsController.stream;

  bool _isAvailable = false;

  Future<void> initialize() async {
    final available = await _inAppPurchase.isAvailable();
    _isAvailable = available;

    if (!available) {
      _productsController.add([]);
      return;
    }

    // Escuchar actualizaciones de compras
    _subscription =
        _inAppPurchase.purchaseStream.listen(_onPurchaseUpdate, onDone: () {
      _subscription?.cancel();
    }, onError: (error) {
      // Manejar errores
    });

    // Cargar los productos
    await _loadProducts();
  }

  Future<void> _loadProducts() async {
    final ProductDetailsResponse response =
        await _inAppPurchase.queryProductDetails(_kProductIds.toSet());

    if (response.error != null) {
      // Manejar error de consulta
      return;
    }

    _products = response.productDetails;
    _productsController.add(_products);
  }

  Future<void> _onPurchaseUpdate(
      List<PurchaseDetails> purchaseDetailsList) async {
    for (final purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        // Actualizar UI para mostrar estado pendiente
      } else if (purchaseDetails.status == PurchaseStatus.purchased ||
          purchaseDetails.status == PurchaseStatus.restored) {
        // Verificar la compra con tu servidor
        bool valid = await _verifyPurchase(purchaseDetails);

        if (valid) {
          // Entregar el producto
          _deliverProduct(purchaseDetails);
        } else {
          // Manejar compra inválida
        }
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        // Manejar error
      }

      // Completar la transacción
      if (purchaseDetails.pendingCompletePurchase) {
        await _inAppPurchase.completePurchase(purchaseDetails);
      }
    }

    // Actualizar la lista de compras
    _purchases = [..._purchases, ...purchaseDetailsList];
    _purchaseController.add(_purchases);
  }

  Future<bool> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    // En un entorno real, aquí deberías verificar la compra con tu backend
    // Para pruebas, siempre retornamos true
    return true;
  }

  void _deliverProduct(PurchaseDetails purchaseDetails) {
    // Implementa la lógica para entregar el producto
    // Por ejemplo, actualizar los límites del usuario, desbloquear funciones, etc.
  }

  Future<void> buySubscription(String productId) async {
    if (!_isAvailable) {
      return;
    }

    final ProductDetails? productDetails =
        _products.firstWhere((product) => product.id == productId);

    if (productDetails == null) {
      return;
    }

    // Buscar suscripción existente para casos de upgrade/downgrade
    GooglePlayPurchaseDetails? oldSubscription;
    if (Platform.isAndroid) {
      // Lógica para actualizar/degradar suscripciones
      oldSubscription = _getOldSubscription(productDetails);
    }

    final PurchaseParam purchaseParam = Platform.isAndroid
        ? GooglePlayPurchaseParam(
            productDetails: productDetails,
            changeSubscriptionParam: oldSubscription != null
                ? ChangeSubscriptionParam(
                    oldPurchaseDetails: oldSubscription,
                    replacementMode: ReplacementMode.withTimeProration,
                  )
                : null,
          )
        : PurchaseParam(productDetails: productDetails);

    await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }

  GooglePlayPurchaseDetails? _getOldSubscription(
      ProductDetails productDetails) {
    // Buscar suscripciones existentes que podrían ser reemplazadas
    final Map<String, PurchaseDetails> purchases =
        Map<String, PurchaseDetails>.fromEntries(_purchases
            .map((purchase) => MapEntry(purchase.productID, purchase)));

    GooglePlayPurchaseDetails? oldSubscription;

    if (productDetails.id == _kSilverSubscriptionId &&
        purchases[_kGoldSubscriptionId] != null) {
      oldSubscription =
          purchases[_kGoldSubscriptionId] as GooglePlayPurchaseDetails;
    } else if (productDetails.id == _kGoldSubscriptionId &&
        purchases[_kSilverSubscriptionId] != null) {
      oldSubscription =
          purchases[_kSilverSubscriptionId] as GooglePlayPurchaseDetails;
    }

    return oldSubscription;
  }

  Future<void> restorePurchases() async {
    await _inAppPurchase.restorePurchases();
  }

  void dispose() {
    _subscription?.cancel();
    _purchaseController.close();
    _productsController.close();
  }

  List<ProductDetails> get products => _products;
  bool get isAvailable => _isAvailable;
}
