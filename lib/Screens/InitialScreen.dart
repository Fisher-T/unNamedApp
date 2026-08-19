import 'package:UnNamedApp/Screens/Authentication/LoginScreen.dart';
import 'package:UnNamedApp/Screens/Authentication/SignUpScreen.dart';
import 'package:flutter/material.dart';

class InitialScreen extends StatefulWidget {
  @override
  _InitialScreenState createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          //--------------------------------------------------------------------
          //Title
          //--------------------------------------------------------------------
          Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height * 0.4,
            padding: EdgeInsets.only(
              top: 40,
              left: 5,
              right: 5,
            ),
            child: FittedBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Hello',
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        'There Let',
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      Text(
                        '\'',
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                              color: Theme.of(context).colorScheme.onSecondary,
                            ),
                      ),
                      Text(
                        's',
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        'Connect',
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      Text(
                        '...',
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                              color: Theme.of(context).colorScheme.onSecondary,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.6,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                //----------------------------------------------------------------------------
                // SignUp Button
                //----------------------------------------------------------------------------
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20.0,
                  ),
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SignUpScreen(),
                      ),
                    ),
                    child: Text(
                      'New to UnNamedApp? - Register now!',
                    ),
                  ),
                ),
                //----------------------------------------------------------------------------
                // OR Divider
                //----------------------------------------------------------------------------
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        thickness: 1.5,
                        endIndent: 10,
                        color: Theme.of(context).colorScheme.onSecondary,
                      ),
                    ),
                    Text(
                      "OR",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    Expanded(
                      child: Divider(
                        thickness: 1.5,
                        indent: 10,
                        color: Theme.of(context).colorScheme.onSecondary,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(top: 10),
                ),

                //----------------------------------------------------------------------------
                // Login Button
                //----------------------------------------------------------------------------
                Padding(
                  padding: const EdgeInsets.only(
                    top: 15,
                    bottom: 20,
                  ),
                  child: FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'Already have an Account?',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SizedBox(
                          width: 5.0,
                        ),
                        InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LoginScreen(),
                            ),
                          ),
                          child: Text(
                            'Login',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
