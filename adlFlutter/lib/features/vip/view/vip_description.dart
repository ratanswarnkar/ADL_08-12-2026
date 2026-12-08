import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../../shared/widgets/app_text.dart';
import '../../settings/providers/config_provider.dart';

class VipDescriptionScreen extends ConsumerWidget {
  const VipDescriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appBarColor = Color(0xfff5db95);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: BackButton(color: appBarColor),
        title: AppText(
          'VIP Description',
          style: TextStyles.heading2(context).copyWith(color: appBarColor),
        ),
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final vipDescriptions = ref.watch(vipDescProvider);

          if (vipDescriptions.isEmpty) {
            return RefreshIndicator(
              onRefresh: () =>
                  ref.read(configControllerProvider.notifier).refreshConfig(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  Center(child: CircularProgressIndicator()),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(configControllerProvider.notifier).refreshConfig(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...vipDescriptions.map((description) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (description.title.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: AppText(
                                description.title,
                                style: TextStyles.heading3(context).copyWith(
                                  color: const Color(0xfff5db95),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          AppText(
                            description.content,
                            style: TextStyles.body(
                              context,
                            ).copyWith(
                              color: appBarColor.withValues(alpha: .8),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
