import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/e-commerce/cart/view/address_management_page.dart';
import 'package:grandMastii/features/e-commerce/orders/view/order_history_page.dart';
import 'package:grandMastii/features/e-commerce/you/view/wishlist_page.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

class AmazonHomePage extends ConsumerStatefulWidget {
  const AmazonHomePage({super.key});

  @override
  ConsumerState<AmazonHomePage> createState() => _AmazonHomePageState();
}

class _AmazonHomePageState extends ConsumerState<AmazonHomePage> {
  static const _kBlue = Color(0xFF2874F0);

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(localUserProvider).value?.id ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F3F6),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildProfileCard(),
                  _buildQuickActionsRow(userId),

                  const SizedBox(height: 8),

                  _buildListSection('Account Settings', [
                    (Icons.location_on_outlined, 'Saved Addresses'),

                    (Icons.lock_outline, 'Privacy Center'),
                  ], userId),
                  const SizedBox(height: 8),
                  _buildListSection('My Activity', [
                    (Icons.rate_review_outlined, 'Reviews'),
                    (Icons.question_answer_outlined, 'Questions & Answers'),
                  ], userId),
                  const SizedBox(height: 8),

                  const SizedBox(height: 8),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      color: Color(0x44FF1493),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const AppText(
                'Account',
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Profile card ──────────────────────────────────────────────────────────────

  Widget _buildProfileCard() {
    return Container(
      color: const Color(0xFFE8EFFD),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText(
                  '+91XXXXXXXXXX',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.amber.shade700, width: 1.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt, color: Colors.amber.shade700, size: 16),
                const SizedBox(width: 2),
                const AppText('0', fontWeight: FontWeight.bold, fontSize: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Quick actions 2×2 ─────────────────────────────────────────────────────────

  Widget _buildQuickActionsRow(int userId) {
    final actions = [
      (Icons.inventory_2_outlined, 'Orders'),
      (Icons.favorite_border, 'Wishlist'),
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: actions.map((a) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: OutlinedButton(
                onPressed: () {
                  if (a.$2 == 'Orders') {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => OrderHistoryPage(userId: userId),
                      ),
                    );
                    return;
                  }

                  if (a.$2 == 'Wishlist') {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => WishlistPage(userId: userId),
                      ),
                    );
                  }
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(a.$1, color: _kBlue, size: 20),
                    const SizedBox(width: 8),
                    AppText(
                      a.$2,
                      fontSize: 13,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildListSection(
    String title,
    List<(IconData, String)> items,
    int userId,
  ) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(title, fontSize: 16, fontWeight: FontWeight.bold),
          const SizedBox(height: 4),
          ...items.asMap().entries.map((e) {
            final item = e.value;
            return Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(item.$1, color: _kBlue, size: 22),
                  title: AppText(item.$2, fontSize: 14),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: Colors.grey,
                  ),
                  onTap: () {
                    if (item.$2 == 'Saved Addresses') {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AddressManagementPage(
                            userId: userId,
                            selectionMode: false,
                          ),
                        ),
                      );
                    } else if (item.$2 == 'Orders') {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => OrderHistoryPage(userId: userId),
                        ),
                      );
                    }
                  },
                ),
                if (e.key < items.length - 1)
                  Divider(height: 1, color: Colors.grey.shade200),
              ],
            );
          }),
        ],
      ),
    );
  }
}
