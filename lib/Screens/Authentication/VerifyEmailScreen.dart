import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../Landing.dart';
import '../../Utilities/CommonUtils.dart';

class VerifyEmailPageState extends StatefulWidget {
  const VerifyEmailPageState({Key? key}) : super(key: key);

  @override
  State<VerifyEmailPageState> createState() => _VerifyEmailPageStateState();
}

class _VerifyEmailPageStateState extends State<VerifyEmailPageState> {
  bool isEmailVerified = false;
  bool canResendEmail = false;
  late User user;
  Timer? timer;

  @override
  void initState() {
    super.initState();

    /// call user email
    isEmailVerified = FirebaseAuth.instance.currentUser!.emailVerified;

    if (!isEmailVerified) {
      sendVerificationEmail();

      timer = Timer.periodic(
        const Duration(seconds: 3),
        (_) => checkEmailVerified(),
      );
    }
  }

  @override
  void dispose() {
    timer?.cancel();

    super.dispose();
  }

//  NEEDS REWORK
  Future checkEmailVerified() async {
    // call after email verification!
    await FirebaseAuth.instance.currentUser!.reload();

    setState(() {
      isEmailVerified = FirebaseAuth.instance.currentUser!.emailVerified;
    });

    if (isEmailVerified) timer?.cancel();
  }

  Future sendVerificationEmail() async {
    try {
      user = FirebaseAuth.instance.currentUser!;
      await user.sendEmailVerification();

      setState(() => canResendEmail = false);
      await Future.delayed(const Duration(seconds: 5));
      setState(() => canResendEmail = true);
    } catch (e) {
      CommonUtils.showSnackBar(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) => isEmailVerified
      ? Landing(profileId: user.uid)
      : Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text.rich(
                  TextSpan(
                      style: Theme.of(context).textTheme.titleMedium,
                      children: [
                        const TextSpan(text: 'An email has been sent to '),
                        TextSpan(
                          text: user.email,
                          style:
                              Theme.of(context).textTheme.titleMedium!.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondaryContainer,
                                  ),
                        ),
                        const TextSpan(text: ' please verify'),
                      ]),
                  textAlign: TextAlign.center,
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: CircularProgressIndicator.adaptive(),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Not seeing Email?',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    TextButton(
                      onPressed: canResendEmail ? sendVerificationEmail : null,
                      child: Text(
                        "Resend Email",
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium!
                            .copyWith(
                                color: Theme.of(context).colorScheme.onPrimary),
                      ),
                    ),
                  ],
                ),
                // ElevatedButton.icon(
                //   style: ElevatedButton.styleFrom(
                //     minimumSize: const Size.fromHeight(50),
                //   ),
                //   icon: const Icon(Icons.email, size: 32),
                //   label: const Text(
                //     'Resend Email',
                //     style: TextStyle(fontSize: 24),
                //   ),
                //   onPressed: canResendEmail ? sendVerificationEmail : null,
                // ),
              ],
            ),
          ),
        );
}
