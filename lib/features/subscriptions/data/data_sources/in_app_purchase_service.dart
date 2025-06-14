import 'dart:async';
import 'dart:io';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/utils/snackbar_helper.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/auth/domain/usecases/get_session_usecase.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_bloc.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_event.dart';
import 'package:tradevigil/features/transaction/domain/model/purchase_dto.dart';
import 'package:tradevigil/features/transaction/domain/usecases/handle_purchase_from_app_usecase.dart';

class InAppPurchaseService {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  // IDs de tus productos configurados en Google Play
  static const String _kTraderMonthlyId = 'monthly-trader-plan';
  static const String _kTraderAnnualId = 'annual-trader-plan';
  static const String _kProMonthlyId = 'monthly-pro-plan';
  static const String _kProAnnualId = 'annual-pro-plan';
  static const String _kProSubscriptionId = 'pro_plan';
  static const String _kTraderSubscriptionId = 'trader_plan';

  static const List<String> _kProductIds = <String>[
    // _kTraderMonthlyId,
    // _kTraderAnnualId,
    // _kProMonthlyId,
    // _kProAnnualId,
    _kTraderSubscriptionId,
    _kProSubscriptionId,
  ];

  // Mapa para obtener planId y subscriptionIndex por pricingId
  static const Map<String, Map<String, dynamic>> pricingIdMap = {
    'monthly-trader-plan': {
      'planId': 'trader_plan',
      'subscriptionIndex': 0,
    },
    'annual-trader-plan': {
      'planId': 'trader_plan',
      'subscriptionIndex': 1,
    },
    'monthly-pro-plan': {
      'planId': 'pro_plan',
      'subscriptionIndex': 0,
    },
    'annual-pro-plan': {
      'planId': 'pro_plan',
      'subscriptionIndex': 1,
    },
  };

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

  // Stream para estado de compra individual
  final _purchaseStatusController =
      StreamController<PurchaseStatus>.broadcast();
  Stream<PurchaseStatus> get purchaseStatusStream =>
      _purchaseStatusController.stream;

  bool _isAvailable = false;
  bool _isLoading = false;

  String? _lastPurchaseToken; // Nuevo: almacenar el último purchaseToken

  String? get lastPurchaseToken =>
      _lastPurchaseToken; // Getter para purchaseToken

  String? _selectedPricingId;

  Future<void> initialize() async {
    _isLoading = true;
    try {
      final available = await _inAppPurchase.isAvailable();
      _isAvailable = available;

      if (!available) {
        _productsController.add([]);
        _isLoading = false;
        return;
      }

      // Escuchar actualizaciones de compras
      _subscription =
          _inAppPurchase.purchaseStream.listen(_onPurchaseUpdate, onDone: () {
        _subscription?.cancel();
      }, onError: (error) {
        // Manejar errores
        _purchaseStatusController.add(PurchaseStatus.error);
      });

      // Cargar los productos
      await _loadProducts();
    } catch (e) {
      print("Error inicializando IAP: $e");
    } finally {
      _isLoading = false;
    }
  }

  Future<void> _loadProducts() async {
    try {
      final ProductDetailsResponse response =
          await _inAppPurchase.queryProductDetails(_kProductIds.toSet());

      if (response.error != null) {
        // Manejar error de consulta
        print("Error cargando productos: ${response.error}");
        return;
      }

      _products = response.productDetails;
      _productsController.add(_products);
    } catch (e) {
      print("Error en _loadProducts: $e");
    }
  }

