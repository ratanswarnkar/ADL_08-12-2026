import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppBarBackButton extends StatelessWidget {
  final Color? btnColor;
  final Color? btnBgColor;
  final void Function()? onTap;
  final bool marginAllowed;
  const AppBarBackButton({super.key, this.btnColor, this.btnBgColor, this.onTap,  this.marginAllowed=true});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap??(){
        context.pop();
      },
      child: Container(
        margin:marginAllowed? EdgeInsets.only(left: 10, top: 5, bottom: 10, right: 5):null,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color:btnBgColor?? Colors.grey.shade200.withValues(alpha:.8),
        ),
        padding: EdgeInsets.all(AppSpacing.sm),
        child: Icon(Icons.arrow_back_rounded, color:btnColor?? Theme.of(context).colorScheme.onSurface),
      ),
    );
  }
}


class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () {
        context.pop();
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey.shade200.withValues(alpha:.8),
        ),
        padding: EdgeInsets.all(AppSpacing.sm),
        child: Icon(Icons.arrow_back_rounded, color: Colors.black87.withValues(alpha:.7)),
      ),
    );
  }
}
