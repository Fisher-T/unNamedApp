import 'package:UnNamedApp/Landing.dart';
import 'package:UnNamedApp/Widget/DismissKeyBoard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../../Widget/CustomButtons.dart';
import '../../Models/user.dart';
import '../../Services/UserServices.dart';
import '../../Utilities/CommonUtils.dart';

//import 'VerifyEmailScreen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  GlobalKey<FormState>? registerFormKey = GlobalKey<FormState>();

  late User user;
  AppUser? appUser = AppUser();
  UserService userService = UserService();

  final _pageController = PageController();
  static int pageCount = 5;
  bool isLastPage = false;
  bool isVisible = false;
  bool isLoading = false;
  bool _hidePassword = true;
  bool _hideConPassword = true;

  //--------------------------------------------------------------------------
  // Validators
  //--------------------------------------------------------------------------
  final validEmail = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@");
  final validUppercase = RegExp(r'(?=.?[A-Z])');
  final validLowercase = RegExp(r'(?=.?[a-z])');
  final validNumber = RegExp(r'(?=.?[0-9])');
  final validSymbol = RegExp(r'(?=.?[!@#$&~.])');

  //--------------------------------------------------------------------------
  // FocusNodes
  //--------------------------------------------------------------------------
  final _usernameFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  final _firstNameFocusNode = FocusNode();
  final _lastNameFocusNode = FocusNode();
  final _mobileNumberFocusNode = FocusNode();
  final _workNumberFocusNode = FocusNode();
  final _companyNameFocusNode = FocusNode();
  final _companyPositionFocusNode = FocusNode();

  //--------------------------------------------------------------------------
  // TextEditingControllers
  //--------------------------------------------------------------------------
  final _usernameTextController = TextEditingController();
  final _passwordTextController = TextEditingController();
  final _confirmPasswordTextController = TextEditingController();

  final _firstNameTextController = TextEditingController();
  final _lastNameTextController = TextEditingController();
  final _mobileNumberTextController = TextEditingController();
  final _workNumberTextController = TextEditingController();
  final _companyNameTextController = TextEditingController();
  final _companyPositionTextController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Uuid uuid = Uuid();
    appUser!.subscriptionId = uuid.v4();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DismissKeyboard(
      child: Form(
        key: registerFormKey,
        child: Scaffold(
          body: Container(
            padding: const EdgeInsets.only(bottom: 80),
            child: PageView(
              physics: NeverScrollableScrollPhysics(),
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => isLastPage = index == pageCount - 1);
              },
              children: [
                //----------------------------------------------------------------------------
                // SignUp Page 1
                //----------------------------------------------------------------------------
                SingleChildScrollView(
                  child: Column(
                    children: [
                      //----------------------------------------------------------
                      // Back Button
                      //----------------------------------------------------------
                      CustomBackNavigatorButton(),
                      //----------------------------------------------------------
                      // Heading Text
                      //----------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 15),
                        child: RichText(
                          softWrap: true,
                          textScaleFactor: 1,
                          text: TextSpan(
                            style: Theme.of(context).textTheme.displayLarge,
                            children: [
                              TextSpan(
                                text: 'Let',
                              ),
                              TextSpan(
                                text: '\'',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSecondary),
                              ),
                              TextSpan(
                                text: 's ',
                              ),
                              TextSpan(
                                text: 'Get You ',
                              ),
                              TextSpan(
                                text: 'Setup',
                              ),
                              TextSpan(
                                text: '...',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                      //----------------------------------------------------------
                      // Subtitle Text
                      //----------------------------------------------------------
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                            'We\'ll help you create a new account in a few easy steps, press NEXT to continue',
                            style: Theme.of(context).textTheme.displaySmall),
                      ),
                      //----------------------------------------------------------
                      // OR Divider
                      //----------------------------------------------------------
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(
                      //       vertical: 20, horizontal: 10),
                      //   child: Row(
                      //     children: [
                      //       Expanded(
                      //         child: Divider(
                      //           thickness: 1.5,
                      //           endIndent: 10,
                      //           color: Theme.of(context).colorScheme.onPrimary,
                      //         ),
                      //       ),
                      //       Text(
                      //         "OR",
                      //         textAlign: TextAlign.center,
                      //         style: Theme.of(context).textTheme.subtitle2,
                      //       ),
                      //       Expanded(
                      //         child: Divider(
                      //           thickness: 1.5,
                      //           indent: 10,
                      //           color: Theme.of(context).colorScheme.onPrimary,
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      // TODO: Get Working For Later Version
                      //----------------------------------------------------------
                      // Login With Social Media
                      //----------------------------------------------------------
                      // Padding(
                      //   padding:
                      //       const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
                      //   child: ElevatedButton.icon(
                      //       style: ElevatedButton.styleFrom(
                      //           primary: Theme.of(context).colorScheme.onPrimary,
                      //           onPrimary: Theme.of(context).colorScheme.secondary,
                      //           minimumSize: Size(double.infinity, 50)),
                      //       onPressed: () {},
                      //       icon: FaIcon(FontAwesomeIcons.linkedin),
                      //       label: Text('Sign in with LinkedIn')),
                      // ),
                      // Padding(
                      //   padding:
                      //       const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
                      //   child: ElevatedButton.icon(
                      //     style: ElevatedButton.styleFrom(
                      //         primary: Theme.of(context).colorScheme.onPrimary,
                      //         onPrimary: Theme.of(context).colorScheme.secondary,
                      //         minimumSize: Size(double.infinity, 50)),
                      //     onPressed: () {},
                      //     icon: FaIcon(FontAwesomeIcons.google),
                      //     label: Text('Sign in with Google'),
                      //   ),
                      // ),
                      // Padding(
                      //   padding:
                      //       const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
                      //   child: ElevatedButton.icon(
                      //       style: ElevatedButton.styleFrom(
                      //           primary: Theme.of(context).colorScheme.onPrimary,
                      //           onPrimary: Theme.of(context).colorScheme.secondary,
                      //           minimumSize: Size(double.infinity, 50)),
                      //       onPressed: () {},
                      //       icon: FaIcon(FontAwesomeIcons.facebook),
                      //       label: Text('Sign in with Facebook')),
                      // ),
                    ],
                  ),
                ),
                //----------------------------------------------------------------------------
                // SignUp Page 2 - Username and Password
                //----------------------------------------------------------------------------
                SingleChildScrollView(
                  child: Column(
                    children: [
                      //----------------------------------------------------------
                      // Back Button
                      //----------------------------------------------------------
                      CustomBackNavigatorButton(
                        pageController: _pageController,
                      ),
                      //----------------------------------------------------------
                      // Heading Text
                      //----------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 15),
                        child: FittedBox(
                          child: RichText(
                            softWrap: true,
                            textScaleFactor: 1,
                            text: TextSpan(
                              style: Theme.of(context).textTheme.displayLarge,
                              children: [
                                TextSpan(
                                  text: 'Account ',
                                ),
                                TextSpan(
                                  text: 'Setup',
                                ),
                                TextSpan(
                                  text: '...',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSecondary),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      //--------------------------------------------------------
                      // Subtitle Text
                      //--------------------------------------------------------
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'Let\'s start by getting your account information',
                          style: Theme.of(context).textTheme.displaySmall,
                          softWrap: true,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      //--------------------------------------------------------
                      // Textfields Start
                      //--------------------------------------------------------
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                      ),
                      //--------------------------------------------------------
                      // Email
                      //--------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 20,
                        ),
                        child: TextFormField(
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.emailAddress,
                          controller: _usernameTextController,
                          focusNode: _usernameFocusNode,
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
                      ),
                      //--------------------------------------------------------
                      // Password
                      //--------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 20,
                        ),
                        child: TextFormField(
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.text,
                          controller: _passwordTextController,
                          focusNode: _passwordFocusNode,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(' ')
                          ],
                          onFieldSubmitted: (v) {
                            FocusScope.of(context)
                                .requestFocus(_confirmPasswordFocusNode);
                          },
                          validator: (input) {
                            var ctr = 0;
                            var msg = 'Password Missing a ';

                            if (input!.isEmpty) {
                              return 'Please Enter a Password';
                            }
                            if (input.length < 8) {
                              return 'Password have a length of at least 8';
                            }
                            if (!validLowercase.hasMatch(input.toString()) &&
                                !validUppercase.hasMatch(input.toString())) {
                              msg += 'Lower and Uppercase Letter';
                              ctr++;
                            } else {
                              if (!validLowercase.hasMatch(input.toString())) {
                                msg += 'Lowercase Letter';
                                ctr++;
                              }
                              if (!validUppercase.hasMatch(input.toString())) {
                                if (ctr > 0) {
                                  msg += ', ';
                                }
                                msg += 'Uppercase Letter';
                                ctr++;
                              }
                            }
                            if (!validNumber.hasMatch(input.toString())) {
                              if (ctr > 0) {
                                msg += ', ';
                              }
                              msg += 'Number';
                              ctr++;
                            }
                            if (!validSymbol.hasMatch(input.toString())) {
                              if (ctr > 0) {
                                msg += ', ';
                              }
                              msg += 'Symbol';
                              ctr++;
                            }

                            if (ctr > 0) {
                              return msg;
                            } else {
                              return null;
                            }
                          },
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
                      ),
                      //--------------------------------------------------------
                      // Confirm Password
                      //--------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 20,
                        ),
                        child: TextFormField(
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.text,
                          controller: _confirmPasswordTextController,
                          focusNode: _confirmPasswordFocusNode,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(' ')
                          ],
                          validator: (input) {
                            if (input!.isEmpty) {
                              return 'Please Enter a Password';
                            }
                            if (input != _passwordTextController.text) {
                              return 'Password does not match';
                            }
                            return null;
                          },
                          obscureText: _hideConPassword,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            hintText: '••••••••••••',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: Material(
                              color: Colors.transparent,
                              child: IconButton(
                                splashRadius: 20.0,
                                onPressed: () {
                                  setState(() {
                                    _hideConPassword = !_hideConPassword;
                                  });
                                },
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withAlpha(80),
                                icon: Icon(
                                  _hideConPassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                //----------------------------------------------------------------------------
                // SignUp Page 3 - User Information
                //----------------------------------------------------------------------------
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      //--------------------------------------------------------
                      // Back Button
                      //--------------------------------------------------------
                      CustomBackNavigatorButton(
                        pageController: _pageController,
                      ),
                      //----------------------------------------------------------
                      // Heading Text
                      //----------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 15),
                        child: RichText(
                          softWrap: true,
                          text: TextSpan(
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(fontSize: 52),
                            children: [
                              TextSpan(
                                text: 'Personal ',
                              ),
                              TextSpan(
                                text: 'Information',
                              ),
                              TextSpan(
                                text: '...',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                      //----------------------------------------------------------
                      // Subtitle Text
                      //----------------------------------------------------------
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                            'We\'ll need some personal information in order to help fill out your business card',
                            style: Theme.of(context).textTheme.displaySmall),
                      ),
                      Padding(padding: EdgeInsets.symmetric(vertical: 10)),
                      //--------------------------------------------------------
                      // First Name
                      //--------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 20,
                        ),
                        child: TextFormField(
                          textInputAction: TextInputAction.next,
                          controller: _firstNameTextController,
                          focusNode: _firstNameFocusNode,
                          keyboardType: TextInputType.name,
                          onTap: () => FocusScope.of(context).hasPrimaryFocus,
                          onFieldSubmitted: (v) {
                            FocusScope.of(context)
                                .requestFocus(_lastNameFocusNode);
                          },
                          onSaved: (input) => appUser?.firstName = input,
                          validator: (input) =>
                              input == '' ? "First name cannot be empty" : null,
                          onChanged: (input) {
                            setState(() => appUser?.firstName = input);
                          },
                          decoration: const InputDecoration(
                            labelText: "First Name",
                            hintText: 'John',
                            prefixIcon: Icon(
                              Icons.person,
                            ),
                          ),
                        ),
                      ),
                      //--------------------------------------------------------
                      // Last Name
                      //--------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 20,
                        ),
                        child: TextFormField(
                          textInputAction: TextInputAction.next,
                          controller: _lastNameTextController,
                          focusNode: _lastNameFocusNode,
                          keyboardType: TextInputType.name,
                          onFieldSubmitted: (v) {
                            FocusScope.of(context)
                                .requestFocus(_mobileNumberFocusNode);
                          },
                          validator: (input) =>
                              input == '' ? "Last name cannot be empty" : null,
                          onChanged: (input) {
                            setState(() => appUser?.lastName = input);
                          },
                          onSaved: (input) => appUser?.lastName = input,
                          decoration: const InputDecoration(
                            labelText: "Last Name",
                            hintText: 'Smith',
                            prefixIcon: Icon(
                              Icons.person,
                            ),
                          ),
                        ),
                      ),
                      //--------------------------------------------------------
                      // Phone Number
                      //--------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 20,
                        ),
                        child: TextFormField(
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          textInputAction: TextInputAction.next,
                          controller: _mobileNumberTextController,
                          focusNode: _mobileNumberFocusNode,
                          keyboardType: TextInputType.phone,
                          onFieldSubmitted: (v) {
                            FocusScope.of(context)
                                .requestFocus(_workNumberFocusNode);
                          },
                          validator: (input) => input == ''
                              ? "Mobile Number cannot be empty"
                              : null,
                          onChanged: (input) {
                            setState(() => appUser?.mobileNumber = input);
                          },
                          onSaved: (input) => appUser!.mobileNumber = input,
                          decoration: const InputDecoration(
                            labelText: "Mobile Number",
                            hintText: '1234561111',
                            prefixIcon: Icon(
                              Icons.phone_android_rounded,
                            ),
                          ),
                        ),
                      ),
                      //--------------------------------------------------------
                      // Work Number
                      //--------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 20,
                        ),
                        child: TextFormField(
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          textInputAction: TextInputAction.done,
                          controller: _workNumberTextController,
                          focusNode: _workNumberFocusNode,
                          keyboardType: TextInputType.phone,
                          onChanged: (input) {
                            setState(() => appUser?.workNumber = input);
                          },
                          onSaved: (input) => appUser!.workNumber = input,
                          decoration: const InputDecoration(
                            labelText: "Work Number (Optional)",
                            hintText: '1234561111',
                            prefixIcon: Icon(
                              Icons.phone,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                //----------------------------------------------------------------------------
                // SignUp Page 4 - Company Information
                //----------------------------------------------------------------------------
                SingleChildScrollView(
                  child: Column(
                    children: [
                      //------------------------------------------------------------
                      // Back Button
                      //------------------------------------------------------------
                      CustomBackNavigatorButton(
                        pageController: _pageController,
                      ),
                      //----------------------------------------------------------
                      // Heading Text
                      //----------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 15),
                        child: RichText(
                          text: TextSpan(
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(fontSize: 52),
                            children: [
                              TextSpan(
                                text: 'Company ',
                              ),
                              TextSpan(
                                text: 'Information',
                              ),
                              TextSpan(
                                text: '...',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                      //----------------------------------------------------------
                      // Subtitle Text
                      //----------------------------------------------------------
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                            'Next, we\'ll need your company\'s information to finalize your business card. For now we just need your company name',
                            style: Theme.of(context).textTheme.displaySmall),
                      ),
                      Padding(padding: EdgeInsets.symmetric(vertical: 10)),
                      //--------------------------------------------------------
                      // Company Name
                      //--------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 20,
                        ),
                        child: TextFormField(
                          textInputAction: TextInputAction.done,
                          controller: _companyNameTextController,
                          focusNode: _companyNameFocusNode,
                          keyboardType: TextInputType.name,
                          onTap: () => FocusScope.of(context).hasPrimaryFocus,
                          onSaved: (input) => appUser!.companyName = input,
                          validator: (input) => input == ''
                              ? "Company Name cannot be empty"
                              : null,
                          onChanged: (input) {
                            setState(() => appUser?.companyName = input);
                          },
                          decoration: const InputDecoration(
                            labelText: "Company Name",
                            hintText: 'UnNamedApp',
                            prefixIcon: Icon(
                              FontAwesomeIcons.building,
                            ),
                          ),
                        ),
                      ),
                      //--------------------------------------------------------
                      // Company Position
                      //--------------------------------------------------------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 20,
                        ),
                        child: TextFormField(
                          textInputAction: TextInputAction.done,
                          controller: _companyPositionTextController,
                          focusNode: _companyPositionFocusNode,
                          keyboardType: TextInputType.name,
                          onTap: () => FocusScope.of(context).hasPrimaryFocus,
                          onSaved: (input) => appUser!.position = input,
                          validator: (input) => input == ''
                              ? "Company Name cannot be empty"
                              : null,
                          onChanged: (input) {
                            setState(() => appUser?.position = input);
                          },
                          decoration: const InputDecoration(
                            labelText: "Position",
                            hintText: 'Marketing',
                            prefixIcon: Icon(
                              FontAwesomeIcons.idBadge,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                //----------------------------------------------------------------------------
                // SignUp Page 5 - Confirmation
                //----------------------------------------------------------------------------
                SingleChildScrollView(
                  child: Column(
                    children: [
                      //----------------------------------------------------------
                      // Back Button
                      //----------------------------------------------------------
                      CustomBackNavigatorButton(
                        pageController: _pageController,
                      ),
                      // ----------------------------------------------------------
                      // Title Text
                      // ----------------------------------------------------------
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'Thank you for signing up for UnNamedApp',
                          style: Theme.of(context).textTheme.displayLarge,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(padding: EdgeInsets.symmetric(vertical: 10)),
                    ],
                  ),
                )
              ],
            ),
          ),
          //----------------------------------------------------------------------------
          // Bottom Button
          //----------------------------------------------------------------------------
          bottomSheet: isLastPage
              ? TextButton(
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(3),
                    ),
                    backgroundColor: Theme.of(context).colorScheme.onSecondary,
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    minimumSize: const Size.fromHeight(80),
                  ),
                  onPressed: () async {
                    _registerUser();
                  },
                  child: const Text('Get Started'),
                )
              : Container(
                  height: 80,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Row(
                      children: [
                        //------------------------------------------------------
                        // button used to keep page indicator centered
                        //------------------------------------------------------
                        Visibility(
                          visible: isVisible,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: TextButton(
                            onPressed: () => {
                              FocusManager.instance.primaryFocus?.unfocus(),
                              if (registerFormKey!.currentState!.validate())
                                {
                                  _pageController.nextPage(
                                      duration:
                                          const Duration(milliseconds: 500),
                                      curve: Curves.easeInOut),
                                },
                            },
                            child: Text(
                              'NEXT',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge!
                                  .copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary,
                                  ),
                            ),
                          ),
                        ),
                        //------------------------------------------------------
                        // Smooth Page Indicator
                        //------------------------------------------------------
                        Expanded(
                          child: Center(
                            child: SmoothPageIndicator(
                              controller: _pageController,
                              count: pageCount,
                              effect: WormEffect(
                                spacing: 16,
                                dotColor: Colors.black26,
                                activeDotColor:
                                    Theme.of(context).colorScheme.onSecondary,
                              ),
                            ),
                          ),
                        ),
                        //------------------------------------------------------
                        // Next Button
                        //------------------------------------------------------
                        TextButton(
                          onPressed: () => {
                            FocusManager.instance.primaryFocus?.unfocus(),
                            if (registerFormKey!.currentState!.validate())
                              {
                                _pageController.nextPage(
                                    duration: const Duration(milliseconds: 500),
                                    curve: Curves.easeInOut),
                              },
                          },
                          child: Text(
                            'NEXT',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge!
                                .copyWith(
                                  color:
                                      Theme.of(context).colorScheme.onSecondary,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

//----------------------------------------------------------------------------
// Register User Function
//----------------------------------------------------------------------------
  void _registerUser() async {
    FormState? form = registerFormKey?.currentState;
    // appUser?.fcmToken = "TEST";
    appUser?.auth = true;
    FocusScope.of(context).unfocus();
    if (form!.validate()) {
      form.save();
      userService.registerEmail(appUser!, context).then((value) {
        if (value.auth!) {
          debugPrint('push to Verify Email');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Landing(profileId: appUser!.id!),
              // get working before implementation VerifyEmailPageState(),
            ),
          );

          // TODO: GET BETTER ERRORS HANDLERS
        } else {
          CommonUtils.showSnackBar(context, "Registration failed", error: true);
        }
      }).catchError((e) {
        CommonUtils.showSnackBar(context, "Something went wrong", error: true);
      }).whenComplete(() {});
    }
  }
}
