import 'package:UnNamedApp/Landing.dart';
import 'package:UnNamedApp/Utilities/firebase.dart';
import 'package:UnNamedApp/Widget/DismissKeyBoard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Models/user.dart';
import '../../Services/UserServices.dart';
import '../../Utilities/CommonUtils.dart';
import '../../Widget/DefaultButton.dart';
import 'ForgotPasswordScreen.dart';
import 'SignUpScreen.dart';
import 'dev_signup.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginScreen> {
  GlobalKey<FormState>? loginFormKey = GlobalKey<FormState>();
  bool _hidePassword = true;

  AppUser? appUser = AppUser();
  final UserService _userService = UserService();

  //--------------------------------------------------------------------------
  // Validators
  //--------------------------------------------------------------------------
  final validEmail = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@");

  //--------------------------------------------------------------------------
  // Text Editing Controllers
  //--------------------------------------------------------------------------
  final _emailTextController = TextEditingController();
  final _passwordTextController = TextEditingController();

  //--------------------------------------------------------------------------
  // Focus Nodes
  //--------------------------------------------------------------------------
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  late FocusScopeNode currentFocus;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    //checkUserAuth();
  }

  @override
  Widget build(BuildContext context) {
    return DismissKeyboard(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(30.0),
                child: Form(
                  key: loginFormKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      //--------------------------------------------------------
                      // Header Text
                      //--------------------------------------------------------
                      Text(
                        "Welcome back!",
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: 40.0),
                      //--------------------------------------------------------
                      // Email
                      //--------------------------------------------------------
                      TextFormField(
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        controller: _emailTextController,
                        focusNode: _emailFocusNode,
                        onTap: () => FocusScope.of(context).hasPrimaryFocus,
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(' ')
                        ],
                        onFieldSubmitted: (v) {
                          FocusScope.of(context)
                              .requestFocus(_passwordFocusNode);
                        },
                        validator: (value) {
                          if (value == '') {
                            return 'Username cannot be empty';
                          }
                          if (!validEmail.hasMatch(value
                              .toString()
                              .toLowerCase()
                              .replaceAll(' ', ''))) {
                            return 'Username Must be an Email';
                          }
                          return null;
                        },
                        onChanged: (input) {
                          setState(() => appUser?.email =
                              input.toLowerCase().replaceAll(' ', ''));
                        },
                        onSaved: (input) => appUser?.email = input,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          hintText: 'support@rogueapp.ca',
                          prefixIcon: Icon(Icons.alternate_email),
                        ),
                      ),
                      const SizedBox(height: 15.0),
                      //--------------------------------------------------------
                      // Password
                      //--------------------------------------------------------
                      TextFormField(
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.text,
                        controller: _passwordTextController,
                        focusNode: _passwordFocusNode,
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(' ')
                        ],
                        onChanged: (input) {
                          setState(() => appUser?.password = input);
                        },
                        onSaved: (input) => appUser?.password = input,
                        obscureText: _hidePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          hintText: '••••••••••••',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: Material(
                            color: Colors.transparent,
                            child: IconButton(
                              splashRadius: 20.0,
                              onPressed: () {
                                setState(() {
                                  _hidePassword = !_hidePassword;
                                });
                              },
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withAlpha(80),
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 25.0),
                      //--------------------------------------------------------
                      // Login Button
                      //--------------------------------------------------------
                      InkWell(
                        onTap: loginUser,
                        child: DefaultButton(
                          content: Text(
                            'Login',
                            style: TextStyle(
                              fontFamily: 'Montserrat',
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30.0),
                      //--------------------------------------------------------
                      // Forgot Password Button
                      //--------------------------------------------------------
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ForgotPasswordScreen(),
                            ),
                          );
                        },
                        child: Text(
                          "Forgot password?",
                        ),
                      ),
                      //--------------------------------------------------------
                      // Don't Have an Account Button
                      //--------------------------------------------------------
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SignUpScreen(),
                            ),
                          );
                        },
                        child: Text(
                          "I don't have an account",
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  //----------------------------------------------------------------------------
  // Login Function
  //----------------------------------------------------------------------------
  void loginUser() async {
    FormState? form = loginFormKey?.currentState;
    FocusScope.of(context).unfocus();
    //--------------------------------------------------------------------------
    // Developer Login/SignUp
    //--------------------------------------------------------------------------
    if (_passwordTextController.text == "cookies" &&
        _emailTextController.text == 'devmode') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const DevSignUpScreen(),
        ),
      );
    }
    //--------------------------------------------------------------------------
    if (form!.validate()) {
      form.save();
      _userService.loginEmail(appUser, context).then((value) {
        if (!mounted) return;
        if (value.auth!) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => Landing(profileId: firebaseAuth.currentUser!.uid),
            ),
          );
        } else {
          CommonUtils.showSnackBar(context, "Login failed", error: true);
        }
      }).catchError((e) {
        CommonUtils.showSnackBar(
          context,
          "an Error has Occurred",
          error: true,
        );
      }).whenComplete(() {});
    }
  }
}
