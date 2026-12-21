import 'package:material_ui/material_ui.dart';

import 'ui/core/app_theme.dart';
import 'ui/features/lab/view_models/bubble_lab_view_model.dart';
import 'ui/features/lab/views/bubble_lab_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HydroBubbleApp());
}

/// Root widget for HydroBubble Energy Lab (Android & Web).
class HydroBubbleApp extends StatefulWidget {
  const HydroBubbleApp({super.key, this.viewModel});

  final BubbleLabViewModel? viewModel;

  @override
  State<HydroBubbleApp> createState() => _HydroBubbleAppState();
}

class _HydroBubbleAppState extends State<HydroBubbleApp> {
  late final BubbleLabViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? BubbleLabViewModel();
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: _viewModel.strings.appTitle,
          theme: AppTheme.darkOceanic(),
          locale: _viewModel.isArabic ? const Locale('ar') : const Locale('en'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: BubbleLabScreen(viewModel: _viewModel),
        );
      },
    );
  }
}
