import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../Models/notification.dart';
import '../Account/ContactAccountScreen.dart';
import '../../Utilities/Firebase.dart';

class NotificationItems extends StatefulWidget {
  final NotificationsModel? activity;

  const NotificationItems({Key? key, this.activity}) : super(key: key);

  @override
  _NotificationItemsState createState() => _NotificationItemsState();
}

class _NotificationItemsState extends State<NotificationItems> {
  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ObjectKey("${widget.activity}"),
      background: stackBehindDismiss(),
      direction: DismissDirection.endToStart,
      onDismissed: (v) {
        delete();
      },
      child: Column(
        children: [
          ListTile(
            onTap: () {
              if (widget.activity!.type == "contactRequestSent" ||
                  widget.activity!.type == "contactRequestAccepted") {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) =>
                          AccountScreen(widget.activity!.userId.toString())),
                );
              }
            },
            leading: widget.activity!.avatarURL.toString() == ''
                ? CircleAvatar(
                    radius: 25.0,
                    backgroundImage:
                        AssetImage('assets/Images/default-avatar.png'),
                  )
                : CircleAvatar(
                    radius: 25.0,
                    backgroundImage:
                        NetworkImage(widget.activity!.avatarURL.toString()),
                  ),
            title: RichText(
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 12.0,
                ),
                children: [
                  TextSpan(
                    text: '${widget.activity!.fullName} ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: buildTextConfiguration(),
                  ),
                ],
              ),
            ),
            subtitle: Text(
              timeago.format(
                widget.activity!.createdAt!.toDate(),
              ),
              style: TextStyle(
                  fontSize: 10.0,
                  color: Theme.of(context).colorScheme.onPrimary),
            ),
          ),
          const Divider(),
        ],
      ),
    );
  }

  Widget stackBehindDismiss() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20.0),
      color: Colors.red,
      child: const Icon(
        Icons.delete,
        color: Colors.white,
      ),
    );
  }

  delete() {
    notificationsRef
        .doc(firebaseAuth.currentUser!.uid)
        .collection('Notifications')
        .doc(widget.activity!.userId)
        .get()
        .then((doc) => {
              if (doc.exists)
                {
                  doc.reference.delete(),
                }
            });
  }

  buildTextConfiguration() {
    if (widget.activity!.type == "contactRequestSent") {
      return "sent you a contact request";
    } else if (widget.activity!.type == "contactRequestAccepted") {
      return "accepted your contact request";
    } else {
      return "Error: Unknown type '${widget.activity!.type}'";
    }
  }
}
