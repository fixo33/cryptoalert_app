import 'package:crypto_alert/features/plans/presentation/bloc/plans_bloc.dart';
import 'package:crypto_alert/features/plans/presentation/bloc/plans_event.dart';
import 'package:crypto_alert/features/plans/presentation/bloc/plans_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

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
        child: BlocBuilder<PlansBloc, PlansState>(
          builder: (context, state) {
            if (state is PlansLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is PlansError) {
              return Center(child: Text('Error: ${state.message}'));
            } else if (state is PlansLoaded) {
              final plans = state.plans;
              final subscription = state.currentSubscription;
              return ListView.builder(
                itemCount: plans.length,
                itemBuilder: (context, index) {
                  final plan = plans[index];
                  final isCurrentPlan = subscription != null &&
                      subscription.subscription.plan.name ==
                          plan.name; // Compara por identificador o nombre
                  String buttonText = 'Elegir';
                  VoidCallback? onPressed;

                  if (subscription != null) {
                    if (isCurrentPlan) {
                      if (subscription.isActive) {
                        buttonText = 'Suscrito';
                        onPressed = null;
                      } else {
                        buttonText = 'Renovar';
                        onPressed = () {
                          // Lógica para renovar el plan
                        };
                      }
                    } else {
                      buttonText = 'Cambiar';
                      onPressed = () {
                        // Lógica para cambiar de plan
                      };
                    }
                  } else {
                    buttonText = 'Elegir';
                    onPressed = () {
                      // Lógica para elegir plan
                    };
                  }

                  return ListTile(
                    title: Text(plan.name),
                    subtitle: Text(
                        'Alerts: ${plan.alertLimit}, Notifications: ${plan.notificationLimit}'),
                    trailing: ElevatedButton(
                      onPressed: onPressed,
                      child: Text(buttonText),
                    ),
                  );
                },
              );
            } else {
              return const Center(child: Text('No plans available.'));
            }
          },
        ),
      ),
    );
  }
}
