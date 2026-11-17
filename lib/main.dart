import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'api.dart';
import 'push.dart';
import 'scan.dart';
import 'staff.dart';
import 'theme.dart';

final localeNotifier = ValueNotifier<Locale>(const Locale('ar'));

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Api.init();
  await Push.init();
  if (Api.loggedIn) Push.register();
  runApp(const ParentsApp());
}

class ParentsApp extends StatelessWidget {
  const ParentsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: localeNotifier,
      builder: (_, locale, __) => MaterialApp(
        title: 'Elmedrassa',
        debugShowCheckedModeBanner: false,
        theme: Em.theme(),
        locale: locale,
        supportedLocales: const [Locale('ar'), Locale('fr')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Api.loggedIn ? homeForRole() : const ScanLoginScreen(),
      ),
    );
  }
}
