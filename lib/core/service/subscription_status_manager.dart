import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/model/current_subscription_dto.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/get_current_subscription_usecase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SubscriptionStatusManager {
  static const String _planNameKey = 'subscription_plan_name';
  static const String _lastUpdatedKey = 'subscription_last_updated';
  static const Duration cacheDuration =
      Duration(minutes: 30); // refresco cada 30 min

  String? _planName;
  DateTime? _lastUpdated;

  // Singleton
  static final SubscriptionStatusManager _instance =
      SubscriptionStatusManager._internal();
  factory SubscriptionStatusManager() => _instance;
  SubscriptionStatusManager._internal();

  Future<void> init() async {
    final prefs = sl<SharedPreferences>();
    _planName = prefs.getString(_planNameKey);
    final last = prefs.getInt(_lastUpdatedKey);
    if (last != null) {
      _lastUpdated = DateTime.fromMillisecondsSinceEpoch(last);
    }
  }

  Future<void> refresh() async {
    final useCase = sl<GetCurrentSubscriptionUseCase>();
    final result = await useCase.call(NoParams());
    result.fold(
      (failure) {},
      (CurrentSubscriptionDto dto) async {
        _planName = dto.subscription.plan.name;
        _lastUpdated = DateTime.now();
        final prefs = sl<SharedPreferences>();
        await prefs.setString(_planNameKey, _planName!);
        await prefs.setInt(
            _lastUpdatedKey, _lastUpdated!.millisecondsSinceEpoch);
      },
    );
  }

  Future<String?> getPlanName() async {
    if (_planName == null) {
      await init();
    }
    // Si el cache está vencido, refresca en background
    if (_lastUpdated == null ||
        DateTime.now().difference(_lastUpdated!) > cacheDuration) {
      refresh(); // No esperes, solo refresca en background
    }
    return _planName;
  }

  Future<bool> isHobbyPlan() async {
    final plan = await getPlanName();
    return plan != null && plan.toLowerCase() == 'hobby';
  }
}
