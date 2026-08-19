import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../Models/user.dart';
import '../../Services/UserServices.dart';
import '../Account/ContactAccountScreen.dart';

class ContactTile extends StatefulWidget {
  final dynamic userId;

  const ContactTile(this.userId, {Key? key}) : super(key: key);

  @override
  _ContactTileState createState() => _ContactTileState();
}

class _ContactTileState extends State<ContactTile> {
  AppUser? appUser;

  UserService userService = UserService();

  @override
  void initState() {
    getUser();
    super.initState();
  }

  getUser() async {
    DocumentSnapshot doc = await userService.getUserCollection(widget.userId);

    setState(() {
      appUser = AppUser.fromSnapshot(doc);
    });
    return appUser;
  }

  @override
  Widget build(BuildContext context) {
    double height = 80.0;

    return appUser != null
        ? GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AccountScreen(
                    appUser!.id,
                  ),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.all(6),
              padding: const EdgeInsets.all(10.0),
              width: MediaQuery.of(context).size.width * 0.9,
              height: height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15.0),
                color: Theme.of(context).cardColor,
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10.0,
                    offset: Offset(20.0, 20.0),
                  ),
                ],
              ),
              child: Row(
                children: [
                  //----------------------------------------------------------------
                  // Avatar Picture
                  //----------------------------------------------------------------
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: CircleAvatar(
                      radius: 36.0,
                      backgroundImage: NetworkImage(
                        appUser!.avatarURL.toString(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.56,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        //----------------------------------------------------------
                        // Name
                        //----------------------------------------------------------
                        FittedBox(
                          fit: BoxFit.contain,
                          child: Text(
                            appUser!.fullName!,
                            textScaleFactor: 1.6,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall!
                                .copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondary),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Expanded(
                          child: Text(
                            appUser!.companyName!,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        : Container(
            margin: const EdgeInsets.all(6),
            padding: const EdgeInsets.all(10.0),
            width: MediaQuery.of(context).size.width * 0.9,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15.0),
              color: Theme.of(context).cardColor,
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10.0,
                  offset: Offset(20.0, 20.0),
                ),
              ],
            ),
            child: Center(
              child: CircularProgressIndicator.adaptive(),
            ),
          );
  }
}
