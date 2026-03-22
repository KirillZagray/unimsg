import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chats_provider.dart';
import 'chat_list_view.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final _messengers = [
    {'key': 'telegram', 'icon': '💬', 'name': 'Telegram'},
    {'key': 'whatsapp', 'icon': '📱', 'name': 'WhatsApp'},
    {'key': 'max', 'icon': '💬', 'name': 'MAX'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_messengers[_currentIndex]['name']!),
        actions: [
          IconButton(icon: Icon(Icons.search), onPressed: () {}),
          IconButton(icon: Icon(Icons.notifications), onPressed: () {}),
        ],
      ),
      body: ChatListView(messenger: _messengers[_currentIndex]['key']!),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          Provider.of<ChatsProvider>(context, listen: false)
              .loadChats(_messengers[index]['key']!);
        },
        type: BottomNavigationBarType.fixed,
        items: _messengers.map((m) => BottomNavigationBarItem(
          icon: Text(m['icon']!, style: TextStyle(fontSize: 24)),
          label: m['name'],
        )).toList(),
      ),
    );
  }
}
