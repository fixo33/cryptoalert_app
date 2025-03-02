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
              return ListView.builder(
                itemCount: plans.length,
                itemBuilder: (context, index) {
                  final plan = plans[index];
                  return ListTile(
                    title: Text(plan.name),
                    subtitle: Text(
                        'Alerts: ${plan.alertLimit}, Notifications: ${plan.notificationLimit}'),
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
