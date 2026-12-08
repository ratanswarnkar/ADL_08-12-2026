import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import '../../../core/utils/color_const.dart';
import '../providers/get_all_user_provider.dart';
import '../state/get_all_user_state.dart';

class UserSelectionPage extends ConsumerStatefulWidget {
  const UserSelectionPage({super.key});

  @override
  ConsumerState<UserSelectionPage> createState() => _UserSelectionPageState();
}

class _UserSelectionPageState extends ConsumerState<UserSelectionPage> {
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(getAllUserControllerProvider.notifier).fetchUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(getAllUserControllerProvider);

    final filteredUsers = state.users.where((user) {
      return user.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          user.displayUserId.toString().contains(searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: AppText(
          "Select User",
          fontWeight: FontWeight.w700,
          fontSize: 16,
          color: Colors.white,
        ),
      ),
      body: Column(
        children: [
          // 🔍 SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: "Search user...",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),

          // 📋 USER LIST
          Expanded(
            child: state.status == GetAllUserStatus.loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];

                      return ListTile(
                        title: AppText(
                          user.name,
                          color: AppColor.bottomNavDarkBg,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                        subtitle: AppText(
                          "ID: ${user.userId}",
                          // color: AppColor.bottomNavDarkBg,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                        onTap: () {
                          Navigator.pop(context, user);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
