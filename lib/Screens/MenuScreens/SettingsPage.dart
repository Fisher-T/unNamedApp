import 'dart:io';

import 'package:UnNamedApp/Utilities/CommonUtils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:UnNamedApp/Models/user.dart';
import 'package:UnNamedApp/Services/UserServices.dart';
import 'package:UnNamedApp/Utilities/firebase.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  AppUser? appUser;
  final UserService _userService = UserService();
  final FirebaseAuth _firebase = FirebaseAuth.instance;
  bool _hidePassword = true;

  getCurrentUser() async {
    DocumentSnapshot docSnap =
        await _userService.getUserCollection(firebaseAuth.currentUser!.uid);

    setState(() {
      appUser = AppUser.fromSnapshot(docSnap);
    });
    return appUser;
  }

  @override
  void initState() {
    getCurrentUser();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Platform.isAndroid
        ? Scaffold(
            appBar: AppBar(title: Text('Settings')),
            body: Column(
              children: [
                TextButton(
                  child: Text(
                    'Request Account Deletion',
                    style: TextStyle(
                        color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () => _showAlertDialog(context),
                ),
              ],
            ),
          )
        : CupertinoPageScaffold(
            navigationBar: CupertinoNavigationBar(
              leading: CupertinoNavigationBarBackButton(
                color: Theme.of(context).colorScheme.onSecondary,
                previousPageTitle: 'Back',
              ),
              middle: Text('Settings'),
            ),
            child: SafeArea(
              child: Scaffold(
                body: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: CupertinoButton(
                        pressedOpacity: 0.4,
                        child: Text(
                          'Request Account Deletion',
                          style: TextStyle(
                              color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () => _showAlertDialog(context),
                      ),
                    ),
                    Spacer()
                  ],
                ),
              ),
            ),
          );
  }

  _showAlertDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.secondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(20),
            ),
            side: BorderSide(
              color: Theme.of(context).colorScheme.onSecondary,
              width: 5,
              style: BorderStyle.solid,
            ),
          ),
          title: const Text("DELETE ?"),
          titleTextStyle: Theme.of(context).textTheme.titleMedium,
          content: const Text(
              "Please note that this action is irreversible, Continue?"),
          contentTextStyle: Theme.of(context).textTheme.titleSmall,
          actions: [
            TextButton(
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              child: Text(
                "Confirm",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                _secondShowAlertDialog(context);
              },
            ),
          ],
        );
      },
    );
  }

  _secondShowAlertDialog(BuildContext context) async {
    String usrEmail = firebaseAuth.currentUser!.email!;
    TextEditingController usrPassword = TextEditingController();
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.secondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(20),
            ),
            side: BorderSide(
              color: Theme.of(context).colorScheme.onSecondary,
              width: 5,
              style: BorderStyle.solid,
            ),
          ),
          title: const Text("'Enter Password, to Complete'"),
          titleTextStyle: Theme.of(context).textTheme.titleMedium,
          //--------------------------------------------------------------------
          // Password Text field
          //--------------------------------------------------------------------

          content: TextFormField(
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.text,
            inputFormatters: [FilteringTextInputFormatter.deny(' ')],
            onChanged: (input) {
              setState(() => usrPassword.text = input);
            },
            onSaved: (input) {
              setState(() => usrPassword.text = input!);
            },
            obscureText: _hidePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: '••••••••••••',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              // suffixIcon: Material(
              //   color: Colors.transparent,
              //   child: IconButton(
              //     splashRadius: 20.0,
              //     onPressed: () {
              //       setState(() {
              //         _hidePassword = !_hidePassword;
              //       });
              //     },
              //     color: Theme.of(context).colorScheme.primary.withAlpha(80),
              //     icon: Icon(
              //       _hidePassword ? Icons.visibility_off : Icons.visibility,
              //     ),
              //   ),
              // ),
            ),
          ),

          contentTextStyle: Theme.of(context).textTheme.titleSmall,
          actions: [
            TextButton(
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              child: Text(
                "Confirm",
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
              onPressed: () =>
                  startDeleteProcess(context, usrEmail, usrPassword.text),
            ),
          ],
        );
      },
    );
  }

//TODO: Figure out how to delete from subcolloections
  Future startDeleteProcess(
      BuildContext context, String email, String? password) async {
    final uid = appUser!.userId;
    final defaultAvatar =
        'https://firebasestorage.googleapis.com/v0/b/UnNamedApp-799d1.appspot.com/o/Avatars%2Fdefault-profile.jpg?alt=media&token=7e45655d-c208-4daa-a418-6b90326ff67d';

    try {
      // Tries to Login
      User? _user = (await _firebase.signInWithEmailAndPassword(
        email: email,
        password: password!,
      ))
          .user;

      if (_user != null) {
        // Deletes the Users Images
        if (appUser!.avatarURL != defaultAvatar) {
          debugPrint('Avatar Delete Ran');
          await avatarStorage.child('$uid.png').delete();
        }
        if (appUser!.companyLogo != "") {
          debugPrint('Logo Delete Ran');
          await logoStorage.child('$uid.png').delete();
        }
        if (appUser!.backgroundImage != "") {
          debugPrint('BackGround Delete Ran');
          await backgroundStorage.child('$uid.png').delete();
        }
        //Updates the User Information
        appUser!.email = ' ';
        appUser!.firstName = '[Deleted';
        appUser!.lastName = 'User]';
        appUser!.companyName = ' ';
        appUser!.position = ' ';
        appUser!.mobileNumber = ' ';
        appUser!.workNumber = ' ';
        appUser!.avatarURL = '';
        appUser!.backgroundImage = '';
        appUser!.companyLogo = '';
        appUser!.auth = false;
        _userService.updateUser(appUser!);
        await firebaseAuth.currentUser!.delete();
        Phoenix.rebirth(context);
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        CommonUtils.showSnackBar(
          context,
          'Wrong Password, Please Try Again',
          error: true,
        );
      }
      if (e.code == 'invalid-email') {
        CommonUtils.showSnackBar(
          context,
          'Invalid Email, Please Contact Support',
          error: true,
        );
      }
      if (e.code == 'user-disabled') {
        CommonUtils.showSnackBar(
          context,
          'This User is Disabled, Please Contact Support',
          error: true,
        );
      }
      if (e.code == 'user-not-found') {
        CommonUtils.showSnackBar(
          context,
          'Cannot Find User, Please Contact Support',
          error: true,
        );
      }
    }
  }
}
