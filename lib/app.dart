import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/home/presentation/home_screen.dart';

class EndichApp extends StatelessWidget {
  const EndichApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Endich Endich',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeScreen(),
    );
  }
}
