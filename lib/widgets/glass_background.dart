import 'package:material_ui/material_ui.dart';
import '../constants/styles.dart';

class GlassBackground extends StatelessWidget {
  final Widget child;

  const GlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppStyles.getScaffoldBackground(context),
      child: child,
    );
  }
}
