import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:telephony/telephony.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

final Telephony telephony = Telephony.instance;

void main() {
  runApp(const MainApp());
}

@pragma('vm:entry-point')
void onBackgroundMessage(SmsMessage message) {
  debugPrint('Background message received: ${message.body ?? ''}');
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  bool? _permissionsGranted;
  String? _lastMessage;
  bool _isListening = false;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _messageController.addListener(_onMessageChanged);
    initSms();
  }

  @override
  void dispose() {
    _toController.dispose();
    _messageController.removeListener(_onMessageChanged);
    _messageController.dispose();
    super.dispose();
  }

  void _onMessageChanged() {
    if (mounted) setState(() {});
  }

  void initSms() async {
    try {
      final bool? granted = await telephony.requestPhoneAndSmsPermissions;
      if (!mounted) return;
      setState(() {
        _permissionsGranted = granted == true;
      });

      if (granted == true && !_isListening) {
        _isListening = true;
        telephony.listenIncomingSms(
          onNewMessage: (SmsMessage message) {
            debugPrint('New message received: ${message.body ?? ''}');
            if (!mounted) return;
            setState(() {
              _lastMessage = message.body ?? '';
            });
          },
          onBackgroundMessage: onBackgroundMessage,
        );
      }
    } catch (e, st) {
      debugPrint('initSms error: $e\n$st');
    }
  }

  int _estimateSegments(String text) {
    final len = text.length;
    if (len == 0) return 0;
    if (len <= 160) return 1;
    return 1 + ((len - 160 + 152) ~/ 153);
  }

  Future<void> sendSms() async {
    final form = _formKey.currentState;
    if (form == null) return;

    if (_permissionsGranted != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Grant SMS/Phone permissions first (tap Listen).')),
      );
      return;
    }

    if (!form.validate()) return;

    final to = _toController.text.trim().replaceAll(' ', '');
    final msg = _messageController.text;

    setState(() => _sending = true);
    try {
      await telephony.sendSms(to: to, message: msg);
      debugPrint('SMS sent to $to');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Expanded(child: Text('SMS sent successfully')),
            ],
          ),
        ),
      );
    } catch (e, st) {
      debugPrint('Failed to send SMS: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Failed to send SMS: $e')),
              ],
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _pickContact() async {
    try {
      final granted = await FlutterContacts.requestPermission(readonly: true);
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Contacts permission denied')),
          );
        }
        return;
      }

      Contact? contact = await FlutterContacts.openExternalPick();

      if (contact == null) {
        final contacts = await FlutterContacts.getContacts(withProperties: true);
        if (!mounted) return;
        contact = await showModalBottomSheet<Contact?>(
          context: context,
          isScrollControlled: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder: (ctx) {
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.7,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (_, controller) {
                return Column(
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(2)),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.contacts, color: Colors.indigo),
                          const SizedBox(width: 8),
                          const Text('Select contact', style: TextStyle(fontWeight: FontWeight.w600)),
                          const Spacer(),
                          IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close))
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView.builder(
                        controller: controller,
                        itemCount: contacts.length,
                        itemBuilder: (_, i) {
                          final cc = contacts[i];
                          final title = cc.displayName.trim();
                          final subtitle = (cc.phones.isNotEmpty) ? cc.phones.first.number : '';
                          return ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                            title: Text(title.isEmpty ? 'Unnamed' : title),
                            subtitle: Text(subtitle),
                            onTap: () => Navigator.pop(ctx, cc),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      }

      if (contact == null) return;

      String? number;
      if (contact.phones.isNotEmpty) {
        number = contact.phones.first.number;
      }

      if (number == null || number.trim().isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Selected contact has no phone number: ${contact.displayName}')),
          );
        }
        return;
      }

      final normalized = number.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (mounted) {
        _toController.text = normalized;
      }
    } catch (e, st) {
      debugPrint('Contact pick error: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick contact: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool granted = _permissionsGranted == true;
    final String lastMsg = (_lastMessage == null || _lastMessage!.isEmpty) ? 'None' : _lastMessage!;

    final int charCount = _messageController.text.length;
    final int segs = _estimateSegments(_messageController.text);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontWeight: FontWeight.w700),
          titleMedium: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('SMS Center'),
          centerTitle: true,
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFEEF2FF), Color(0xFFE0EAFF), Color(0xFFF8FAFF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Permissions + Listener card
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  gradient: LinearGradient(
                                    colors: granted
                                        ? [Colors.greenAccent.shade400, Colors.green.shade600]
                                        : [Colors.orangeAccent.shade400, Colors.orange.shade600],
                                  ),
                                ),
                                child: const Icon(Icons.sms, color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Permissions',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      granted
                                          ? 'SMS and Phone permissions granted'
                                          : 'Permissions not granted. Tap Listen to request.',
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: initSms,
                                icon: Icon(granted ? Icons.hearing : Icons.sms),
                                label: Text(granted ? 'Listening' : 'Listen'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Compose card
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.edit_note, color: Colors.indigo),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Compose SMS',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const Spacer(),
                                    if (charCount > 0)
                                      Chip(
                                        label: Text('$charCount chars • ~${segs == 0 ? 1 : segs} SMS'),
                                        backgroundColor: Colors.indigo.withOpacity(0.08),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _toController,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
                                  ],
                                  decoration: InputDecoration(
                                    labelText: 'Recipient Number',
                                    hintText: '+2348012345678',
                                    prefixIcon: const Icon(Icons.person_outline),
                                    suffixIcon: IconButton(
                                      tooltip: 'Pick from contacts',
                                      icon: const Icon(Icons.contacts_outlined),
                                      onPressed: _pickContact,
                                    ),
                                    filled: true,
                                    fillColor: Colors.indigo.withOpacity(0.05),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  validator: (value) {
                                    final raw = (value ?? '').trim();
                                    if (raw.isEmpty) return 'Enter a phone number';
                                    final normalized = raw.replaceAll(' ', '');
                                    final reg = RegExp(r'^\+?\d{6,15}$');
                                    if (!reg.hasMatch(normalized)) {
                                      return 'Enter a valid phone number (6-15 digits)';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _messageController,
                                  keyboardType: TextInputType.multiline,
                                  textInputAction: TextInputAction.newline,
                                  maxLines: 6,
                                  minLines: 4,
                                  decoration: InputDecoration(
                                    labelText: 'Message',
                                    hintText: 'Type your message here…',
                                    alignLabelWithHint: true,
                                    prefixIcon: const Icon(Icons.message_outlined),
                                    filled: true,
                                    fillColor: Colors.indigo.withOpacity(0.05),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  validator: (value) {
                                    final v = (value ?? '').trim();
                                    if (v.isEmpty) return 'Message cannot be empty';
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: _sending ? null : sendSms,
                                        icon: _sending
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2.5,
                                                  valueColor: AlwaysStoppedAnimation(Colors.white),
                                                ),
                                              )
                                            : const Icon(Icons.send_rounded),
                                        label: Text(_sending ? 'Sending…' : 'Send SMS'),
                                        style: FilledButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    IconButton.filledTonal(
                                      onPressed: _sending
                                          ? null
                                          : () {
                                              _messageController.clear();
                                            },
                                      icon: const Icon(Icons.clear),
                                      tooltip: 'Clear message',
                                    )
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Last Message card
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.inbox_rounded, color: Colors.indigo),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Last Received Message',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.indigo.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(granted ? Icons.hearing : Icons.hearing_disabled, size: 16, color: Colors.indigo),
                                        const SizedBox(width: 6),
                                        Text(granted ? 'Listening' : 'Not listening'),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.indigo.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  lastMsg,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.center,
                        child: Text(
                          'Built with Flutter',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
