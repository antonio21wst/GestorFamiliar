// lib/screens/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../models/user_profile.dart'; // Importa tu modelo

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _sendMessage() {
    // --- Obtener perfil completo (solo cuando se necesita) ---
    final userProfile = Provider.of<UserProfile>(context, listen: false);
    // --------------------------------------------------------

    final String messageText = _chatController.text.trim();
    if (messageText.isNotEmpty) {
      FirebaseFirestore.instance
          .collection('families')
          .doc(userProfile.familiaID) // <--- CORREGIDO
          .collection('chatMessages')
          .add({
            'texto': messageText,
            'enviadoPorID': userProfile.uid, // <--- CORREGIDO
            'enviadoPorNombre': userProfile.nombre, // <--- CORREGIDO
            'timestamp': FieldValue.serverTimestamp(),
          });
      _chatController.clear();

      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- Obtener perfil completo desde Provider ---
    final userProfile = Provider.of<UserProfile>(context);
    final String familiaID = userProfile.familiaID;
    final String currentUserID = userProfile.uid;
    // -----------------------------------------------

    final Stream<QuerySnapshot> chatStream = FirebaseFirestore.instance
        .collection('families')
        .doc(familiaID) // <--- CORREGIDO
        .collection('chatMessages')
        .orderBy('timestamp', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(title: const Text('Chat Familiar')),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: chatStream,
              builder:
                  (
                    BuildContext context,
                    AsyncSnapshot<QuerySnapshot> snapshot,
                  ) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text('Error al cargar mensajes'),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text('Aún no hay mensajes.'));
                    }

                    return ListView(
                      controller: _scrollController,
                      reverse: true,
                      padding: const EdgeInsets.all(8.0),
                      children: snapshot.data!.docs.map((
                        DocumentSnapshot document,
                      ) {
                        Map<String, dynamic> data =
                            document.data()! as Map<String, dynamic>;

                        // --- Lógica de "isMe" ahora es dinámica ---
                        bool isMe =
                            data['enviadoPorID'] ==
                            currentUserID; // <--- CORREGIDO

                        return _buildMessageBubble(
                          data['texto'] ?? '',
                          data['enviadoPorNombre'] ?? 'Anónimo',
                          isMe,
                        );
                      }).toList(),
                    );
                  },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    decoration: const InputDecoration(
                      hintText: 'Escribe un mensaje...',
                      border: InputBorder.none,
                    ),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET MODIFICADO ---
  Widget _buildMessageBubble(String message, String sender, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: isMe ? Colors.blue[100] : Colors.grey[300],
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            //
            // --- ¡MODIFICACIÓN AQUÍ! ---
            // Se quitó la condición 'if (!isMe)' para que el nombre
            // del remitente (sender) se muestre en TODAS las burbujas.
            Text(
              sender,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12.0,
                color: Colors.black54,
              ),
            ),
            // ---------------------------
            //
            Text(message, style: const TextStyle(fontSize: 16.0)),
          ],
        ),
      ),
    );
  }
}
