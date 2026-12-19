import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const TextMeApp());
}

class TextMeApp extends StatefulWidget {
  const TextMeApp({super.key});

  @override
  State<TextMeApp> createState() => _TextMeAppState();
}

class _TextMeAppState extends State<TextMeApp> {
  TextMeUser? _user;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TextMe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5865F2)),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: _user == null
          ? WelcomeScreen(
              onCreateAccount: (user) => setState(() => _user = user),
            )
          : HomeShell(
              user: _user!,
              onSignOut: () => setState(() => _user = null),
              onProfileChanged: (user) => setState(() => _user = user),
            ),
    );
  }
}

class TextMeUser {
  const TextMeUser({
    required this.displayName,
    required this.username,
    required this.textMeId,
  });

  final String displayName;
  final String username;
  final String textMeId;

  TextMeUser copyWith({String? displayName, String? username}) {
    return TextMeUser(
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      textMeId: textMeId,
    );
  }
}

class ChatContact {
  ChatContact({required this.name, required this.textMeId, this.lastMessage = ''});

  final String name;
  final String textMeId;
  String lastMessage;
  final List<String> messages = [];
}

String _normalizeUsername(String value) {
  return value.trim().replaceFirst(RegExp(r'^@'), '');
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({required this.onCreateAccount, super.key});

  final ValueChanged<TextMeUser> onCreateAccount;

  void _showGoogleSetupMessage(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Google sign-in setup needed'),
        content: const Text(
          'Google authentication is not connected yet. Configure Firebase '
          'Authentication and the Google sign-in provider to enable this.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.forum_rounded,
                      size: 42,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'TextMe',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Message and call your people.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 36),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showGoogleSetupMessage(context),
                      icon: const Icon(Icons.g_mobiledata, size: 28),
                      label: const Text('Continue with Google'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => CreateAccountScreen(
                            onCreateAccount: onCreateAccount,
                          ),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Create an account with a username'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'This starter stores your profile on this device only. '
                    'TextMe IDs are demo IDs, not phone numbers.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({required this.onCreateAccount, super.key});

  final ValueChanged<TextMeUser> onCreateAccount;

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _createAccount() {
    if (!_formKey.currentState!.validate()) return;

    final id = 100000 + Random.secure().nextInt(900000);
    final user = TextMeUser(
      displayName: _nameController.text.trim(),
      username: _normalizeUsername(_usernameController.text),
      textMeId: 'TM-$id',
    );
    Navigator.pop(context);
    widget.onCreateAccount(user);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create your profile')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Make it yours',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text('Choose a name and a username.'),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Your name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) => value == null || value.trim().isEmpty
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _usernameController,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        prefixText: '@',
                        prefixIcon: Icon(Icons.alternate_email),
                      ),
                      validator: (value) {
                        final username = _normalizeUsername(value ?? '');
                        if (!RegExp(r'^[a-zA-Z0-9_]{3,20}$')
                            .hasMatch(username)) {
                          return 'Use 3-20 letters, numbers, or underscores';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _createAccount,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text('Create account'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'A demo TextMe ID will be created for your profile. '
                      'Username availability and ID uniqueness require a server.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    required this.user,
    required this.onSignOut,
    required this.onProfileChanged,
    super.key,
  });

  final TextMeUser user;
  final VoidCallback onSignOut;
  final ValueChanged<TextMeUser> onProfileChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  final List<ChatContact> _contacts = [];

  Future<void> _addConversation() async {
    final contact = await showDialog<ChatContact>(
      context: context,
      builder: (context) => const AddContactDialog(),
    );
    if (contact != null && mounted) {
      setState(() => _contacts.insert(0, contact));
      _openConversation(contact);
    }
  }

  Future<void> _openConversation(ChatContact contact) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ConversationScreen(
          contact: contact,
          onLastMessageChanged: (message) {
            if (mounted) setState(() => contact.lastMessage = message);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ChatListScreen(contacts: _contacts, onOpen: _openConversation),
      const CallsScreen(),
      ProfileScreen(
        user: widget.user,
        onSignOut: widget.onSignOut,
        onProfileChanged: widget.onProfileChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: _addConversation,
              tooltip: 'New conversation',
              child: const Icon(Icons.edit),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Chats',
          ),
          NavigationDestination(
            icon: Icon(Icons.call_outlined),
            selectedIcon: Icon(Icons.call),
            label: 'Calls',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({required this.contacts, required this.onOpen, super.key});

  final List<ChatContact> contacts;
  final ValueChanged<ChatContact> onOpen;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: contacts.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.forum_outlined,
                      size: 56,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your conversations start here',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tap the compose button to start a chat with someone '
                      'using their TextMe ID.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              itemCount: contacts.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
              itemBuilder: (context, index) {
                final contact = contacts[index];
                return ListTile(
                  leading: CircleAvatar(
                    child: Text(contact.name.characters.first.toUpperCase()),
                  ),
                  title: Text(contact.name),
                  subtitle: Text(
                    contact.lastMessage.isEmpty
                        ? contact.textMeId
                        : contact.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => onOpen(contact),
                );
              },
            ),
    );
  }
}

class AddContactDialog extends StatefulWidget {
  const AddContactDialog({super.key});

  @override
  State<AddContactDialog> createState() => _AddContactDialogState();
}

class _AddContactDialogState extends State<AddContactDialog> {
  final _nameController = TextEditingController();
  final _idController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    super.dispose();
  }

  void _add() {
    if (_nameController.text.trim().isEmpty ||
        _idController.text.trim().isEmpty) {
      return;
    }
    Navigator.pop(
      context,
      ChatContact(
        name: _nameController.text.trim(),
        textMeId: _idController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Start a conversation'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Contact name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _idController,
            decoration: const InputDecoration(labelText: 'Their TextMe ID'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _add, child: const Text('Start chat')),
      ],
    );
  }
}

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    required this.contact,
    required this.onLastMessageChanged,
    super.key,
  });

  final ChatContact contact;
  final ValueChanged<String> onLastMessageChanged;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _send() {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;
    setState(() {
      widget.contact.messages.add(message);
      _messageController.clear();
    });
    widget.onLastMessageChanged(message);
  }

  void _showCallNotice(String type) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$type call'),
        content: Text(
          'Calling ${widget.contact.name} will be available when TextMe '
          'has a real-time calling service configured.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.contact.name),
            Text(
              widget.contact.textMeId,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Voice call',
            onPressed: () => _showCallNotice('Voice'),
            icon: const Icon(Icons.call_outlined),
          ),
          IconButton(
            tooltip: 'Video call',
            onPressed: () => _showCallNotice('Video'),
            icon: const Icon(Icons.videocam_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: widget.contact.messages.isEmpty
                ? const Center(
                    child: Text('Say hello to start the conversation.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: widget.contact.messages.length,
                    itemBuilder: (context, index) => Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(widget.contact.messages[index]),
                      ),
                    ),
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 1,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Message',
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Send message',
                    onPressed: _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CallsScreen extends StatelessWidget {
  const CallsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calls')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Your call history will appear here once audio and video calling '
            'are connected.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    required this.user,
    required this.onSignOut,
    required this.onProfileChanged,
    super.key,
  });

  final TextMeUser user;
  final VoidCallback onSignOut;
  final ValueChanged<TextMeUser> onProfileChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final _nameController = TextEditingController(
    text: widget.user.displayName,
  );

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.displayName != widget.user.displayName) {
      _nameController.text = widget.user.displayName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    widget.onProfileChanged(widget.user.copyWith(displayName: name));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated on this device')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 42,
              child: Text(
                widget.user.displayName.characters.first.toUpperCase(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ),
          const SizedBox(height: 28),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Display name'),
          ),
          const SizedBox(height: 16),
          InputDecorator(
            decoration: const InputDecoration(labelText: 'Username'),
            child: Text('@${widget.user.username}'),
          ),
          const SizedBox(height: 16),
          InputDecorator(
            decoration: const InputDecoration(labelText: 'TextMe ID'),
            child: Text(widget.user.textMeId),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _saveProfile, child: const Text('Save profile')),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
          const SizedBox(height: 20),
          Text(
            'Profile changes and sign-in are currently local demo behavior; '
            'they are not saved to an account or synced to other devices.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
