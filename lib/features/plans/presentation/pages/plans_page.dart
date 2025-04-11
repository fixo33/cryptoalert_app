import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_bloc.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_event.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:tradevigil/features/plans/domain/model/plan.dart';

class PlansPage extends StatefulWidget {
  const PlansPage({super.key});

  @override
  State<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plans'),
      ),
      body: BlocProvider(
        create: (context) => GetIt.instance<PlansBloc>()..add(LoadPlans()),
        child: BlocListener<PlansBloc, PlansState>(
          listener: (context, state) {
            if (state is PlansLoaded && state.message != null) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message!)));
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
                        Text('Procesando su solicitud...'),
                      ],
                    ),
                  );
                }

                // Use AuthBloc instance to check if the user is authenticated
                final authState = context.watch<AuthBloc>().state;
                final isLoggedIn = authState is Authenticated;
                // Se utiliza la suscripción actual para determinar el plan activo si está logueado
                final currentSub = state.currentSubscription;
                return ListView.builder(
                  itemCount: state.plans.length,
                  itemBuilder: (context, index) {
                    final plan = state.plans[index];
                    final isCurrent = isLoggedIn &&
                        currentSub != null &&
                        currentSub.subscription.plan.name == plan.name;
                    return PlanCard(
                      plan: plan,
                      isCurrent: isCurrent,
                      isLoggedIn: isLoggedIn,
                    );
                  },
                );
              } else {
                return const Center(child: Text('No plans available.'));
              }
            },
          ),
        ),
      ),
    );
  }
}

// Widget para mostrar la información de cada plan con diseño de Card
class PlanCard extends StatelessWidget {
  final Plan plan;
  final bool isCurrent;
  final bool isLoggedIn;

  const PlanCard({
    required this.plan,
    required this.isCurrent,
    required this.isLoggedIn,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera
            Text(plan.name,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            // Cuerpo: resumen de características
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Create up to ${plan.alertLimit} active alerts"),
                const Text("Unlimited notifications"),
                if (plan.name.toLowerCase() != "gratis")
                  const Text("Unlock all premium features"),
              ],
            ),
            const SizedBox(height: 16),
            // Pie: botones o texto "Active"
            Align(
              alignment: Alignment.centerRight,
              child: _buildFooter(context),
            ),
          ],
        ),
      ),
    );
  }

  // Mapeo de planes a IDs de productos en la tienda
  Map<String, String>? _getStoreProductInfo(Plan plan, bool isAnnual) {
    // Mapeo de planes a IDs de producto en la tienda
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

  Widget _buildFooter(BuildContext context) {
    // Si es el plan actual, mostrar "Active"
    if (isCurrent) {
      return const Text("Active",
          style: TextStyle(
              fontSize: 16, color: Colors.green, fontWeight: FontWeight.bold));
    }

    // Si no está logueado, abrir la pantalla de login
    if (!isLoggedIn) {
      if (plan.pricingOptions.any((option) => option.price <= 0.0)) {
        return ElevatedButton(
          onPressed: () => Navigator.of(context).pushNamed('/login'),
          child: const Text("GET STARTED"),
        );
      } else {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: plan.pricingOptions.map((option) {
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pushNamed('/login'),
                child: Text("\$${option.price} / ${option.type}"),
              ),
            );
          }).toList(),
        );
      }
    }

    // Para el plan gratuito
    if (plan.pricingOptions.any((option) => option.price <= 0.0)) {
      return ElevatedButton(
        onPressed: () {
          context.read<PlansBloc>().add(ChangePlan(
                newPlanId: plan.id!,
                pricingId: plan.pricingOptions.first.id,
                paymentMethod: 'free',
              ));
        },
        child: const Text("Activar plan gratuito"),
      );
    }

    // Para planes de pago
    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: plan.pricingOptions.map((option) {
        final isAnnual = option.type.toLowerCase().contains('annually');
        final planInfo = _getStoreProductInfo(plan, isAnnual);

        return Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: ElevatedButton(
            onPressed: () {
              if (planInfo != null && planInfo['productId']!.isNotEmpty) {
                context.read<PlansBloc>().add(BuySubscription(
                      productId: planInfo['productId']!,
                      planId: planInfo['planId']!,
                    ));
              } else {
                // Fallback al método anterior para planes que no tienen equivalente en Google
                context.read<PlansBloc>().add(ChangePlan(
                      newPlanId: plan.id!,
                      pricingId: option.id,
                      paymentMethod: 'card',
                    ));
              }
            },
            child: Text("\$${option.price} / ${option.type}"),
          ),
        );
      }).toList(),
    );
  }
}
