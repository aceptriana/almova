import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/repositories/almova_repository.dart';
import 'ui/core/theme/almova_theme.dart';
import 'ui/features/shell/view_models/almova_view_model.dart';
import 'ui/features/shell/views/almova_app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  final repository = AlmovaRepository();
  final viewModel = AlmovaViewModel(repository: repository);

  runApp(AlmovaApp(viewModel: viewModel));
}

/// Root Widget Aplikasi Android Flutter ALMOVA — Ride Beyond.
///
/// Dikembangkan oleh PT Alfatih Meridian Group.
class AlmovaApp extends StatelessWidget {
  const AlmovaApp({
    super.key,
    required this.viewModel,
  });

  final AlmovaViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ALMOVA — Ride Beyond',
      debugShowCheckedModeBanner: false,
      theme: AlmovaTheme.lightTheme(),
      darkTheme: AlmovaTheme.darkTheme(),
      home: AlmovaAppShell(viewModel: viewModel),
    );
  }
}

