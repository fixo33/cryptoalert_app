import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';
import 'package:tradevigil/core/utils/snackbar_helper.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_bloc.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_event.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/features/plans/domain/model/plan.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';
import 'package:tradevigil/shared/presentation/widgets/section_title.dart';
import 'package:url_launcher/url_launcher.dart';

class PlansPage extends StatefulWidget {
  const PlansPage({super.key});

  @override
  State<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {
  bool _showAnnual = false;
  int? _selectedPlanIndex;
  int? _currentPlanIndex;
  bool _isCurrentPlanSelected = false;

  // Helper para actualizar los índices y el estado de selección
  void _updateCurrentPlanState(List<Plan> plans, String? currentPlanName) {
    _currentPlanIndex = currentPlanName != null
        ? plans.indexWhere((plan) => plan.name == currentPlanName)
        : null;
    _isCurrentPlanSelected = _selectedPlanIndex == null
        ? true
        : _selectedPlanIndex == _currentPlanIndex;
  }

  // Toggle visual helper
  Widget _buildToggleButton(BuildContext context, bool value, String text) {
    final isSelected = _showAnnual == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _showAnnual = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.cyanAccent : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FuturisticBackground(
      child: BlocProvider(
        create: (context) => sl<PlansBloc>()..add(LoadPlans()),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SectionTitle(text: 'Plans'),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => NavigatorService.goBack(),
                  tooltip: 'Close',
                ),
              ],
            ),
          ),
          body: Container(
            padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 0.0),
            child: BlocListener<PlansBloc, PlansState>(
              listener: (context, state) {
                if (state is PlansLoaded && state.message != null) {
                  SnackbarHelper.showErrorSnackbar(state.message!);
                }
              },
              child: BlocBuilder<PlansBloc, PlansState>(
                builder: (context, state) {
                  if (state is PlansLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is PlansError) {
                    return Center(child: Text('Error: ${state.message}'));
                  } else if (state is PlansLoaded) {
                    if (state.isProcessing || state.isProcessingPurchase) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Processing your request...'),
                          ],
                        ),
                      );
                    }

                    final authState = context.watch<AuthBloc>().state;
                    final isLoggedIn = authState is Authenticated;
                    final currentSub = state.currentSubscription;
                    final currentPlanName = isLoggedIn && currentSub != null
                        ? currentSub.subscription.plan.name
                        : null;
                    final isCurrentPlanPublic = isLoggedIn && currentSub != null
                        ? currentSub.subscription.plan.isPublic
                        : false;

                    // Filtra los planes a mostrar
                    final plansToShow = (isLoggedIn &&
                            currentSub != null &&
                            !isCurrentPlanPublic)
                        ? state.plans
                            .where((plan) => plan.name == currentPlanName)
                            .toList()
                        : state.plans;

                    // Actualiza los índices y el estado de selección
                    _updateCurrentPlanState(plansToShow, currentPlanName);

