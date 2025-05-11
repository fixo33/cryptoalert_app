import 'package:flutter/material.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FuturisticBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Privacy Policy',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.transparent,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: const Text(
            '''1. Information We Collect\nWe collect your email address upon registration and app usage data to improve the service.\n\n2. Use of Information\nWe use your information to:\n- Manage your account and subscriptions.\n- Send alerts and notifications.\n- Improve and personalize the user experience.\n\n3. Data Sharing\nWe do not share your personal information with third parties, except as required by law or for essential service operation (e.g., notification providers).\n\n4. Security\nWe take reasonable measures to protect your information. However, no system is 100% secure.\n\n5. Your Rights\nYou may request access, correction, or deletion of your personal data by contacting us through the app.\n\n6. Cookies and Similar Technologies\nWe may use technologies to analyze app usage and improve the service.\n\n7. Changes to the Policy\nWe may update this policy. Relevant changes will be notified through the app.\n\n8. Contact\nFor privacy questions, contact us via the "Contact Us" section of the app.''',
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
