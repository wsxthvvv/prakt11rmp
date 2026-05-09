import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:prakt11_chat_app/screens/chat_screen.dart';
import 'package:prakt11_chat_app/services/auth_service.dart';
import 'package:prakt11_chat_app/services/chat_service.dart';
import 'package:prakt11_chat_app/services/encryption_service.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _searchController = TextEditingController();
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await AuthService.syncCurrentUserProfile();
        if (mounted) setState(() {});
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не удалось синхронизировать профиль: $e')),
        );
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesSearch(String name, String email) {
    if (_search.isEmpty) return true;
    final q = _search.toLowerCase();
    return name.toLowerCase().contains(q) || email.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Пользователи'),
        actions: [
          IconButton(
            onPressed: () => AuthService.logout(),
            icon: const Icon(Icons.logout),
            tooltip: 'Выйти',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _search = value.trim()),
              decoration: InputDecoration(
                hintText: 'Поиск по имени или email…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _search = '');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: ChatService.usersStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Ошибка: ${snapshot.error}'));
                }

                final docs = snapshot.data?.docs ?? [];
                final others = docs
                    .where((doc) => doc.id != currentUser.uid)
                    .toList()
                  ..sort((a, b) {
                    final ea =
                        (a.data()['email']?.toString() ?? '').toLowerCase();
                    final eb =
                        (b.data()['email']?.toString() ?? '').toLowerCase();
                    return ea.compareTo(eb);
                  });

                if (others.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Других пользователей нет',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final filtered = others.where((doc) {
                  final userData = doc.data();
                  final email = userData['email']?.toString() ?? '';
                  final name = (userData['name']?.toString() ?? '').trim();
                  return _matchesSearch(name, email);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Пользователи не найдены',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, int index) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final doc = filtered[index];
                    final userData = doc.data();
                    final userId = doc.id;
                    final email = userData['email']?.toString() ?? 'Без email';
                    final name = (userData['name']?.toString() ?? '').trim();
                    final displayTitle = name.isNotEmpty ? name : email;
                    final chatId = ChatService.buildChatId(
                      currentUser.uid,
                      userId,
                    );

                    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      stream: ChatService.chatStream(chatId),
                      builder: (context, chatSnapshot) {
                        final chatData = chatSnapshot.data?.data();
                        final encryptedLastMessage =
                            chatData?['lastMessage']?.toString();
                        final lastMessageAt =
                            chatData?['lastMessageAt'] as Timestamp?;
                        final lastMessage = encryptedLastMessage == null
                            ? 'Нет сообщений'
                            : _safeDecrypt(encryptedLastMessage);
                        final lastMessageTime = lastMessageAt == null
                            ? ''
                            : DateFormat('HH:mm').format(lastMessageAt.toDate());

                        final letter = displayTitle.isEmpty
                            ? '?'
                            : displayTitle.substring(0, 1).toUpperCase();

                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    peerId: userId,
                                    peerDisplayName: displayTitle,
                                    peerEmail: email,
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: const Color(0xFFE8F4EA),
                                    foregroundColor: const Color(0xFF4A7C59),
                                    child: Text(letter),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          displayTitle,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        if (name.isNotEmpty)
                                          Text(
                                            email,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        const SizedBox(height: 4),
                                        Text(
                                          lastMessage,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurface
                                                    .withValues(alpha: 0.72),
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (lastMessageTime.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: Text(
                                        lastMessageTime,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium,
                                      ),
                                    ),
                                  Icon(
                                    Icons.chat_bubble_outline,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _safeDecrypt(String encryptedText) {
    try {
      return EncryptionService.decryptText(encryptedText);
    } catch (_) {
      return '[Ошибка расшифровки]';
    }
  }
}