                    // Toggle visual moderno
                    return Column(
                      children: [
                        if (isCurrentPlanPublic)
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 16),
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                  color: Colors.cyanAccent, width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildToggleButton(context, false, "Monthly"),
                                _buildToggleButton(context, true, "Annual"),
                              ],
                            ),
                          ),
                        Expanded(
                          child: ListView.builder(
                            itemCount: plansToShow.length,
                            itemBuilder: (context, index) {
                              final plan = plansToShow[index];
                              final isCurrent = _currentPlanIndex == index;
                              final isSelected = _selectedPlanIndex == null
                                  ? isCurrent
                                  : _selectedPlanIndex == index;

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedPlanIndex = index;
                                    _isCurrentPlanSelected =
                                        _selectedPlanIndex == _currentPlanIndex;
                                  });
                                },
                                child: PlanCard(
                                  plan: plan,
                                  isCurrent: isCurrent,
                                  isSelected: isSelected,
                                  isLoggedIn: isLoggedIn,
                                  showAnnual: _showAnnual,
                                ),
                              );
                            },
                          ),
                        ),
                        if (isLoggedIn &&
                            currentSub != null &&
                            !currentSub.subscription.plan.isPublic)
                          _buildCancelSubscriptionLink(),
                      ],
                    );
                  } else {
                    return const Center(child: Text('No plans available.'));
                  }
                },
              ),
            ),
          ),
          bottomNavigationBar: Builder(
            builder: (context) {
              final authState = context.watch<AuthBloc>().state;
              final plansState = context.watch<PlansBloc>().state;
              final isLoggedIn = authState is Authenticated;
              final hasCurrentSub = plansState is PlansLoaded &&
                  plansState.currentSubscription != null;
              final isCurrentPlanPublic = hasCurrentSub
                  ? plansState.currentSubscription!.subscription.plan.isPublic
                  : false;
              if (isLoggedIn && hasCurrentSub && !isCurrentPlanPublic) {
                return const SizedBox.shrink();
              }
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: _isCurrentPlanSelected
                        ? null
                        : const LinearGradient(
                            colors: [
                              Color(0xFF00FFE0),
                              Color(0xFF6C63FF),
                              Color(0xFFAD00FF),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    color: _isCurrentPlanSelected
                        ? Colors.grey.withOpacity(0.4)
                        : null,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  // Usa Builder para obtener el contexto correcto del Provider
                  child: Builder(
                    builder: (buttonContext) {
                      return ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: _isCurrentPlanSelected
                              ? Colors.grey.withOpacity(0.7)
                              : Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: _isCurrentPlanSelected
                            ? null
                            : () {
                                final state =
                                    buttonContext.read<PlansBloc>().state;
                                if (state is! PlansLoaded) return;

                                final plans = state.plans;
                                final selectedIndex =
                                    _selectedPlanIndex ?? _currentPlanIndex;

                                if (selectedIndex == null ||
                                    selectedIndex == -1) return;

                                final selectedPlan = plans[selectedIndex];

                                final isCurrent =
                                    selectedIndex == _currentPlanIndex;

                                if (isCurrent) {
                                  SnackbarHelper.showErrorSnackbar(
                                      "You already have this plan active.");
                                  return;
                                }

                                // Detectar opción de precio seleccionada (mensual/anual)
                                final isFree = selectedPlan.pricingOptions
                                    .any((option) => option.price <= 0.0);
                                final filteredOptions = isFree
                                    ? selectedPlan.pricingOptions
                                    : selectedPlan.pricingOptions
                                        .where((option) {
                                        final type = option.type.toLowerCase();
                                        return _showAnnual
                                            ? type.contains('annual')
                                            : type.contains('month');
                                      }).toList();

                                if (isFree) {
                                  sl<PlansBloc>().add(ChangePlan(
                                    newPlanId: selectedPlan.id!,
                                    pricingId:
                                        selectedPlan.pricingOptions.first.id,
                                    paymentMethod: 'free',
                                  ));
                                } else if (filteredOptions.isNotEmpty) {
                                  final option = filteredOptions.first;
                                  final isAnnual = option.type
                                          .toLowerCase()
                                          .contains('anual') ||
                                      option.type
                                          .toLowerCase()
                                          .contains('annual');
                                  final planInfo =
                                      PlanCard.getStoreProductInfoStatic(
                                          selectedPlan, isAnnual);

                                  if (planInfo != null &&
                                      planInfo['productId']!.isNotEmpty) {
                                    buttonContext
                                        .read<PlansBloc>()
                                        .add(BuySubscription(
                                          productId: planInfo['productId']!,
                                          planId: planInfo['planId']!,
                                        ));
                                  }
                                }
                              },
                        child: Text(
                          "Update now",
                          style: TextStyle(
                            color: _isCurrentPlanSelected
                                ? Colors.white.withOpacity(0.5)
                                : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCancelSubscriptionLink() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () async {
              final url = Uri.parse(
                  'https://play.google.com/store/account/subscriptions');
              if (await canLaunchUrl(url)) {
                await launchUrl(url, mode: LaunchMode.externalApplication);
              } else {
                SnackbarHelper.showErrorSnackbar('Could not open link');
              }
            },
            child: Text(
              'Cancel subscription from Google Play',
              style: TextStyle(
                color: Colors.cyanAccent,
                decoration: TextDecoration.underline,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (BuildContext context) => AlertDialog(
                  title: const Text('How to cancel subscription?'),
                  content: const Text(
                    'To cancel your subscription you must do it from Google Play Store.\n\n1. Open Google Play Store.\n2. Go to your profile > Payments and subscriptions > Subscriptions.\n3. Select this app and tap Cancel.\n\nIf you have questions, contact us from Support.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
            child: const Icon(Icons.help_outline,
                color: Colors.cyanAccent, size: 20),
          ),
        ],
      ),
    );
  }
}

// Widget para mostrar la información de cada plan con diseño de Card
class PlanCard extends StatelessWidget {
  final Plan plan;
  final bool isCurrent; // Es el plan actual del usuario
  final bool isSelected; // Es el card seleccionado visualmente
  final bool isLoggedIn;
  final bool showAnnual;

  const PlanCard({
    required this.plan,
    required this.isCurrent,
    required this.isSelected,
    required this.isLoggedIn,
    required this.showAnnual,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Determinar si es plan gratuito
    final isFree = plan.pricingOptions.any((option) => option.price <= 0.0);

    // Para premium, filtrar solo la opción seleccionada (mensual/anual)
    final filteredOptions = isFree
        ? plan.pricingOptions
        : plan.pricingOptions.where((option) {
            final type = option.type.toLowerCase();
            return showAnnual
                ? type.contains('anual') || type.contains('annual')
                : type.contains('mensual') || type.contains('month');
          }).toList();

    if (isSelected) {
      // Card con borde degradado SOLO en el borde, sin cubrir el fondo
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF00FFE0),
                Color(0xFF6C63FF),
                Color(0xFFAD00FF),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.all(2.5), // Grosor del borde degradado
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Card(
              color: Colors.transparent,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: _buildCardContent(context, filteredOptions, isFree),
              ),
            ),
          ),
        ),
      );
    } else {
      // Card normal sin borde multicolor
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1.0),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Card(
          color: Colors.white.withOpacity(0.05),
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildCardContent(context, filteredOptions, isFree),
          ),
        ),
      );
    }
  }

  Widget _buildCardContent(
      BuildContext context, List<dynamic> filteredOptions, bool isFree) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              plan.name,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isCurrent ? Colors.white : Colors.white70,
              ),
            ),
            isCurrent
                ? const Text("Active",
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.green,
                        fontWeight: FontWeight.bold))
                : _buildFooter(context, filteredOptions, isFree)
          ],
        ),
        const SizedBox(height: 8),
        Text(
          "Create up to ${plan.alertLimit} active alerts",
          style: TextStyle(color: Colors.white.withOpacity(0.9)),
        ),
        if (plan.name.toLowerCase() != "hobby") ...[
          const Text(
            "Unlimited notifications",
            style: TextStyle(color: Colors.white70),
          ),
          const Text(
            "Unlock all premium features",
            style: TextStyle(color: Colors.white70),
          ),
          const Text(
            "No ads",
            style: TextStyle(color: Colors.white70),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  // Mapeo de planes a IDs de productos en la tienda
  static Map<String, String>? getStoreProductInfoStatic(
      Plan plan, bool isAnnual) {
    switch (plan.name.toLowerCase()) {
      case 'trader':
        return {
          'productId': isAnnual ? 'annual-trader-plan' : 'monthly-trader-plan',
          'planId': 'trader_plan'
        };
      case 'pro':
        return {
          'productId': isAnnual ? 'annual-pro-plan' : 'monthly-pro-plan',
          'planId': 'pro_plan'
        };
      default:
        return null;
    }
  }

  Map<String, String>? _getStoreProductInfo(Plan plan, bool isAnnual) {
    return getStoreProductInfoStatic(plan, isAnnual);
  }

  Widget _buildFooter(
      BuildContext context, List<dynamic> filteredOptions, bool isFree) {
    // Solo muestra información, no ejecuta lógica de compra
    if (isCurrent) {
      return const Text("Active",
          style: TextStyle(
              fontSize: 16, color: Colors.green, fontWeight: FontWeight.bold));
    }

    if (isFree) {
      return const Text(
        "Free",
        style: TextStyle(
            fontSize: 16,
            color: Colors.cyanAccent,
            fontWeight: FontWeight.bold),
      );
    }

    if (filteredOptions.isNotEmpty) {
      final option = filteredOptions.first;
      return Text(
        "\$${option.price} / ${option.type}",
        style: const TextStyle(
            fontSize: 16,
            color: Colors.cyanAccent,
            fontWeight: FontWeight.bold),
      );
    }

    return const SizedBox.shrink();
  }
}
