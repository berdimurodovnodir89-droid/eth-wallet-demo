import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';
import 'store.dart';
import 'screens/register.dart';
import 'screens/root_nav.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.I.init();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const EthWalletApp());
}

class EthWalletApp extends StatelessWidget {
  const EthWalletApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ETH Wallet',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const _Gate(),
    );
  }
}

class _Gate extends StatelessWidget {
  const _Gate();
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Store.I,
      builder: (_, __) => Store.I.registered ? const RootNav() : const RegisterScreen(),
    );
  }
}
