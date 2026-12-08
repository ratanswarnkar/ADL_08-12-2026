import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';

class ViewPostImageScreen extends StatelessWidget {
  final dynamic img;
  const ViewPostImageScreen({super.key, required this.img});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: AppBarBackButton(
          btnBgColor: Colors.grey.shade200.withValues(alpha:.15),
          btnColor: AppColor.white,
        ),
        // centerTitle: false,
        title: AppText(img['name'], style: TextStyles.heading2(context),),
        backgroundColor: Colors.black,
      ),
      body: Container(
        height: ScreenSize.height,
        width: ScreenSize.width,
        color: Colors.black,
        child: Image.network(img['img'], fit: BoxFit.contain),
      ),
    );
  }
}
