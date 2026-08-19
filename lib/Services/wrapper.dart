import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Screens/Account/ContactAccountScreen.dart';
import '/Landing.dart';
import '/Screens/InitialScreen.dart';
import '/Models/user.dart';
import '/Utilities/Firebase.dart';

class Wrapper extends StatefulWidget {
  final PendingDynamicLinkData? initialLink;
  const Wrapper({
    required this.initialLink,
  });

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  String? path;

  @override
  void initState() {
    if (widget.initialLink != null) {
      path = widget.initialLink!.link.path;
      WidgetsBinding.instance.addPostFrameCallback((c) => goToUser());
    }

    super.initState();
  }

  goToUser() async {
    print('ZZ:// $path.toString()');
    if (path != null)
      Navigator.maybePop(
          context, MaterialPageRoute(builder: (_) => AccountScreen(path)));
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AppUser?>(context);
    if (user != null) {
      //TODO: If Statement Does NOT Work Needs to Be Fixed
      return Landing(
        profileId: firebaseAuth.currentUser!.uid,
      );
    } else {
      return InitialScreen();
    }
  }
}
