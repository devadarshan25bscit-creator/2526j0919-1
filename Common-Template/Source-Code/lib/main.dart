import 'package:flutter/material.dart';
import 'package:formly/app/formly_app.dart';
import 'package:formly/core/storage/formly_local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localStore = await SharedPreferencesLocalStore.create();
  runApp(FormlyApp(localStore: localStore));
}
