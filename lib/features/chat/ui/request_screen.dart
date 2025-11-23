import 'package:chatapp_flutter/core/providers/app_provider.dart';
import 'package:chatapp_flutter/features/common/widgets/snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RequestScreen extends ConsumerStatefulWidget {
  const RequestScreen({super.key});

  @override
  ConsumerState<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends ConsumerState<RequestScreen> {
  @override
  Widget build(BuildContext context) {
    final requests = ref.watch(requestsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text("Message Requests"),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(requestsProvider),
            tooltip: "Refresh",
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: requests.when(
        // handle provider states (data, error, loading)
        data: (requestList) {
          if (requestList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "No pending requests",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // if request exist -> show list of requests
          return ListView.builder(
            itemCount: requestList.length,
            itemBuilder: (context, index) {
              final request = requestList[index];
              return Card(
                elevation: 0,
                margin: EdgeInsets.all(8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(request.photoURL),
                    child: request.photoURL.isEmpty
                        ? Icon(Icons.person, size: 30)
                        : null,
                  ),
                  title: Text(request.senderName),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // accept request
                      GestureDetector(
                        onTap: () async {
                          await ref
                              .read(requestsProvider.notifier)
                              .acceptRequest(request.id, request.senderId);
                          if (context.mounted) {
                            showAppSnackbar(
                              context: context,
                              type: SnackbarType.success,
                              description: "Request Accepted",
                            );
                            // refresh all providers after accepting
                            ref.invalidate(usersProvider);
                          }
                        },
                        child: CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Icon(Icons.check, color: Colors.white),
                        ),
                      ),
                      SizedBox(width: 10),
                      // reject request
                      GestureDetector(
                        onTap: () async {
                          await ref
                              .read(requestsProvider.notifier)
                              .rejectRequest(request.id);
                          if (context.mounted) {
                            showAppSnackbar(
                              context: context,
                              type: SnackbarType.success,
                              description: "Request Rejected",
                            );
                          }
                        },
                        child: CircleAvatar(
                          backgroundColor: Colors.red,
                          child: Icon(Icons.close, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Error: $error"),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(requestsProvider),
                child: Text("Retry"),
              ),
            ],
          ),
        ),
        loading: () => Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
