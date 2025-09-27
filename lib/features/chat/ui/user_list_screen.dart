import 'package:chatapp_flutter/common/providers/app_provider.dart';
import 'package:chatapp_flutter/features/chat/ui/widgets/user_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserListScreen extends ConsumerStatefulWidget {
  const UserListScreen({super.key});

  @override
  ConsumerState<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends ConsumerState<UserListScreen> {
  @override
  void initState() {
    //  when screen loads, refresh chat and request providers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(usersProvider);
    });
    super.initState();
  }

  Future<void> onRefresh() async {
    // clear friendship cache before refreshing
    ref.invalidate(usersProvider);
    ref.invalidate(requestsProvider);
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(autoRefreshProvider);
    final users = ref.watch(filteredUsersProvider);
    final searchQuery = ref.watch(searchQueryProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text("All Users"),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(56),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: TextField(
              onChanged: (value) =>
                  ref.read(searchQueryProvider.notifier).state = value,
              decoration: InputDecoration(
                hintText: "Search user by name or email...",
                prefixIcon: Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () =>
                            ref.read(searchQueryProvider.notifier).state = '',
                        icon: Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(50)),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: users.when(
          data: (userList) {
            if (userList.isEmpty && searchQuery.isEmpty) {
              return ListView(
                children: [
                  SizedBox(height: 200),
                  Center(child: Text("No users found")),
                ],
              );
            }
            if (userList.isEmpty) {
              return ListView(
                children: [
                  SizedBox(height: 200),
                  Center(child: Text("No users found for this search")),
                ],
              );
            }
            return ListView.builder(
              physics: AlwaysScrollableScrollPhysics(),
              itemCount: userList.length,
              itemBuilder: (context, index) {
                final user = userList[index];
                return UserListTile(user: user);
              },
            );
          },
          error: (error, stackTrace) => ListView(
            children: [
              SizedBox(height: 200),
              Center(
                child: Column(
                  children: [
                    Text("Error: $error"),
                    SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(usersProvider),
                      child: Text("Retry"),
                    ),
                  ],
                ),
              ),
            ],
          ),
          loading: () => Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
