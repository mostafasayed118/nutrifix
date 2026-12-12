import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

class CreateAccount extends StatelessWidget {
  const CreateAccount({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final double width = media.width;
    final double height = media.height;

    return Scaffold(
      backgroundColor: context.appColors.backgroundColor,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: width * 0.2),
                Image(
                  width: width * 0.9,
                  image: const AssetImage(AppAssets.createAccount),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    children: [
                      SizedBox(height: width * 0.4),
                      NormalButton(
                        textColor: context.appColors.onPrimary,
                        text: AppLocalizations.of(context).createAccount,
                        onPressed: () {
                          AppRoutes.navigate(context, AppRoutes.register);
                        },
                        backgroundColor: context.appColors.primarySurface,
                        widthSize: media.width * 0.9,
                        heightSize: media.height * 0.07,
                        borderColor: context.appColors.primarySurface,
                        fontSize: 30,
                      ),
                      SizedBox(height: width * 0.06),
                      NormalButton(
                        textColor: context.appColors.primaryText,
                        text: AppLocalizations.of(context).login,
                        onPressed: () {
                          AppRoutes.navigate(context, AppRoutes.login);
                        },
                        backgroundColor: context.appColors.white,
                        widthSize: media.width * 0.9,
                        heightSize: media.height * 0.07,
                        borderColor: context.appColors.primaryText,
                        fontSize: 32,
                      ),
                      SizedBox(height: width * 0.08),
                      SizedBox(height: width * 0.08),
                      SizedBox(height: width * 0.04),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
