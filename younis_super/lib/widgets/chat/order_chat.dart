import 'package:fuodz/utils/safe.dart';
import 'dart:async';

import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/services/http.service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:stacked/stacked.dart';

/// Chat between the customer, the driver and the shop of one order.
/// Messages and pictures are kept on our own backend.
class PeerUser {
  final String? image;
  final String name;
  final String id;

  PeerUser({required this.id, required this.name, this.image});

  ChatUser toChatUser() =>
      ChatUser(id: id, profileImage: image, firstName: name, lastName: "");
}

class ChatEntity {
  final PeerUser mainUser;
  final Map<String, PeerUser> peers;
  final String path;
  final String? title;
  final bool supportMedia;
  final Function(String message, ChatEntity chatEntity) onMessageSent;

  ChatEntity({
    required this.mainUser,
    required this.peers,
    required this.path,
    required this.title,
    required this.onMessageSent,
    this.supportMedia = false,
  });
}

class OrderChatViewModel extends BaseViewModel {
  OrderChatViewModel(this.chatEntity);

  static const _url = "/chat/messages";
  final ChatEntity chatEntity;
  final HttpService _http = HttpService();
  final ImagePicker _picker = ImagePicker();
  final List<ChatMessage> messages = [];
  final Set<int> _known = {};
  int _lastId = 0;
  Timer? _timer;
  bool _loading = false;

  void initialise() async {
    setBusy(true);
    await _load();
    if (disposed) return;
    setBusy(false);
    _timer = Timer.periodic(Duration(seconds: 4), (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loading) return;
    _loading = true;
    try {
      final response = await _http.get(
        _url,
        queryParameters: {"path": chatEntity.path, "after": _lastId},
      );
      if (response.statusCode == 200 && !disposed) {
        final rows = response.data["data"] as List;
        rows.forEach((row) => _add(row));
        if (rows.isNotEmpty) {
          _lastId = rows.last["id"];
          notifyListeners();
        }
      }
    } catch (error) {
      print("chat load error ==> $error");
    }
    _loading = false;
  }

  void _add(Map row) {
    if (!_known.add(row["id"])) return;
    final id = "${row["userId"]}";
    messages.insert(
      0,
      ChatMessage(
        user: chatEntity.peers[id]?.toChatUser() ?? ChatUser(id: id),
        text: row["text"] ?? "",
        createdAt: DateTime.fromMillisecondsSinceEpoch(row["timestamp"]),
        medias: (row["photos"] as List)
            .map((photo) => ChatMedia(
                  url: Safe.str(photo["url"]),
                  fileName: Safe.str(photo["fileName"]),
                  type: MediaType.image,
                ))
            .toList(),
      ),
    );
  }

  Future<void> sendMessage(ChatMessage message) => _send(message.text);

  Future<void> _send(String text, {XFile? photo}) async {
    setBusy(true);
    try {
      final response = await _http.post(
        _url,
        FormData.fromMap({
          "path": chatEntity.path,
          "text": text,
          if (photo != null) "photo": await MultipartFile.fromFile(photo.path),
        }),
      );
      if (response.statusCode == 200) {
        _add(Safe.map(response.data["data"]));
        chatEntity.onMessageSent(text.isEmpty ? "Photo" : text, chatEntity);
      } else {
        setError(response.data is Map ? response.data["message"] : "Error");
      }
    } catch (error) {
      setError("$error");
    }
    if (!disposed) setBusy(false);
  }

  Future<void> pickPhoto(ImageSource source) async {
    try {
      final photo = await _picker.pickImage(source: source, maxWidth: 1600);
      if (photo != null) await _send("", photo: photo);
    } catch (error) {
      print("error selecting image ==> $error");
    }
  }
}

class OrderChatPage extends StatelessWidget {
  const OrderChatPage(this.chatEntity, {Key? key}) : super(key: key);

  final ChatEntity chatEntity;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The chat is drawn for a light page.
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(chatEntity.title ?? ""),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: ViewModelBuilder<OrderChatViewModel>.reactive(
        viewModelBuilder: () => OrderChatViewModel(chatEntity),
        onViewModelReady: (model) => model.initialise(),
        builder: (context, vm, child) {
          if (vm.hasError) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!vm.hasError || !context.mounted) return;
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text("${vm.modelError}")));
              vm.clearErrors();
            });
          }
          return DashChat(
            currentUser: chatEntity.mainUser.toChatUser(),
            onSend: vm.sendMessage,
            messages: vm.messages,
            inputOptions: InputOptions(
              inputTextStyle: TextStyle(color: Colors.black),
              trailing: [
                if (chatEntity.supportMedia) ...[
                  IconButton(
                    icon: Icon(Icons.photo, color: Colors.black),
                    onPressed: () => vm.pickPhoto(ImageSource.gallery),
                  ),
                  IconButton(
                    icon: Icon(Icons.camera_alt, color: Colors.black),
                    onPressed: () => vm.pickPhoto(ImageSource.camera),
                  ),
                ],
              ],
            ),
            messageListOptions: MessageListOptions(
              showDateSeparator: true,
              dateSeparatorFormat: DateFormat(
                  'dd MMM yyyy', Localizations.localeOf(context).languageCode),
              chatFooterBuilder: vm.isBusy
                  ? const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}
