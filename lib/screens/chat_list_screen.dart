import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:swiftchat_app/models/conversation_preview.dart';
import 'package:swiftchat_app/models/user_model.dart';
import 'package:swiftchat_app/providers/auth_provider.dart';
import 'package:swiftchat_app/screens/chat_screen.dart';
import 'package:swiftchat_app/screens/profile_screen.dart';
import 'package:swiftchat_app/services/firestore_service.dart';
import 'package:swiftchat_app/utils/app_theme.dart';
import 'package:swiftchat_app/widgets/user_tile.dart';

enum ChatFilter { all, withMessages, noMessages }

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final _searchController = TextEditingController();
  ChatFilter _filter = ChatFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final firestoreService = FirestoreService();
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: FuturisticBackground(
        child: SafeArea(
          child: StreamBuilder<List<AppUser>>(
            stream: firestoreService.usersStream(currentUser.uid),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (userSnapshot.hasError) {
                return Center(
                  child: Text(
                    'Unable to load users.\n${userSnapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              final users = userSnapshot.data ?? [];
              return StreamBuilder<List<ConversationPreview>>(
                stream: firestoreService.conversationPreviewsStream(
                  currentUser.uid,
                ),
                builder: (context, previewSnapshot) {
                  final previewError = previewSnapshot.hasError
                      ? previewSnapshot.error.toString()
                      : null;
                  final previews = previewSnapshot.data ?? [];
                  final previewMap = {
                    for (var preview in previews) preview.otherUserId: preview,
                  };
                  final filteredUsers = _applyFilters(users, previewMap);
                  final maxContentWidth = MediaQuery.sizeOf(context).width > 860
                      ? 760.0
                      : double.infinity;

                  return Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxContentWidth),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Messages',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 32,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ProfileScreen(
                                          user: currentUser,
                                          onLogout: () {
                                            authProvider.signOut();
                                            Navigator.of(context).pop();
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.person_outline_rounded,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _stories(users),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                hintText: 'Search conversations...',
                                prefixIcon: Icon(Icons.search),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _chip('All', ChatFilter.all),
                                _chip('With Messages', ChatFilter.withMessages),
                                _chip('New', ChatFilter.noMessages),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (previewError != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              child: Text(
                                'Conversation previews are unavailable right now.',
                                style: TextStyle(
                                  color: Colors.white.withAlpha(180),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          Expanded(
                            child: filteredUsers.isEmpty
                                ? const Center(
                                    child: Text(
                                      'No chats matched your search.',
                                    ),
                                  )
                                : ListView.builder(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      6,
                                      12,
                                      20,
                                    ),
                                    itemCount: filteredUsers.length,
                                    itemBuilder: (context, index) {
                                      final user = filteredUsers[index];
                                      final preview = previewMap[user.uid];
                                      final subtitle =
                                          preview?.lastMessage.isNotEmpty ==
                                              true
                                          ? preview!.lastMessage
                                          : 'Say hello to ${user.name}';
                                      final timeLabel = preview != null
                                          ? DateFormat(
                                              'h:mm a',
                                            ).format(preview.updatedAt)
                                          : '';

                                      return AnimatedSlide(
                                        duration: Duration(
                                          milliseconds: 220 + (index * 20),
                                        ),
                                        offset: const Offset(0, 0),
                                        child: UserTile(
                                          user: user,
                                          subtitle: subtitle,
                                          timeLabel: timeLabel,
                                          hasUnread:
                                              preview?.lastMessage.isNotEmpty ==
                                              true,
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ChatScreen(otherUser: user),
                                              ),
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  List<AppUser> _applyFilters(
    List<AppUser> users,
    Map<String, ConversationPreview> previewMap,
  ) {
    final query = _searchController.text.trim().toLowerCase();
    return users.where((user) {
      final preview = previewMap[user.uid];
      final hasMessage = (preview?.lastMessage ?? '').isNotEmpty;
      final filterMatches =
          _filter == ChatFilter.all ||
          (_filter == ChatFilter.withMessages && hasMessage) ||
          (_filter == ChatFilter.noMessages && !hasMessage);
      final searchMatches =
          query.isEmpty ||
          user.name.toLowerCase().contains(query) ||
          (preview?.lastMessage.toLowerCase().contains(query) ?? false);
      return filterMatches && searchMatches;
    }).toList();
  }

  Widget _chip(String label, ChatFilter value) {
    final selected = _filter == value;
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => setState(() => _filter = value),
      label: Text(label),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textPrimary,
      ),
    );
  }

  Widget _stories(List<AppUser> users) {
    return SizedBox(
      height: 92,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: users.length.clamp(0, 10).toInt(),
        itemBuilder: (context, index) {
          final user = users[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppColors.accent, AppColors.accent2],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withAlpha(60),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 23,
                    backgroundColor: AppColors.panel,
                    child: Text(
                      user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: 56,
                  child: Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
