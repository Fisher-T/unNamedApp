// ignore_for_file: non_constant_identifier_names

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../Models/user.dart';
import 'UserServices.dart';

List<SingleChildWidget> providers = [
  ChangeNotifierProvider(create: (_) => UserService()),
  StreamProvider<AppUser?>.value(
    initialData: null,
    catchError: (User, AppUser) => null,
    value: UserService().user,
  ),
];
