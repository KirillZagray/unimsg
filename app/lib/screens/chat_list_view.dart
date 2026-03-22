import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chats_provider.dart';

class ChatListView extends StatefulWidget {
  final String messenger;

  ChatListView({required this.messenger});

  @override
  State<ChatListView> createState() => _ChatListViewState();
}

class _ChatListViewState extends State<ChatListView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatsProvider>(context, listen: false).loadChats(widget.messenger);
    });
  }

  @override
  void didUpdateWidget(ChatListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.messenger != widget.messenger) {
      Provider.of<ChatsProvider>(context, listen: false).loadChats(widget.messenger);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatsProvider>(
      builder: (context, provider, _) {
        if (provider.loading) {
          return Center(child: CircularProgressIndicator());
        }

        if (provider.chats.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Нет чатов', style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: provider.chats.length,
          itemBuilder: (context, index) {
            final chat = provider.chats[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: chat.avatarUrl != null
                  ? NetworkImage(chat.avatarUrl!)
                  : null,
                child: chat.avatarUrl == null ? Text(chat.name[0]) : null,
              ),
              title: Text(chat.name),
              subtitle: Text(chat.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(chat.time, style: TextStyle(fontSize: 12, color: Colors.grey)),
                  if (chat.unreadCount > 0)
                    Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        chat.unreadCount.toString(),
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                ],
              ),
              onTap: () {
                Navigator.pushNamed(context, '/chat', arguments: {
                  'chatId': chat.id,
                  'messenger': widget.messenger,
                });
              },
            );
          },
        );
      },
    );
  }
}
