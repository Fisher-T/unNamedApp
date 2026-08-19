import 'package:UnNamedApp/Utilities/CommonUtils.dart';
import 'package:flutter/material.dart';

import '../../Models/user.dart';
import '../../Services/UserServices.dart';
import '../../Widget/DefaultButton.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  _ForgotPasswordPageState createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordScreen> {
  AppUser appUser = AppUser();

  GlobalKey<FormState>? forgotPasswordFormKey;
  GlobalKey<ScaffoldState>? scaffoldKey;

  UserService userService = UserService();

  @override
  void initState() {
    super.initState();
    forgotPasswordFormKey = GlobalKey<FormState>();
    scaffoldKey = GlobalKey<ScaffoldState>();
  }

  void resetPassword() {
    FocusScope.of(context).unfocus();
    if (forgotPasswordFormKey!.currentState!.validate()) {
      forgotPasswordFormKey!.currentState!.save();
      userService.resetPassword(appUser).then((onVal) {
        CommonUtils.showSnackBar(
          context,
          "Reset link sent to " + appUser.email!,
        );
        Navigator.pop(context, true);
      }).catchError((onError) {
        if (onError.toString().contains("no user record")) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("User not found"),
            backgroundColor: Colors.red,
          ));
        } else if (onError.toString().contains("internal")) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Something went wrong"),
            backgroundColor: Colors.red,
          ));
        }
      }).whenComplete(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Form(
                key: forgotPasswordFormKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Forgot password?',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    SizedBox(
                      height: 6.0,
                    ),
                    Text(
                      '(Email may end up in junk mail)',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 40.0),
                    TextFormField(
                      textInputAction: TextInputAction.done,
                      keyboardType: TextInputType.emailAddress,
                      onSaved: (input) => appUser.email = input,
                      validator: (input) => !input!.contains('@')
                          ? "Should be a valid Email"
                          : null,
                      decoration: InputDecoration(
                        labelText: "Email",
                        hintText: 'email@gmail.com',
                        prefixIcon: Icon(
                          Icons.alternate_email,
                        ),
                      ),
                    ),
                    const SizedBox(height: 25.0),
                    InkWell(
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        resetPassword();
                      },
                      child: const DefaultButton(
                        content: Text(
                          'Submit',
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            color: Colors.white,
                            fontSize: 16.0,
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        "Back",
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
