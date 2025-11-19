import 'package:chatapp_flutter/features/call-history/providers/call_history_provider.dart';
import 'package:chatapp_flutter/features/call-history/ui/widgets/call_history_empty_state.dart';
import 'package:chatapp_flutter/features/call-history/ui/widgets/call_history_filter_bar.dart';
import 'package:chatapp_flutter/features/call-history/ui/widgets/call_history_item.dart';
import 'package:chatapp_flutter/features/call-history/ui/widgets/call_options_bottom_sheet.dart';
import 'package:chatapp_flutter/features/call-history/ui/widgets/new_call_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CallHistoryScreen extends ConsumerStatefulWidget {
  const CallHistoryScreen({super.key});

  @override
  ConsumerState<CallHistoryScreen> createState() => _CallHistoryScreenState();
}

class _CallHistoryScreenState extends ConsumerState<CallHistoryScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        ref.read(callHistorySearchQueryProvider.notifier).state = '';
      }
    });
  }

  void _showNewCallBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => NewCallBottomSheet(),
    );
  }

  Future<void> _handleRefresh() async {
    ref.invalidate(callHistoryProvider);
    await Future.delayed(Duration(milliseconds: 500));
  }

  void _deleteSelectedCalls() async {
    final selectedIds = ref.read(selectedCallsProvider);
    if (selectedIds.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Calls'),
        content: Text(
          'Are you sure you want to delete ${selectedIds.length} call(s) from history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref
          .read(callHistoryServiceProvider)
          .deleteMultipleCallHistories(selectedIds.toList());

      ref.read(selectionModeProvider.notifier).state = false;
      ref.read(selectedCallsProvider.notifier).state = {};

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted ${selectedIds.length} call(s)')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final callHistoryAsync = ref.watch(callHistoryProvider);
    final filteredCalls = ref.watch(filteredCallHistoryProvider);
    final selectionMode = ref.watch(selectionModeProvider);
    final selectedCalls = ref.watch(selectedCallsProvider);
    
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final fabBottomMargin = 30.0 + bottomPadding;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Color(0xFF667eea),
        elevation: 0,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search calls...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  ref.read(callHistorySearchQueryProvider.notifier).state =
                      value;
                },
              )
            : Text(
                selectionMode
                    ? '${selectedCalls.length} selected'
                    : 'Call History',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
        leading: selectionMode
            ? IconButton(
                icon: Icon(Icons.close, color: Colors.white),
                onPressed: () {
                  ref.read(selectionModeProvider.notifier).state = false;
                  ref.read(selectedCallsProvider.notifier).state = {};
                },
              )
            : null,
        actions: [
          if (selectionMode)
            IconButton(
              icon: Icon(Icons.delete, color: Colors.white),
              onPressed: _deleteSelectedCalls,
            )
          else ...[
            IconButton(
              icon: Icon(
                _isSearching ? Icons.close : Icons.search,
                color: Colors.white,
              ),
              onPressed: _toggleSearch,
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          // Filter bar
          if (!selectionMode) CallHistoryFilterBar(),

          // Call list
          Expanded(
            child: callHistoryAsync.when(
              data: (calls) {
                if (filteredCalls.isEmpty) {
                  return CallHistoryEmptyState(
                    message: _searchController.text.isNotEmpty
                        ? 'No calls found'
                        : 'No calls yet',
                  );
                }

                return RefreshIndicator(
                  onRefresh: _handleRefresh,
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    itemCount: filteredCalls.length,
                    itemBuilder: (context, index) {
                      final call = filteredCalls[index];
                      final isSelected = selectedCalls.contains(call.messageId);

                      return CallHistoryItem(
                        call: call,
                        isSelected: isSelected,
                        selectionMode: selectionMode,
                        onTap: () {
                          if (selectionMode) {
                            // Toggle selection
                            final newSelection = {...selectedCalls};
                            if (isSelected) {
                              newSelection.remove(call.messageId);
                            } else {
                              newSelection.add(call.messageId);
                            }
                            ref.read(selectedCallsProvider.notifier).state =
                                newSelection;
                          } else {
                            // Show options
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.transparent,
                              builder: (context) =>
                                  CallOptionsBottomSheet(call: call),
                            );
                          }
                        },
                        onLongPress: () {
                          if (!selectionMode) {
                            ref.read(selectionModeProvider.notifier).state =
                                true;
                            ref.read(selectedCallsProvider.notifier).state = {
                              call.messageId,
                            };
                          }
                        },
                      );
                    },
                  ),
                );
              },
              loading: () => Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(Color(0xFF667eea)),
                ),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 60, color: Colors.red),
                    SizedBox(height: 16),
                    Text(
                      'Error loading call history',
                      style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                    ),
                    SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _handleRefresh,
                      child: Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: selectionMode
          ? null
          : Padding(
              padding: EdgeInsets.only(bottom: fabBottomMargin),
              child: FloatingActionButton(
                onPressed: _showNewCallBottomSheet,
                backgroundColor: Color(0xFF667eea),
                child: Icon(Icons.add_call, color: Colors.white),
              ),
            ),
    );
  }
}
