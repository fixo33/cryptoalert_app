import 'package:flutter/material.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';
import 'package:tradevigil/shared/presentation/widgets/section_title.dart';

class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FuturisticBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const SectionTitle(
            text: 'Terms of Service',
          ),
          backgroundColor: Colors.transparent,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: const Text(
            '''1. Introduction
CryptoAlert is an application that allows users to manage alerts on financial assets, mainly cryptocurrencies, through free or paid subscriptions. By using the app, you agree to these Terms of Service.

2. Registration and Account
To use certain features, you must register with a valid email address. You are responsible for the security of your account and the information provided.

3. Subscriptions
CryptoAlert offers free and paid plans. The benefits, limits, and prices of each plan are detailed in the app's pricing section. Paid subscriptions renew automatically unless canceled before the renewal period.

4. Acceptable Use
It is not permitted to:
- Use the app for illegal or fraudulent activities.
- Attempt to access, modify, or decompile the source code.
- Share your account with third parties.

5. Alerts and Notifications
CryptoAlert makes every effort to send alerts and notifications on time, but does not guarantee delivery or the accuracy of the information. The user is responsible for their financial decisions.

6. Intellectual Property
All content, branding, and software of CryptoAlert are the property of its developers. Reproduction without authorization is not allowed.

7. Limitation of Liability
CryptoAlert is not responsible for economic losses, damages, or harm resulting from the use of the app or the lack of availability of the service.

8. Modifications
We reserve the right to modify these terms and the app's features at any time. Users will be notified of relevant changes.

9. Cancellation and Suspension
We may suspend or cancel accounts that violate these terms, without prior notice.

10. Governing Law
These terms are governed by the laws in force in the country of operation of CryptoAlert.

11. Contact
For inquiries, you can contact us through the "Contact Us" section of the app.''',
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