  Future<void> _onPurchaseUpdate(
      List<PurchaseDetails> purchaseDetailsList) async {
    for (final purchaseDetails in purchaseDetailsList) {
      // Notificar estado de compra actual
      _purchaseStatusController.add(purchaseDetails.status);

      if (purchaseDetails.status == PurchaseStatus.pending) {
        // Actualizar UI para mostrar estado pendiente
        SnackbarHelper.showErrorSnackbar(
            "Your purchase is pending. Please wait for confirmation.");
      } else if (purchaseDetails.status == PurchaseStatus.purchased ||
          purchaseDetails.status == PurchaseStatus.restored) {
        // Verificar la compra con tu servidor
        bool valid = await _verifyPurchase(purchaseDetails);

        if (valid) {
          // Entregar el producto
          await _deliverProduct(purchaseDetails);
          // SnackbarHelper.showSuccessSnackbar(
          // "Purchase successful! Your subscription is now active.");
        } else {
          // Manejar compra inválida
          // SnackbarHelper.showErrorSnackbar(
          // "Purchase could not be validated. Please contact support.");
        }
        if (purchaseDetails.status == PurchaseStatus.restored) {
          SnackbarHelper.showSuccessSnackbar(
              "Your purchases have been restored.");
        }
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        // Manejar error
        SnackbarHelper.showErrorSnackbar(
            "There was an error processing your purchase. Please try again.");
        print("Error en la compra: [31m");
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

  Future<void> _deliverProduct(PurchaseDetails purchaseDetails) async {
    try {
      // Aquí debes enviar los detalles de la compra a tu backend para validación
      // y activación de la suscripción
      final String purchaseToken = Platform.isAndroid
          ? (purchaseDetails as GooglePlayPurchaseDetails)
              .billingClientPurchase
              .purchaseToken
          : purchaseDetails.verificationData.serverVerificationData;
      _lastPurchaseToken = purchaseToken; // Guardar el token

      final String productId = purchaseDetails.productID;

      // Determinar el plan y tipo basado en el productId
      String planId = '';
      String pricingId = '';

      if (productId == _kTraderMonthlyId) {
        planId = 'trader_plan';
        pricingId = 'monthly-trader-plan';
      } else if (productId == _kTraderAnnualId) {
        planId = 'trader_plan';
        pricingId = 'annual-trader-plan';
      } else if (productId == _kProMonthlyId) {
        planId = 'pro_plan';
        pricingId = 'monthly-pro-plan';
      } else if (productId == _kProAnnualId) {
        planId = 'pro_plan';
        pricingId = 'annual-pro-plan';
      } else if (productId == _kTraderSubscriptionId) {
        planId = 'trader_plan';
        pricingId = _selectedPricingId ?? 'monthly-trader-plan';
      } else if (productId == _kProSubscriptionId) {
        planId = 'pro_plan';
        pricingId = _selectedPricingId ?? 'monthly-pro-plan';
      }

      // Enviar información al backend usando el servicio de transacciones
      await _sendPurchaseToBackend(
        purchaseDetails: purchaseDetails,
        purchaseToken: purchaseToken,
        productId: productId,
        planId: planId,
        pricingId: pricingId,
      );
    } catch (e) {
      print('Error al entregar el producto: $e');
    }
  }

  Future<void> _sendPurchaseToBackend({
    required PurchaseDetails purchaseDetails,
    required String purchaseToken,
    required String productId,
    required String planId,
    required String pricingId,
  }) async {
    try {
      // Obtener el usuario actual desde la sesión
      final getSessionUseCase = sl<GetSessionUseCase>();
      final sessionResult = await getSessionUseCase(NoParams());

      String? userId;
      sessionResult.fold(
        (failure) {
          print('Error al obtener sesión: ${failure.firstMessage}');
          userId = null;
        },
        (user) {
          userId = user.id;
        },
      );

      if (userId == null) {
        throw Exception('No se pudo obtener el ID del usuario');
      }

      // Obtener detalles adicionales de la compra
      String? orderId;
      String? priceCurrencyCode;
      bool? autoRenewing;
      String? expiryTimeMillis;
      double amount = 0.0;

      if (Platform.isAndroid && purchaseDetails is GooglePlayPurchaseDetails) {
        final billingPurchase = purchaseDetails.billingClientPurchase;
        orderId = billingPurchase.orderId;
        autoRenewing = billingPurchase.isAutoRenewing;

        // Obtener el precio del producto
        final product = _products.firstWhere(
          (p) => p.id == productId,
          orElse: () => throw Exception('Producto no encontrado'),
        );
        amount = product.rawPrice;
        priceCurrencyCode = product.currencyCode;
      } // Crear el DTO de compra
      final purchaseDto = PurchaseDto(
        purchaseToken: purchaseToken,
        userId: userId!,
        planId: planId,
        amount: amount,
        paymentMethod: Platform.isAndroid ? 'google_play' : 'app_store',
        orderId: orderId,
        priceCurrencyCode: priceCurrencyCode,
        autoRenewing: autoRenewing,
        expiryTimeMillis: expiryTimeMillis,
        subscriptionId: planId,
        periodId: pricingId,
      );

      // Enviar al backend usando el use case de transacciones
      final handlePurchaseUseCase = sl<HandlePurchaseFromAppUseCase>();
      final result = await handlePurchaseUseCase(purchaseDto);

      result.fold(
        (failure) {
          print('Error al procesar compra en backend: ${failure.firstMessage}');
          throw Exception('Error al validar compra: ${failure.firstMessage}');
        },
        (response) {
          sl<PlansBloc>()
              .add(LoadPlans()); // Recargar planes después de la compra
          print('Compra procesada exitosamente: $response');
          SnackbarHelper.showSuccessSnackbar(
              "Purchase successful! Your subscription is now active.");
        },
      );
    } catch (e) {
      print('Error al enviar compra al backend: $e');
      rethrow;
    }
  }

  Future<void> buySubscription(String productId) async {
    _selectedPricingId = productId; // Guardar el pricingId seleccionado

    if (!_isAvailable) {
      SnackbarHelper.showErrorSnackbar("In-app purchases are not available.");
      throw Exception("Las compras in-app no están disponibles");
    }

    if (_isLoading) {
      SnackbarHelper.showErrorSnackbar(
          "The purchase service is initializing. Please wait.");
      throw Exception("El servicio de compras se está inicializando");
    }

    ProductDetails? productDetails;
    try {
      List<ProductDetails> products = _products
          .where((product) => product.id == pricingIdMap[productId]?['planId'])
          .toList();

      if (products.isEmpty) {
        SnackbarHelper.showErrorSnackbar("Product not found: $productId");
        throw Exception("Producto no encontrado: $productId");
      }

      if (pricingIdMap[productId]?['subscriptionIndex'] == 0) {
        // obtener el menor por rawPrice
        products.sort((a, b) => a.rawPrice.compareTo(b.rawPrice));
        productDetails = products.first;
      } else {
        // obtener el mayor por rawPrice
        products.sort((a, b) => b.rawPrice.compareTo(a.rawPrice));
        productDetails = products.first;
      }
    } catch (e) {
      SnackbarHelper.showErrorSnackbar("Product not found: $productId");
      throw Exception("Producto no encontrado: $productId");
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

    try {
      _purchaseStatusController.add(PurchaseStatus.pending);
      SnackbarHelper.showErrorSnackbar("Processing your purchase...");
      await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      _purchaseStatusController.add(PurchaseStatus.error);
      SnackbarHelper.showErrorSnackbar("Error starting the purchase: $e");
      throw Exception("Error iniciando la compra: $e");
    }
  }

  GooglePlayPurchaseDetails? _getOldSubscription(
      ProductDetails productDetails) {
    // Buscar suscripciones existentes que podrían ser reemplazadas
    final Map<String, PurchaseDetails> purchases =
        Map<String, PurchaseDetails>.fromEntries(_purchases
            .map((purchase) => MapEntry(purchase.productID, purchase)));

    // Lógica para determinar si hay una suscripción existente que debe ser reemplazada
    // Tabla de posibles upgrades/downgrades
    final Map<String, List<String>> replacementMap = {
      _kTraderMonthlyId: [_kProMonthlyId, _kProAnnualId],
      _kTraderAnnualId: [_kProMonthlyId, _kProAnnualId],
      _kProMonthlyId: [_kTraderMonthlyId, _kTraderAnnualId],
      _kProAnnualId: [_kTraderMonthlyId, _kTraderAnnualId],
    };

    // Buscar si hay alguna suscripción que debería ser reemplazada
    GooglePlayPurchaseDetails? oldSubscription;

    final possibleReplacements = replacementMap[productDetails.id];
    if (possibleReplacements != null) {
      for (final replaceable in possibleReplacements) {
        if (purchases.containsKey(replaceable)) {
          oldSubscription = purchases[replaceable] as GooglePlayPurchaseDetails;
          break;
        }
      }
    }

    return oldSubscription;
  }

  Future<void> restorePurchases() async {
    await _inAppPurchase.restorePurchases();
    SnackbarHelper.showSuccessSnackbar("Your purchases have been restored.");
  }

  void dispose() {
    _subscription?.cancel();
    _purchaseController.close();
    _productsController.close();
    _purchaseStatusController.close();
  }

  List<ProductDetails> get products => _products;
  bool get isAvailable => _isAvailable;
  bool get isLoading => _isLoading;
}
