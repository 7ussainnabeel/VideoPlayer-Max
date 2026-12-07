import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../constants/styles.dart';

class NativeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? leading;
  final Widget? trailing;
  final bool automaticallyImplyLeading;

  const NativeAppBar({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
    this.automaticallyImplyLeading = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    if (AppStyles.isIOS(context)) {
      return CupertinoNavigationBar(
        middle: Text(
          title,
          style: TextStyle(
            color: AppStyles.getTextColor(context),
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: leading,
        trailing: trailing,
        automaticallyImplyLeading: automaticallyImplyLeading,
        backgroundColor: AppStyles.getNavBarColor(context),
        border: Border(
          bottom: BorderSide(
            color: AppStyles.getDividerColor(context),
            width: 0.5,
          ),
        ),
      );
    }

    return AppBar(
      title: Text(
        title,
        style: TextStyle(
          color: AppStyles.getTextColor(context),
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
      ),
      leading: leading,
      actions: trailing != null
          ? [
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Center(child: trailing!),
              ),
            ]
          : null,
      automaticallyImplyLeading: automaticallyImplyLeading,
      backgroundColor: AppStyles.getNavBarColor(context),
      foregroundColor: AppStyles.getTextColor(context),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.5),
        child: Divider(
          height: 0.5,
          thickness: 0.5,
          color: AppStyles.getDividerColor(context),
        ),
      ),
    );
  }
}
