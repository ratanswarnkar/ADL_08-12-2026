import 'package:flutter/cupertino.dart';

import 'intro_profile.dart';

class IntroProfilesColumn extends StatelessWidget {
  const IntroProfilesColumn({super.key,
    required this.controller,
    required this.images,
    required this.cardHeight,
  });

  final ScrollController controller;
  final List<String> images;
  final double cardHeight;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: controller,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: images.length,
      itemBuilder: (context, index) {
        final imageUrl = images[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index == images.length * 3 - 1 ? 0 : 1.5,
          ),
          child: IntroProfileCard(
            imageUrl: imageUrl,
            height: cardHeight,
          ),
        );
      },
    );
  }
}