import 'package:flutter/material.dart';

class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms of Service')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: const Text(
          '''1. Introduction\nCryptoAlert is an application that allows users to manage alerts on financial assets, mainly cryptocurrencies, through free or paid subscriptions. By using the app, you agree to these Terms of Service.\n\n2. Registration and Account\nTo use certain features, you must register with a valid email address. You are responsible for the security of your account and the information provided.\n\n3. Subscriptions\nCryptoAlert offers free and paid plans. The benefits, limits, and prices of each plan are detailed in the app's pricing section. Paid subscriptions renew automatically unless canceled before the renewal period.\n\n4. Acceptable Use\nIt is not permitted to:\n- Use the app for illegal or fraudulent activities.\n- Attempt to access, modify, or decompile the source code.\n- Share your account with third parties.\n\n5. Alerts and Notifications\nCryptoAlert makes every effort to send alerts and notifications on time, but does not guarantee delivery or the accuracy of the information. The user is responsible for their financial decisions.\n\n6. Intellectual Property\nAll content, branding, and software of CryptoAlert are the property of its developers. Reproduction without authorization is not allowed.\n\n7. Limitation of Liability\nCryptoAlert is not responsible for economic losses, damages, or harm resulting from the use of the app or the lack of availability of the service.\n\n8. Modifications\nWe reserve the right to modify these terms and the app's features at any time. Users will be notified of relevant changes.\n\n9. Cancellation and Suspension\nWe may suspend or cancel accounts that violate these terms, without prior notice.\n\n10. Governing Law\nThese terms are governed by the laws in force in the country of operation of CryptoAlert.\n\n11. Contact\nFor inquiries, you can contact us through the "Contact Us" section of the app.''',
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
