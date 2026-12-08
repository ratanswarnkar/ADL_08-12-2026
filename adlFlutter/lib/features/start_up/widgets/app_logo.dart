import 'package:flutter/material.dart';

import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/assets_const.dart';

class AppLogoWidget extends StatelessWidget {
  final double? width;
  const AppLogoWidget({super.key, this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      child: Container(
        width: ScreenSize.width,
        height: ScreenSize.width * 1,
        decoration: BoxDecoration(
          // borderRadius: BorderRadius.circular(20),
          image: DecorationImage(image: AssetImage(Graphics.appIcon)),
        ),
      ),
    );
  }
}
