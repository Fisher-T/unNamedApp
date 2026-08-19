import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:UnNamedApp/Widget/DismissKeyBoard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../Models/user.dart';
import '../../Services/StorageService.dart';
import '../../Services/UserServices.dart';
import '../../Utilities/CommonUtils.dart';
import '../../Utilities/Firebase.dart';
import '../../Widget/DefaultButton.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  AppUser? appUser;

  GlobalKey<FormState>? editFormKey = GlobalKey<FormState>();
  GlobalKey<ScaffoldState>? scaffoldKey = GlobalKey<ScaffoldState>();

  bool isUpdatingImage = false;
  File? _pickedImage;
  File? _pickedLogo;
  File? _pickedBackground;
  late double height;
  late double width;

  //--------------------------------------------------------------------------
  // FocusNodes
  //--------------------------------------------------------------------------
  final _firstNameFocusNode = FocusNode();
  final _lastNameFocusNode = FocusNode();
  final _positionFocusNode = FocusNode();
  final _mobileNumberFocusNode = FocusNode();
  final _workNumberFocusNode = FocusNode();
  final _companyNameFocusNode = FocusNode();

  //--------------------------------------------------------------------------
  // TextEditingControllers
  //--------------------------------------------------------------------------
  final _firstNameTextController = TextEditingController();
  final _lastNameTextController = TextEditingController();
  final _positionTextController = TextEditingController();
  final _mobileNumberTextController = TextEditingController();
  final _workNumberTextController = TextEditingController();
  final _companyNameTextController = TextEditingController();

  final UserService _userService = UserService();
  final StorageService _storageService = StorageService();

  @override
  initState() {
    super.initState();
    getCurrentUser();
  }

  String? currentUserId() {
    return firebaseAuth.currentUser?.uid;
  }

  Future<void> getCurrentUser() async {
    DocumentSnapshot docSnap = await _userService.getUserCollection(
      currentUserId().toString(),
    );

    AppUser user = AppUser.fromSnapshot(docSnap);

    setState(() {
      appUser = user;

      _firstNameTextController.text = appUser!.firstName!;
      _lastNameTextController.text = appUser!.lastName!;
      _positionTextController.text = appUser!.position!;
      _mobileNumberTextController.text = appUser!.mobileNumber!;
      _workNumberTextController.text = appUser!.workNumber!;
      _companyNameTextController.text = appUser!.companyName!;
    });
  }

  @override
  Widget build(BuildContext context) {
    height = MediaQuery.of(context).size.height;
    width = MediaQuery.of(context).size.width;
    return DismissKeyboard(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Edit Profile',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        body: appUser != null
            ? SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 30.0, vertical: 20.0),
                  child: Form(
                    key: editFormKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 40.0),
                        //----------------------------------------------------
                        // Account Image Picker
                        //----------------------------------------------------
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 65,
                                  backgroundColor: Colors.white,
                                  child: appUser!.avatarURL.toString() == ''
                                      ? CircleAvatar(
                                          radius: 60,
                                          backgroundImage: AssetImage(
                                            'assets/Images/default-avatar.png',
                                          ),
                                        )
                                      : CircleAvatar(
                                          radius: 60,
                                          backgroundImage: NetworkImage(
                                            appUser!.avatarURL.toString(),
                                          ),
                                        ),
                                ),
                                TextButton.icon(
                                  onPressed: () =>
                                      _showPickerSelection(context),
                                  label: Text(
                                    'Upload Account Avatar',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall!
                                        .copyWith(fontSize: 12),
                                  ),
                                  icon: Icon(
                                    Icons.image,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 15.0),
                        //------------------------------------------------------
                        // First Name
                        //------------------------------------------------------
                        TextFormField(
                          controller: _firstNameTextController,
                          focusNode: _firstNameFocusNode,
                          onTap: () => FocusScope.of(context).hasPrimaryFocus,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.name,
                          onSaved: (input) => appUser!.firstName = input,
                          validator: (input) =>
                              input == '' ? "First name cannot be empty" : null,
                          onFieldSubmitted: (v) {
                            FocusScope.of(context)
                                .requestFocus(_lastNameFocusNode);
                          },
                          decoration: InputDecoration(
                            filled: true,
                            labelText: "First Name",
                            hintText: 'John',
                            prefixIcon: Icon(
                              Icons.person,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15.0),
                        //------------------------------------------------------
                        // Last Name
                        //------------------------------------------------------
                        TextFormField(
                          controller: _lastNameTextController,
                          focusNode: _lastNameFocusNode,
                          onTap: () => FocusScope.of(context).hasPrimaryFocus,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.name,
                          onSaved: (input) => appUser!.lastName = input,
                          validator: (input) =>
                              input == '' ? "Last name cannot be empty" : null,
                          onFieldSubmitted: (v) {
                            FocusScope.of(context)
                                .requestFocus(_positionFocusNode);
                          },
                          decoration: InputDecoration(
                            filled: true,
                            labelText: "Last Name",
                            hintText: 'Doe',
                            prefixIcon: Icon(
                              Icons.person,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15.0),
                        //------------------------------------------------------
                        // Title
                        //------------------------------------------------------
                        TextFormField(
                          controller: _positionTextController,
                          focusNode: _positionFocusNode,
                          onTap: () => FocusScope.of(context).hasPrimaryFocus,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.name,
                          onSaved: (input) => appUser!.position = input,
                          validator: (input) =>
                              input == '' ? "Title cannot be empty" : null,
                          onFieldSubmitted: (v) {
                            FocusScope.of(context)
                                .requestFocus(_mobileNumberFocusNode);
                          },
                          decoration: InputDecoration(
                            filled: true,
                            labelText: "Job Title",
                            hintText: 'Programmer',
                            prefixIcon: Icon(
                              Icons.title,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15.0),
                        //------------------------------------------------------
                        // Phone Number
                        //------------------------------------------------------
                        TextFormField(
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          textInputAction: TextInputAction.next,
                          controller: _mobileNumberTextController,
                          focusNode: _mobileNumberFocusNode,
                          onTap: () => FocusScope.of(context).hasPrimaryFocus,
                          keyboardType: TextInputType.phone,
                          onFieldSubmitted: (v) {
                            FocusScope.of(context)
                                .requestFocus(_workNumberFocusNode);
                          },
                          validator: (input) => input == ''
                              ? "Phone Number cannot be empty"
                              : null,
                          onSaved: (input) => appUser!.mobileNumber = input,
                          decoration: const InputDecoration(
                            labelText: "Mobile Number",
                            hintText: '1234561111',
                            prefixIcon: Icon(
                              Icons.phone_android_rounded,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15.0),
                        //------------------------------------------------------
                        // Phone Number
                        //------------------------------------------------------
                        TextFormField(
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          textInputAction: TextInputAction.next,
                          controller: _workNumberTextController,
                          focusNode: _workNumberFocusNode,
                          onTap: () => FocusScope.of(context).hasPrimaryFocus,
                          keyboardType: TextInputType.phone,
                          onFieldSubmitted: (v) {
                            FocusScope.of(context)
                                .requestFocus(_companyNameFocusNode);
                          },
                          onSaved: (input) => appUser!.workNumber = input,
                          decoration: const InputDecoration(
                            labelText: "Work Number",
                            hintText: '1234561111',
                            prefixIcon: Icon(
                              Icons.phone,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15.0),
                        //----------------------------------------------------
                        // Company Image Picker
                        //----------------------------------------------------
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: InkWell(
                                      onTap: () =>
                                          _showPickerSelection(context),
                                      splashColor: Colors.transparent,
                                      child: Container(
                                        height: height * 0.12,
                                        width: width * 0.35,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: width * 0.015,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(25.0),
                                          image:
                                              appUser!.companyLogo.toString() ==
                                                      ''
                                                  ? DecorationImage(
                                                      fit: BoxFit.contain,
                                                      image: AssetImage(
                                                          'assets/Images/default-avatar.png'),
                                                    )
                                                  : DecorationImage(
                                                      fit: BoxFit.contain,
                                                      image: NetworkImage(
                                                        appUser!.companyLogo
                                                            .toString(),
                                                      ),
                                                    ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () =>
                                      _showPickerSelectionForCompanyLogo(
                                          context),
                                  label: Text(
                                    'Upload Company Logo',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall!
                                        .copyWith(fontSize: 12),
                                  ),
                                  icon: Icon(
                                    Icons.image,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        //--------------------------------------------------------
                        // Company Name
                        //--------------------------------------------------------
                        TextFormField(
                          textInputAction: TextInputAction.next,
                          controller: _companyNameTextController,
                          focusNode: _companyNameFocusNode,
                          keyboardType: TextInputType.name,
                          onTap: () => FocusScope.of(context).hasPrimaryFocus,
                          onSaved: (input) => appUser!.companyName = input,
                          validator: (input) => input == ''
                              ? "Company Name cannot be empty"
                              : null,
                          decoration: const InputDecoration(
                            labelText: "Company Name",
                            hintText: 'ACME Corporation',
                            prefixIcon: Icon(
                              FontAwesomeIcons.building,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15.0),

                        //----------------------------------------------------
                        // Background Image Picker
                        //----------------------------------------------------
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: InkWell(
                                      onTap: () =>
                                          _showPickerSelectionForBackgroundImage(
                                              context),
                                      splashColor: Colors.transparent,
                                      child: Container(
                                        height: height * 0.12,
                                        width: width * 0.35,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: width * 0.015,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(25.0),
                                          image: appUser!.backgroundImage
                                                      .toString() ==
                                                  ''
                                              ? DecorationImage(
                                                  fit: BoxFit.contain,
                                                  image: AssetImage(
                                                      'assets/Images/Transparent.png'),
                                                )
                                              : DecorationImage(
                                                  fit: BoxFit.contain,
                                                  image: NetworkImage(
                                                    appUser!.backgroundImage
                                                        .toString(),
                                                  ),
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () =>
                                      _showPickerSelectionForBackgroundImage(
                                          context),
                                  label: Text(
                                    'Upload Background Image',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall!
                                        .copyWith(fontSize: 12),
                                  ),
                                  icon: Icon(
                                    Icons.image,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 30.0),
                        InkWell(
                          onTap: updateUser,
                          child: const DefaultButton(
                            content: Text(
                              'Update',
                              style: TextStyle(
                                fontFamily: 'Montserrat',
                                color: Colors.white,
                                fontSize: 16.0,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : const Center(
                child: CircularProgressIndicator.adaptive(),
              ),
      ),
    );
  }

  void _showPickerSelection(context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return SafeArea(
            child: Wrap(
              children: <Widget>[
                ListTile(
                    leading: Icon(
                      Icons.photo_library,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    title: Text(
                      'Gallery',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.secondary),
                    ),
                    onTap: () {
                      _pickImage();
                      Navigator.of(context).pop();
                    }),
                ListTile(
                  leading: Icon(
                    Icons.photo_camera,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  title: Text(
                    'Camera',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary),
                  ),
                  onTap: () {
                    _pickImage(camera: true);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          );
        });
  }

  void _showPickerSelectionForCompanyLogo(context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return SafeArea(
            child: Wrap(
              children: <Widget>[
                ListTile(
                    leading: Icon(
                      Icons.photo_library,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    title: Text(
                      'Gallery',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.secondary),
                    ),
                    onTap: () {
                      _pickCompanyLogo();
                      Navigator.of(context).pop();
                    }),
                ListTile(
                  leading: Icon(
                    Icons.photo_camera,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  title: Text(
                    'Camera',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary),
                  ),
                  onTap: () {
                    _pickCompanyLogo(camera: true);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          );
        });
  }

  void _showPickerSelectionForBackgroundImage(context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return SafeArea(
            child: Wrap(
              children: <Widget>[
                ListTile(
                    leading: Icon(
                      Icons.photo_library,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    title: Text(
                      'Gallery',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.secondary),
                    ),
                    onTap: () {
                      _pickBackgroundImage();
                      Navigator.of(context).pop();
                    }),
                ListTile(
                  leading: Icon(
                    Icons.photo_camera,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  title: Text(
                    'Camera',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary),
                  ),
                  onTap: () {
                    _pickBackgroundImage(camera: true);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          );
        });
  }

  void _pickImage({bool camera = false}) async {
    final picker = ImagePicker();

    try {
      final pickedFile = await picker.pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 60,
      );
      setState(() {
        _pickedImage = File(pickedFile!.path);
        handleUpdateProfileImage();
      });
    } catch (e) {
      clearImage();
      CommonUtils.showSnackBar(context, 'Image selection cancelled');
    }
  }

  void _pickCompanyLogo({bool camera = false}) async {
    final picker = ImagePicker();

    try {
      final pickedLogo = await picker.pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 60,
      );
      setState(() {
        _pickedLogo = File(pickedLogo!.path);
      });
    } catch (e) {
      clearLogo();
      CommonUtils.showSnackBar(context, 'Image selection cancelled');
    }
    handleUpdateCompanyLogo();
  }

  void _pickBackgroundImage({bool camera = false}) async {
    final picker = ImagePicker();

    try {
      final pickedBackground = await picker.pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 60,
      );
      setState(() {
        _pickedBackground = File(pickedBackground!.path);
      });
    } catch (e) {
      clearBackground();
      CommonUtils.showSnackBar(context, 'Image selection cancelled');
    }
    handleUpdateBackgroundImage();
  }

  void clearImage() {
    setState(() {
      _pickedImage = null;
    });
  }

  void clearLogo() {
    setState(() {
      _pickedLogo = null;
    });
  }

  void clearBackground() {
    setState(() {
      _pickedBackground = null;
    });
  }

  void handleUpdateProfileImage() async {
    await _storageService
        .uploadAccountImage(avatarStorage, _pickedImage!,
            userId: currentUserId())
        .then((url) {
      if (url != "") {
        appUser!.avatarURL = url;
        _userService.updateUser(appUser!).then((result) {
          if (result) {
            clearImage();
            CommonUtils.showSnackBar(context, "Profile image updated");
          }
        }).catchError((e) {
          CommonUtils.showSnackBar(
            context,
            "Something went wrong",
            error: true,
          );
        }).whenComplete(() {});
      } else {
        clearImage();
        CommonUtils.showSnackBar(context, "Error uploading image", error: true);
      }
    });
  }

  void handleUpdateCompanyLogo() async {
    await _storageService
        .uploadCompanyLogo(logoStorage, _pickedLogo!, userId: currentUserId())
        .then((url) {
      if (url != "") {
        appUser!.companyLogo = url;
        _userService.updateUser(appUser!).then((result) {
          if (result) {
            clearImage();
            CommonUtils.showSnackBar(context, "Company Logo updated");
          }
        }).catchError((e) {
          CommonUtils.showSnackBar(
            context,
            "Something went wrong",
            error: true,
          );
        }).whenComplete(() {});
      } else {
        clearLogo();
        CommonUtils.showSnackBar(context, "Error uploading image", error: true);
      }
    });
  }

  void handleUpdateBackgroundImage() async {
    await _storageService
        .uploadCompanyLogo(backgroundStorage, _pickedBackground!,
            userId: currentUserId())
        .then((url) {
      if (url != "") {
        appUser!.backgroundImage = url;
        _userService.updateUser(appUser!).then((result) {
          if (result) {
            clearImage();
            CommonUtils.showSnackBar(context, "Background updated");
          }
        }).catchError((e) {
          CommonUtils.showSnackBar(
            context,
            "Something went wrong",
            error: true,
          );
        }).whenComplete(() {});
      } else {
        clearLogo();
        CommonUtils.showSnackBar(context, "Error uploading image", error: true);
      }
    });
  }

  void updateUser() {
    FocusScope.of(context).unfocus();
    if (editFormKey!.currentState!.validate()) {
      editFormKey!.currentState!.save();
      _userService.updateUser(appUser!).then((result) {
        if (result) {
          Navigator.pop(context);
          CommonUtils.showSnackBar(context, "Profile updated successfully");
        }
      }).catchError((e) {
        CommonUtils.showSnackBar(context, "Something went wrong", error: true);
      }).whenComplete(() {});
    }
    debugPrint('User Updated');
  }
}
