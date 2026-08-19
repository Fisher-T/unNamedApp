import 'package:flutter/material.dart';
import 'package:fast_contacts/fast_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

class PhoneContactScreen extends StatefulWidget {
  const PhoneContactScreen({Key? key}) : super(key: key);

  @override
  _PhoneContactScreenState createState() => _PhoneContactScreenState();
}

class _PhoneContactScreenState extends State<PhoneContactScreen> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text("Contact List"),
        ),
        body: Container(
          height: double.infinity,
          child: FutureBuilder(
            future: getContacts(),
            builder: (context, AsyncSnapshot snapshot) {
              if (snapshot.data == null) {
                return const Center(
                  child:
                      SizedBox(height: 50, child: CircularProgressIndicator()),
                );
              }
              return ListView.builder(
                itemCount: snapshot.data.length,
                itemBuilder: (context, index) {
                  Contact contact = snapshot.data[index];
                  return GestureDetector(
                    onTap: () async {
                      sendMessageToContact(contact);
                    },
                    child: Column(children: [
                      ListTile(
                        leading: const CircleAvatar(
                          radius: 20,
                          child: Icon(Icons.person),
                        ),
                        title: Text(contact.displayName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (contact.phones.isNotEmpty)
                              Text("Phone Number: " +
                                  extractNumericPart(
                                      contact.phones[0].toString()))
                          ],
                        ),
                      ),
                      const Divider()
                    ]),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Future<List<Contact>> getContacts() async {
    bool isGranted = await Permission.contacts.status.isGranted;
    if (!isGranted) {
      isGranted = await Permission.contacts.request().isGranted;
    }
    if (isGranted) {
      try {
        final contacts = await FastContacts.getAllContacts();
        return contacts;
      } catch (e) {
        print("Error while retrieving contacts: $e");
        return [];
      }
    }
    return [];
  }

  String extractNumericPart(String input) {
    String numericPart = input.replaceAll(RegExp(r'[^0-9]'), '');

    // Add a space after the first digit if the total length is 11
    if (numericPart.length == 11) {
      numericPart =
          numericPart.substring(0, 1) + '+ ' + numericPart.substring(1);
    }

    return numericPart;
  }

  void sendMessageToContact(Contact contact) async {
    String phoneNumber =
        contact.phones.isNotEmpty ? contact.phones[0].toString() ?? '' : '';
    phoneNumber = phoneNumber.replaceAll(RegExp(r'\D'), '');

    // Set the message you want to include
    String message =
        "Please accept my digital business card! I've just started using UnNamedApp, and it's a game-changer for networking. Download UnNamedApp for Free At https://UnNamedApp.com/";

    // Create the URI with the phone number and message
    final Uri uri = Uri(
        scheme: 'sms', path: phoneNumber, queryParameters: {'body': message});

    try {
      await launchUrl(uri);
    } catch (e) {
      print('Could not launch messaging app: $e');
      // Handle the error as needed
    }
  }
}
