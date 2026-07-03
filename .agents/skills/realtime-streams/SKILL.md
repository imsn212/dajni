---
name: realtime-streams
description: >
  Handle real-time data using Dart Streams, WebSockets, and Firestore Snapshots. Covers
  StreamBuilder, Riverpod StreamProvider, managing subscriptions, preventing memory leaks,
  and handling reconnection logic.
---

# Real-time Streams & WebSockets

## Purpose

Standard HTTP requests are one-way (Client asks, Server responds). Real-time apps (Chat, Live Scores, IoT Dashboards, Collaborative editing) require persistent connections where the server pushes data to the client instantly. This skill covers handling Dart `Stream`s from Firestore or WebSockets efficiently without leaking memory.

## When to Activate

- Implementing Chat or Messaging features
- Listening to live Firestore documents/collections (e.g., `snapshots()`)
- Connecting to a WebSocket (`ws://` or `wss://`) server
- Processing continuous data (e.g., GPS location updates, Bluetooth sensors)

## When NOT to Activate

- Fetching a list of products that updates once a week (use standard HTTP/Future + caching instead to save battery and connections)

---

## 1. Consuming Streams (The Riverpod Way)

Do not use `StreamBuilder` manually in your widgets if you are using Riverpod. `StreamProvider` handles subscription lifecycle, error states, and caching automatically.

```dart
// 1. Define the Stream in the Repository
class ChatRepository {
  Stream<List<Message>> watchMessages(String chatId) {
    return FirebaseFirestore.instance
        .collection('chats/$chatId/messages')
        .orderBy('timestamp')
        .snapshots() // This is a real-time stream!
        .map((snap) => snap.docs.map((doc) => Message.fromFirestore(doc)).toList());
  }
}

// 2. Create the StreamProvider
@riverpod
Stream<List<Message>> chatMessages(Ref ref, String chatId) {
  return ref.watch(chatRepositoryProvider).watchMessages(chatId);
}

// 3. Consume in UI
class ChatScreen extends ConsumerWidget {
  const ChatScreen({required this.chatId});
  final String chatId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The provider automatically manages the stream subscription!
    final messagesStream = ref.watch(chatMessagesProvider(chatId));

    return messagesStream.when(
      data: (messages) => ListView.builder(
        itemCount: messages.length,
        itemBuilder: (_, i) => MessageBubble(message: messages[i]),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}
```

---

## 2. Managing Subscriptions Manually

If you *must* manage a stream outside of Riverpod (e.g., in a BLoC or a StatefulWidget), you **MUST** cancel the subscription.

```dart
class _LiveLocationState extends State<LiveLocationWidget> {
  StreamSubscription<Position>? _positionSubscription;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    _positionSubscription = Geolocator.getPositionStream().listen(
      (Position position) {
        setState(() => _currentPosition = position);
      },
      onError: (error) => print('Error: $error'),
    );
  }

  @override
  void dispose() {
    // CRITICAL: Prevent memory leaks and background battery drain
    _positionSubscription?.cancel();
    super.dispose();
  }
}
```

---

## 3. WebSockets (Raw TCP Streams)

If you aren't using Firestore, you will likely use standard WebSockets (`web_socket_channel`).

```yaml
dependencies:
  web_socket_channel: ^2.4.0
```

```dart
// data/datasources/websocket_client.dart
import 'package:web_socket_channel/web_socket_channel.dart';

class PricingWebSocket {
  WebSocketChannel? _channel;
  
  // Expose the stream to the rest of the app
  Stream<dynamic>? get stream => _channel?.stream;

  void connect(String url) {
    _channel = WebSocketChannel.connect(Uri.parse(url));
  }

  void sendMessage(String message) {
    _channel?.sink.add(message);
  }

  void disconnect() {
    _channel?.sink.close();
  }
}
```

### Handling Reconnections
Raw WebSockets drop constantly. You must implement reconnection logic.

```dart
void connect(String url) {
  _channel = WebSocketChannel.connect(Uri.parse(url));
  
  _channel!.stream.listen(
    (data) { /* Handle data */ },
    onDone: () {
      print('Connection closed. Reconnecting in 5s...');
      Future.delayed(const Duration(seconds: 5), () => connect(url));
    },
    onError: (error) {
      print('Error. Reconnecting in 5s...');
      Future.delayed(const Duration(seconds: 5), () => connect(url));
    }
  );
}
```
*(Note: For production WebSocket usage, consider libraries like `web_socket_client` which handle automatic retries and backoff).*

---

## 4. Stream Transformations

You rarely want to pass the raw stream data directly to the UI. Transform it first.

```dart
Stream<int> getActiveUserCount() {
  return _webSocket.stream
      .map((jsonString) => jsonDecode(jsonString)) // Parse JSON
      .where((data) => data['type'] == 'user_count') // Filter events
      .map((data) => data['count'] as int) // Extract specific data
      .distinct(); // Only emit if the count actually changed!
}
```

---

## Anti-Patterns

❌ **Failing to cancel Subscriptions** — This is the #1 cause of memory leaks in Flutter. A stream listener will keep a `StatefulWidget` or `BLoC` alive in memory forever, even after the user navigates away.
❌ **Using Streams for one-off requests** — If you just need to get the user's profile once, use a `Future` (e.g., Firestore `.get()`), not a `Stream` (Firestore `.snapshots()`). Streams cost battery and keep connections open.
❌ **Nested StreamBuilders** — Visually messy and hard to manage loading states. Combine streams in your domain/data layer using `rxdart` (e.g., `CombineLatestStream`) and expose a single stream to the UI.

---

## Implementation Checklist

- [ ] `StreamProvider` (Riverpod) is preferred over manual `StreamBuilder`.
- [ ] If subscribing manually (`.listen()`), the `StreamSubscription` is canceled in `dispose()`.
- [ ] WebSocket connections have automatic reconnection logic (exponential backoff recommended).
- [ ] Incoming stream data is parsed and mapped to Domain Entities before reaching the UI.
- [ ] `distinct()` is used where appropriate to prevent redundant UI rebuilds on identical stream events.

---

## References

- [Dart Streams Tutorial](https://dart.dev/tutorials/language/streams)
- [web_socket_channel Package](https://pub.dev/packages/web_socket_channel)
- [RxDart (Advanced Stream manipulation)](https://pub.dev/packages/rxdart)
