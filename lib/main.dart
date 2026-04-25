import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart'; // ✅ ต้องมี
import 'package:flutter_localizations/flutter_localizations.dart';

import 'firebase_options.dart';
import 'pages/auth_page.dart';
import 'utils/app_localizations.dart';
import 'providers/locale_provider.dart'; // ✅ ต้องมี

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    // ✅ ห่อแอปด้วย Provider เพื่อให้ทุกหน้าใช้ LocaleProvider ได้
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ ดึงค่าภาษาจาก Provider
    final localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GetFit App',
      theme: ThemeData(
        fontFamily: 'Prompt',
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      
      // ✅ ตั้งค่าภาษาให้เปลี่ยนตาม Provider
      locale: localeProvider.locale, 
      
      supportedLocales: const [Locale('en'), Locale('th')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      
      home: const AuthPage(),
    );
  }
}