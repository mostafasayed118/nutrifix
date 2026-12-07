import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';

class OnBoardingPage extends StatelessWidget {
  final Map pageObject;
  const OnBoardingPage({super.key, required this.pageObject});

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    var imageWidth = media.width;
    var titleStyle = TextStyle(
      color: AppColor.primaryColor4,
      fontSize: 30,
      fontWeight: FontWeight.w700,
      fontFamily: AppStrings.fontFamilyPoppins,
    );
    var subtitleStyle = TextStyle(
      color: AppColor.primaryText,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      fontFamily: AppStrings.fontFamilyBody,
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
              pageObject['image'].toString(),
              width: imageWidth,
              fit: BoxFit.fitWidth,
            ),
            SizedBox(height: imageWidth * 0.1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                // textAlign: TextAlign.center, // ask rahma for this feature
                pageObject['title'].toString(),
                style: titleStyle,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                // textAlign: TextAlign.center, // ask rahma for this feature
                pageObject['subtitle'].toString(),
                style: subtitleStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
