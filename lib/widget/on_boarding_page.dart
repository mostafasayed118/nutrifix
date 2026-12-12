import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';

/// One onboarding slide: the art plus its title and subtitle.
class OnboardingPageData {
  const OnboardingPageData({
    required this.title,
    required this.subtitle,
    required this.image,
  });

  final String title;
  final String subtitle;
  final String image;
}

class OnBoardingPage extends StatelessWidget {
  final OnboardingPageData pageObject;
  const OnBoardingPage({super.key, required this.pageObject});

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    var imageWidth = media.width;
    var titleStyle = TextStyle(
      color: context.appColors.primaryColor4,
      fontSize: 30,
      fontWeight: FontWeight.w700,
      fontFamily: AppConstants.fontFamilyPoppins,
    );
    var subtitleStyle = TextStyle(
      color: context.appColors.primaryText,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      fontFamily: AppConstants.fontFamilyBody,
    );

    return SizedBox(
      width: media.width,
      // The page art stays full-bleed, but the copy has to scroll: at 2.0 the
      // image plus two wrapped lines are taller than a small screen.
      child: SingleChildScrollView(
        // The skip/next controls float over the page, so the last line must
        // clear them.
        padding: const EdgeInsets.only(bottom: 136),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              pageObject.image,
              width: imageWidth,
              fit: BoxFit.fitWidth,
            ),
            SizedBox(height: imageWidth * 0.1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                // textAlign: TextAlign.center, // ask rahma for this feature
                pageObject.title,
                style: titleStyle,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                // textAlign: TextAlign.center, // ask rahma for this feature
                pageObject.subtitle,
                style: subtitleStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
