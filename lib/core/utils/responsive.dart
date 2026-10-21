import 'package:sizer/sizer.dart';

extension ResponsiveExtension on num {
  double get height => this * Device.height / 100;
  double get width => this * Device.width / 100;
}
