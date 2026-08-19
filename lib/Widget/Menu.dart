import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:UnNamedApp/Screens/Account/EditProfile.dart';
import 'package:UnNamedApp/Screens/MenuScreens/SettingsPage.dart';

import 'package:flutter/material.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:url_launcher/url_launcher.dart';
// import 'package:package_info_plus/package_info_plus.dart';

import '../Models/user.dart';
import '../Services/UserServices.dart';
import '../Utilities/Firebase.dart';

class Menu extends StatefulWidget {
  final dynamic uid;
  const Menu(this.uid, {Key? key}) : super(key: key);
  @override
  State<Menu> createState() => _MenuState();
}

class _MenuState extends State<Menu> {
  AppUser? appUser;

  final UserService _userService = UserService();

  getCurrentUser() async {
    DocumentSnapshot docSnap = await _userService.getUserCollection(widget.uid);
    if (!mounted) return;
    setState(() {
      appUser = AppUser.fromSnapshot(docSnap);
    });
    return appUser;
  }

  // getBuildData() async {
  //   final PackageInfo packageInfo = await PackageInfo.fromPlatform();
  //   late String? _versionNumber;
  //   if (mounted) {
  //     setState(() {
  //       _versionNumber = packageInfo.version;
  //     });
  //   }
  // }

  String? fullName, email, avatar;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // getBuildData();
    getCurrentUser();
  }

  Uri privacyPolicy = Uri(
    scheme: 'https',
    host: 'UnNamedApp.com',
    path: 'privacy-policy/',
  );

  @override
  Widget build(BuildContext context) {
    fullName = appUser?.fullName == null ? 'UnKnown' : appUser?.fullName;
    email = appUser?.email == null ? 'UnKnown' : appUser?.email;
    avatar = appUser?.avatarURL;
    return Container(
      width: MediaQuery.of(context).size.width * 0.6,
      child: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
              ),
              currentAccountPicture: appUser?.avatarURL == null ||
                      appUser?.avatarURL.toString() == ''
                  ? CircleAvatar(
                      backgroundImage:
                          AssetImage('assets/Images/default-avatar.png'),
                    )
                  : CircleAvatar(
                      backgroundImage: NetworkImage(avatar!),
                    ),
              accountName: Text(fullName!),
              accountEmail: Text(email!),
            ),
            ListTile(
              leading: Icon(Icons.edit),
              title: Text('Edit Information'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => EditProfileScreen(),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.feedback),
              title: Text('Feedback'),
              onTap: send,
            ),
            // ListTile(
            //   leading: Icon(Icons.monetization_on),
            //   title: Text('Subscriptions'),
            //   onTap: () => context.goNamed('Subscription'),
            // ),

            Padding(padding: EdgeInsets.only(top: 40)),
            Padding(
              padding: EdgeInsets.only(top: 15),
            ),
            Divider(
              height: 1,
              thickness: 1,
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Settings'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => SettingsPage(),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.privacy_tip_rounded),
              title: Text('Privacy Policy'),
              onTap: () => launchUrl(privacyPolicy),
            ),

            ListTile(
              leading: Icon(Icons.logout),
              title: Text('Logout'),
              onTap: () => _showAlertDialog(context),
            ),
            // TODO: figure out a better implemtation
            // Expanded(
            //   child: Align(
            //     alignment: Alignment.bottomCenter,
            //     child: Text(_versionNumber),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  // Creates a pop up for the logout feature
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
          title: const Text("CONFIRM"),
          titleTextStyle: Theme.of(context).textTheme.titleMedium,
          content: const Text("Are you sure you would like to logout?"),
          contentTextStyle: Theme.of(context).textTheme.titleSmall,
          actions: [
            TextButton(
              child: Text(
                "Continue",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSecondary,
                ),
              ),
              onPressed: () async {
                Phoenix.rebirth(context);
                await firebaseAuth.signOut();
              },
            ),
            TextButton(
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      },
    );
  }

  Future<void> send() async {
    final Email email = Email(
      subject: 'Feedback',
      recipients: ['troyfisher@hotmail.com'],
    );

    String platformResponse;

    try {
      await FlutterEmailSender.send(email);
      platformResponse = 'success';
    } catch (error) {
      platformResponse = error.toString();
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(platformResponse),
      ),
    );
  }
}
