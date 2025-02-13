import 'package:crypto_alert/features/plans/domain/repositories/plan_repository.dart';
import 'package:flutter/material.dart';
import 'package:crypto_alert/data/models/plan.dart';
import 'package:get_it/get_it.dart';

class PlansPage extends StatelessWidget {
  const PlansPage({super.key});

  Future<List<Plan>> _fetchPlans() async {
    final planRepository = GetIt.instance<PlanRepository>();
    return [];
    // return await planRepository.getPlans();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plans'),
      ),
      body: FutureBuilder<List<Plan>>(
        future: _fetchPlans(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No plans available.'));
          } else {
            final plans = snapshot.data!;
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
          }
        },
      ),
    );
  }
}
