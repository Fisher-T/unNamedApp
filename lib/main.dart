import 'package:UnNamedApp/Services/AdService.dart';
import 'package:UnNamedApp/Services/Providers.dart';
import 'package:UnNamedApp/Utilities/firebase.dart';
import 'package:firebase_core/firebase_core.dart';
import 'Screens/Account/ContactAccountScreen.dart';
import 'firebase_options.dart';
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'Services/Wrapper.dart';
import 'Themes/DefaultLight.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
//ads
  // await AdService().initializePlugin();
// Deep link
  final PendingDynamicLinkData? initialLink =
      await FirebaseDynamicLinks.instance.getInitialLink();

  runApp(
    MultiProvider(
      providers: providers,
      child: Phoenix(
        child: MyApp(
          initialLink: initialLink,
        ),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  final PendingDynamicLinkData? initialLink;
  const MyApp({Key? key, required this.initialLink}) : super(key: key);
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  String? path;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  goToUser() async {
    print('ZZ:// $path.toString()');
    if (path != null)
      Navigator.maybePop(
          context, MaterialPageRoute(builder: (_) => AccountScreen(path)));
  }

  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Resumed is when the app is in the foreground
    final isResumed = state == AppLifecycleState.resumed;
    // Paused is when the app us in the background
    final isBackground = state == AppLifecycleState.paused;
    // Inactive is when the app is not in focus
    final isInactive = state == AppLifecycleState.inactive;
    // Detached is when the app is closed or destroyed
    final isDetached = state == AppLifecycleState.detached;

    if (isResumed) {
      path = widget.initialLink!.link.path;
      WidgetsBinding.instance.addPostFrameCallback((c) => goToUser());
    }
    if (isBackground) {}
    if (isInactive) {}
    if (isDetached) {}
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: defaultLight,
      debugShowCheckedModeBanner: false,
      home: Wrapper(initialLink: widget.initialLink),
    );
  }
}
