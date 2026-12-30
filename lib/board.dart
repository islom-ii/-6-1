import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';

import 'colors.dart';

typedef Message = ({String text, int createdAt, String key});

List<Message> parseMessages(Object? data) {
  final result = <Message>[];
  if (data is Map) {
    for (final entry in data.entries) {
      if (entry.value case {
        'text': final String text,
        'createdAt': final int createdAt,
      }) {
        result.add((
          text: text,
          createdAt: createdAt,
          key: entry.key.toString(),
        ));
      }
    }
  }
  result.sort((a, b) {
    final order = a.createdAt.compareTo(b.createdAt);
    return order == 0 ? a.key.compareTo(b.key) : order;
  });
  return result;
}

class Board extends StatefulWidget {
  const Board({super.key, required this.ref, required this.local});
  final DatabaseReference? ref;
  final List<Message> local;
  @override
  State<Board> createState() => _BoardState();
}

class _BoardState extends State<Board> {
  final input = TextEditingController();
  late final events = widget.ref?.onValue;
  bool sending = false;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final text = input.text.trim();
    if (text.isEmpty || sending) return;
    final ref = widget.ref;
    setState(() => sending = true);
    try {
      if (ref == null) {
        widget.local.add((
          text: text,
          createdAt: DateTime.now().millisecondsSinceEpoch,
          key: widget.local.length.toString(),
        ));
      } else {
        await ref.push().set({
          'text': text,
          'createdAt': ServerValue.timestamp,
        });
      }
      if (mounted) input.clear();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Не удалось отправить. Проверьте соединение и права доступа.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: paper,
      foregroundColor: ink,
      title: const Text(
        'Доска сообщений',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              if (events == null)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'Локальный чат · До перезапуска приложения',
                    style: TextStyle(color: muted),
                    textAlign: TextAlign.center,
                  ),
                ),
              Expanded(
                child: events == null
                    ? messages(widget.local)
                    : StreamBuilder<DatabaseEvent>(
                        stream: events,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return const Center(
                              child: Text('Не удалось загрузить сообщения'),
                            );
                          }
                          if (!snapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(color: orange),
                            );
                          }
                          return messages(
                            parseMessages(snapshot.data!.snapshot.value),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: input,
                        readOnly: sending,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => send(),
                        decoration: InputDecoration(
                          hintText: 'Сообщение…',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ValueListenableBuilder(
                      valueListenable: input,
                      builder: (context, value, child) => FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: ink,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          minimumSize: const Size(48, 52),
                        ),
                        onPressed: sending || value.text.trim().isEmpty
                            ? null
                            : send,
                        child: sending
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Отправить'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget messages(List<Message> items) {
    if (items.isEmpty) {
      return const Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 44,
                backgroundColor: Color(0xffffe3d4),
                child: Icon(Icons.forum_rounded, color: orange, size: 40),
              ),
              SizedBox(height: 18),
              Text(
                'Сообщений пока нет',
                style: TextStyle(
                  color: ink,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text('Напишите первым', style: TextStyle(color: muted)),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final message = items[items.length - 1 - index];
        final date = DateTime.fromMillisecondsSinceEpoch(message.createdAt);
        return Align(
          alignment: Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(top: 10, right: 24),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
                bottomLeft: Radius.circular(5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.text,
                  style: const TextStyle(color: ink, fontSize: 17),
                ),
                const SizedBox(height: 4),
                Text(
                  TimeOfDay.fromDateTime(date).format(context),
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
