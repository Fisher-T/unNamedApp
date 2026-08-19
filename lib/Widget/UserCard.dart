import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';

import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flip_card/flip_card.dart';

import '../Services/AdService.dart';
import '../Services/NotesService.dart';
import '../Widget/DismissKeyBoard.dart';
import '../Models/user.dart';
import '../Services/UserServices.dart';
import '../Utilities/CommonUtils.dart';
import '../Utilities/Firebase.dart';

class UserCard extends StatefulWidget {
  final String id;
  final String fullname;
  final String firstname;
  final String lastname;
  final String position;
  final String company;
  final String mobileNumber;
  final String workNumber;
  final String email;
  final String profilePicture;
  final String backgroundImage;
  final String companyPicture;

  UserCard({
    required this.id,
    required this.fullname,
    required this.firstname,
    required this.lastname,
    required this.position,
    required this.company,
    required this.mobileNumber,
    required this.workNumber,
    required this.email,
    required this.profilePicture,
    required this.backgroundImage,
    required this.companyPicture,
  });

  @override
  State<UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<UserCard> {
  GlobalKey<FlipCardState> cardKey = GlobalKey<FlipCardState>();
  bool doneLoading = false;
  bool _isVisible = false;
  bool _isEnabled = false;
  bool _isNotEditable = true;
  bool _isNotCurrentUser = true;
  String link = '';

  AppUser? appUser;
  final UserService _userService = UserService();
  final NotesService _notesService = NotesService();

  final _companyNameTextController = TextEditingController();
  final _mobileNumTextController = TextEditingController();
  final _workNumTextController = TextEditingController();
  final _emailTextController = TextEditingController();
  final _notesTextController = TextEditingController();

  var chatRoomId;
  var tapPosition; // stores the tap position from the user input

  @override
  void initState() {
    getCurrentUser();
    generateDeepLink();
    fetchNotes();
    super.initState();
    if (widget.email == firebaseAuth.currentUser?.email) {
      setState(() {
        _isNotCurrentUser = false;
      });
    }
    if (widget.companyPicture != '') {
      _isVisible = true;
    }

    _companyNameTextController.text = widget.company;
    _mobileNumTextController.text = widget.mobileNumber;
    _workNumTextController.text = widget.workNumber;
    _emailTextController.text = widget.email;
    _notesTextController.text; // Replace with your default value
    setState(() {
      doneLoading = true;
    });
  }

  getCurrentUser() async {
    DocumentSnapshot docSnap =
        await _userService.getUserCollection(firebaseAuth.currentUser!.uid);

    setState(() {
      appUser = AppUser.fromSnapshot(docSnap);
    });
    return appUser;
  }

  fetchNotes() async {
    try {
      final currentUserId = firebaseAuth.currentUser!.uid.toString();
      final userId = widget.id;

      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('Notes')
          .doc(currentUserId + userId)
          .get();

      if (doc.exists) {
        Map<String, dynamic> userNotes = doc.data() as Map<String, dynamic>;
        String userNote = userNotes['note'];
        String noteUser = userNotes['currentUser']; // Retrieve the 'user' field
        print('TEST TEST ' + userNote + ' This is whos calling it ' + noteUser);
        if (noteUser == currentUserId) _notesTextController.text = userNote;
      } else {
        _notesTextController.text = "No notes found for this user";
      }
    } catch (error) {
      print('Error fetching notes User Service: $error');
      _notesTextController.text = "Start Writing Notes Now";
      throw "Error: Unable to fetch notes";
    }
  }

  generateDeepLink() async {
    String userId = widget.id;
    print('ZZ:// userCard $userId');
    final dynamicLinkParams = DynamicLinkParameters(
        link: Uri.parse('https://UnNamedApp.com/$userId'),
        uriPrefix: 'https://UnNamedApp.page.link',
        androidParameters:
            AndroidParameters(packageName: "ca.rogueapp.UnNamedApp"));
    Uri forLink =
        await FirebaseDynamicLinks.instance.buildLink(dynamicLinkParams);

    setState(() {
      link = forLink.toString();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Sets the width and height of the card based on what user is viewing
    final double _screenWidth = MediaQuery.of(context).size.width;
    final double _screenHeightOfCurrentUser =
        MediaQuery.of(context).size.height * 0.82;
    final double _screenHeightNotOfCurrentUser =
        MediaQuery.of(context).size.height * 0.76;
    // Roundness of the edging on the cards
    final double cardRadius = 20.0;

    return Stack(
      children: [
        DismissKeyboard(
          child: FlipCard(
            key: cardKey,
            flipOnTouch: true,
            front: Card(
              margin: EdgeInsets.all(12.0),
              semanticContainer: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(cardRadius),
              ),
              child: Container(
                width: _screenWidth,
                height: _isNotCurrentUser
                    ? _screenHeightOfCurrentUser
                    : _screenHeightNotOfCurrentUser,
                child: Column(
                  children: [
                    Stack(
                      children: [
                        //-----------------------------------------------------------------
                        // Background Image
                        //-----------------------------------------------------------------
                        Container(
                          alignment: Alignment.topCenter,
                          height: 200.0,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.onSecondary,
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(cardRadius),
                              topRight: Radius.circular(cardRadius),
                            ),
                            image: widget.backgroundImage == ''
                                ? DecorationImage(
                                    fit: BoxFit.cover,
                                    image: AssetImage(
                                        'assets/Images/default-background.png'),
                                  )
                                : DecorationImage(
                                    fit: BoxFit.cover,
                                    image: NetworkImage(widget.backgroundImage),
                                  ),
                          ),
                        ),
                        //--------------------------------------------------------------
                        // Profile Image, Name and Title, Company Logo
                        //--------------------------------------------------------------
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 20.0,
                            left: 12.0,
                            right: 12.0,
                            bottom: 12.0,
                          ),
                          child: Column(
                            children: [
                              IntrinsicHeight(
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    //--------------------------------------------------
                                    // User Profile Picture
                                    //--------------------------------------------------
                                    Container(
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.rectangle,
                                        borderRadius:
                                            BorderRadius.circular(20.0),
                                        image: widget.profilePicture == ''
                                            ? DecorationImage(
                                                fit: BoxFit.cover,
                                                image: AssetImage(
                                                    'assets/Images/default-avatar.png'),
                                              )
                                            : DecorationImage(
                                                fit: BoxFit.cover,
                                                image: NetworkImage(
                                                    widget.profilePicture),
                                              ),
                                      ),
                                    ),
                                    //--------------------------------------------------
                                    // User Name and Title
                                    //--------------------------------------------------
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Wrap(
                                            spacing: 6.0,
                                            runSpacing: 4.0,
                                            alignment: WrapAlignment.center,
                                            children: [
                                              //----------------------------------------
                                              // User First Name
                                              //----------------------------------------
                                              FittedBox(
                                                fit: BoxFit.cover,
                                                child: Text(
                                                  widget.firstname,
                                                  textScaleFactor: 1.4,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge,
                                                ),
                                              ),
                                              //----------------------------------------
                                              // User Last Name
                                              //----------------------------------------
                                              FittedBox(
                                                child: Text(
                                                  widget.lastname,
                                                  textScaleFactor: 1.2,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .headlineMedium,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Divider(
                                            thickness: 2.5,
                                            endIndent: 10,
                                            indent: 10,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSecondary,
                                          ),
                                          //--------------------------------------------
                                          // User Title
                                          //--------------------------------------------
                                          FittedBox(
                                            child: Text(
                                              widget.position,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineSmall,
                                            ),
                                          ),
                                          //--------------------------------------------
                                          // Company Logo
                                          //--------------------------------------------
                                          Visibility(
                                            visible: _isVisible,
                                            maintainSize: true,
                                            maintainAnimation: true,
                                            maintainState: true,
                                            child: Container(
                                              margin: const EdgeInsets.only(
                                                top: 5,
                                              ),
                                              width: 150,
                                              height: 100,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.rectangle,
                                                borderRadius:
                                                    BorderRadius.circular(20.0),
                                                image:
                                                    widget.companyPicture == ''
                                                        ? DecorationImage(
                                                            image: AssetImage(
                                                                'assets/Images/default-background.png'),
                                                          )
                                                        : DecorationImage(
                                                            image: NetworkImage(
                                                                widget
                                                                    .companyPicture),
                                                          ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    //------------------------------------------------------------------
                    // Profile Information
                    //------------------------------------------------------------------
                    Expanded(
                      child: SingleChildScrollView(
                        primary: false,
                        child: Column(
                          children: [
                            _isNotCurrentUser == false
                                ? Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: Text(
                                      '(Tap Card for Sharing)',
                                      style: TextStyle(
                                        color: Colors.black.withOpacity(0.8),
                                      ),
                                    ),
                                  )
                                : Padding(padding: EdgeInsets.zero),

                            // Align(
                            //   alignment: Alignment.topCenter,
                            //   child: Padding(
                            //     padding: const EdgeInsets.all(8.0),
                            //     child: AdService().displayAds(),
                            //   ),
                            // ),
                            //------------------------------------------------------------
                            // Company Information
                            //------------------------------------------------------------
                            Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                //--------------------------------------------------------
                                // Company Name
                                //--------------------------------------------------------
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: TextFormField(
                                    controller: _companyNameTextController,
                                    enabled: false,
                                    decoration: InputDecoration(
                                      labelText: 'Company',
                                      prefixIcon: Padding(
                                        padding: const EdgeInsets.only(
                                            top: 10.0, left: 8.0),
                                        child: FaIcon(
                                          FontAwesomeIcons.solidBuilding,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSecondary,
                                        ),
                                      ),
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                                //--------------------------------------------------------
                                // Mobile #
                                //--------------------------------------------------------
                                GestureDetector(
                                  onLongPress: () => [
                                    if (firebaseAuth.currentUser!.email !=
                                        widget.email)
                                      _mobileNumTextController.text != ""
                                          ? makeCall(
                                              context, widget.mobileNumber)
                                          : null
                                  ],
                                  onTapDown: _storePosition,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: TextFormField(
                                      controller: _mobileNumTextController,
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'Mobile',
                                        prefixIcon: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: FaIcon(
                                            FontAwesomeIcons.mobile,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSecondary,
                                          ),
                                        ),
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ),
                                //--------------------------------------------------------
                                // Work #
                                //--------------------------------------------------------
                                GestureDetector(
                                  onLongPress: () => [
                                    if (firebaseAuth.currentUser!.email !=
                                        widget.email)
                                      _workNumTextController.text != ""
                                          ? makeCall(context, widget.workNumber)
                                          : null
                                  ],
                                  onTapDown: _storePosition,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: TextFormField(
                                      controller: _workNumTextController,
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'Work',
                                        prefixIcon: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: FaIcon(
                                            FontAwesomeIcons.phone,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSecondary,
                                          ),
                                        ),
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ),
                                //--------------------------------------------------------
                                // Email
                                //--------------------------------------------------------
                                GestureDetector(
                                  onLongPress: () => [
                                    if (firebaseAuth.currentUser!.email !=
                                        widget.email)
                                      _emailTextController.text != ""
                                          ? sendEmail()
                                          : null
                                  ],
                                  onTapDown: _storePosition,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: TextFormField(
                                      controller: _emailTextController,
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'Email',
                                        prefixIcon: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: FaIcon(
                                            FontAwesomeIcons.solidEnvelope,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSecondary,
                                          ),
                                        ),
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ),
                                //--------------------------------------------------------
                                // Notes
                                //--------------------------------------------------------
                                GestureDetector(
                                  onLongPress: () => [
                                    if (_isEnabled == false)
                                      setState(() {
                                        _isEnabled =
                                            true; // Set _isEnabled to true to enable editing
                                        _editNotesPopup();
                                      }),
                                  ],
                                  onTapDown: _storePosition,
                                  child: Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: TextFormField(
                                      controller: _notesTextController,
                                      enabled:
                                          _isEnabled, // Allow text input when _isEnabled is true
                                      maxLines: 4,
                                      decoration: const InputDecoration(
                                        labelText: 'Notes',
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                      textInputAction: TextInputAction.done,
                                      onEditingComplete:
                                          _handleNoteSaving, // Call this function when editing is done
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    //------------------------------------------------------------------
                    // Text Message Button
                    //------------------------------------------------------------------
                    Visibility(
                      visible: _isNotCurrentUser,
                      replacement: SizedBox.shrink(),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: 12.0,
                            right: 12.0,
                            top: 8.0,
                            bottom: 20.0,
                          ),
                          child: ElevatedButton(
                            onPressed: () => UserService()
                                .checkOrCreateChatRoom(context, appUser!.email!,
                                    widget.email, widget.fullname),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.message_rounded,
                                  size: 30,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: Text(
                                    'Chat',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            back: Card(
              margin: EdgeInsets.all(12.0),
              semanticContainer: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(cardRadius),
              ),
              //creates size of card
              child: Container(
                width: _screenWidth,
                height: _isNotCurrentUser
                    ? _screenHeightOfCurrentUser
                    : _screenHeightNotOfCurrentUser,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.0),
                      width: 250,
                      decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondary,
                          borderRadius: BorderRadius.circular(cardRadius)),
                      child: QrImageView(
                        data:
                            link, //'https://UnNamedApp.page.link/app/$userId',
                        dataModuleStyle: QrDataModuleStyle(
                            dataModuleShape: QrDataModuleShape.circle,
                            color: Theme.of(context).colorScheme.onPrimary),
                        eyeStyle: QrEyeStyle(
                            eyeShape: QrEyeShape.square,
                            color: Theme.of(context).colorScheme.onSecondary),
                      ),
                    ),
                    Text(
                      '(Scan to Share Profile)',
                      style: TextStyle(color: Colors.black.withOpacity(0.8)),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

//------------------------------------------------------------------------------
// Functions
//------------------------------------------------------------------------------

  Future<void> sendEmail() async {
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    showMenu(
      context: context,
      position: RelativeRect.fromRect(
        tapPosition & const Size(20, 20),
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem(
          child: Align(alignment: Alignment.center, child: Text('Send Email')),
          onTap: () async => await send(),
        ),
      ],
      shape: Border.all(
          color: Theme.of(context).colorScheme.onSecondary,
          style: BorderStyle.solid,
          width: 2.0),
      color: Theme.of(context).colorScheme.secondary,
    );
  }

  Future<void> send() async {
    final Email email = Email(
      recipients: [widget.email],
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

  // gets and stores the tap position from the users input for later use
  void _storePosition(TapDownDetails details) {
    tapPosition = details.globalPosition;
  }

  // Creates a popup menu to make calls from
  Future makeCall(BuildContext context, String number) async {
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final Uri createUri = Uri(scheme: 'tel', path: number);

    showMenu(
      context: context,
      position: RelativeRect.fromRect(
        tapPosition & const Size(20, 20), // smaller rect, the touch area
        Offset.zero & overlay.size,
      ), // Bigger rect, the entire screen
      items: [
        PopupMenuItem(
          child: Align(alignment: Alignment.center, child: Text('Call')),
          onTap: () async => await launchUrl(createUri),
        ),
      ],
      shape: Border.all(
          color: Theme.of(context).colorScheme.onSecondary,
          style: BorderStyle.solid,
          width: 2.0),
      color: Theme.of(context).colorScheme.secondary,
    );
  }

  void _editNotesPopup() {
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    showMenu(
      context: context,
      position: RelativeRect.fromRect(
        tapPosition & const Size(20, 20),
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem(
            child: Align(alignment: Alignment.center, child: Text('Edit')),
            onTap: () => {
                  setState(() {
                    _isEnabled = true;
                    _isNotEditable = false;
                  }),
                  CommonUtils.showSnackBar(context, 'You can now edit notes'),
                }),
      ],
      shape: Border.all(
          color: Theme.of(context).colorScheme.onSecondary,
          style: BorderStyle.solid,
          width: 2.0),
      color: Theme.of(context).colorScheme.secondary,
    );
  }

  void _handleNoteSaving() {
    final enteredNotes = _notesTextController.text;
    String currentuserId = widget.id; // Get the current user ID
    print('ERROR ' + currentuserId);
    // appUser.id for the target user
    // Call the updateNotes function with the user ID and entered notes
    NotesService().updateNotes(currentuserId, enteredNotes).then((success) {
      if (success) {
        // Successfully updated the notes
        setState(() {
          _isEnabled = false;
          _isNotEditable = true;
        });
        FocusManager.instance.primaryFocus?.unfocus();
        CommonUtils.showSnackBar(context, 'Note was Saved');
      } else {
        print("ERROR");
        // Handle the case when updating notes fails
        // You might want to display an error message or take other actions here
      }
    });
    print("THIS IS NOTES" + enteredNotes);
    print("UserID: " + appUser!.id!);
    print("WHO WE'RE SAVING TOO " + widget.id);
  }
}
