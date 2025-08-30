import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'services/finance_service.dart';
import 'services/investment_service.dart';
import 'firebase_options.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyB-3TUitX1lCtKkpgjyC79RcK7xTqE82L0",
        authDomain: "crash-f0ec4.firebaseapp.com",
        projectId: "crash-f0ec4",
        storageBucket: "crash-f0ec4.firebasestorage.app",
        messagingSenderId: "903501491032",
        appId: "1:903501491032:android:7d8bbbf7add4926071d32d",
        measurementId: "G-XDXCRK0X2V",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  
  // Inicializar o serviço financeiro
  await FinanceService().initialize();
  // Inicializar o serviço de investimentos (garante persistência de categorias e dados)
  await InvestmentService().initialize();
  
  runApp(const MyApp());
}
 
