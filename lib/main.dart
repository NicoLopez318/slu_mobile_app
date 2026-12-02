import 'package:material_ui/material_ui.dart';

import 'src/auth.dart';
import 'src/style.dart';


void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'iServe',
    debugShowCheckedModeBanner: false,
    theme: appTheme,
    home: const AuthScreen(),
  );
}
