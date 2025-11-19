// lib/screens/shopping_list_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../models/user_profile.dart'; // Importa tu modelo

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final TextEditingController _itemController = TextEditingController();

  void _addItem() {
    // --- Obtener familiaID (solo cuando se necesita, con listen: false) ---
    final userProfile = Provider.of<UserProfile>(context, listen: false);
    final String familiaID = userProfile.familiaID;
    // ------------------------------------------------------------------

    final String itemName = _itemController.text.trim();
    if (itemName.isNotEmpty) {
      FirebaseFirestore.instance
          .collection('families')
          .doc(familiaID)
          .collection('shoppingList')
          .add({
            'nombre': itemName,
            'comprado': false,
            'timestamp': FieldValue.serverTimestamp(),
          });
      _itemController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  // --- CAMBIO 1: Nueva función para borrar ítems completados ---
  Future<void> _clearCompletedItems() async {
    // Opcional: Mostrar un diálogo de confirmación
    // showDialog(...);

    final userProfile = Provider.of<UserProfile>(context, listen: false);
    final String familiaID = userProfile.familiaID;

    // Usamos una 'WriteBatch' para eliminar múltiples documentos en una
    // sola operación. Es mucho más eficiente.
    final batch = FirebaseFirestore.instance.batch();

    final collectionRef = FirebaseFirestore.instance
        .collection('families')
        .doc(familiaID)
        .collection('shoppingList');

    try {
      // 1. Obtenemos todos los documentos marcados como 'comprado'
      final querySnapshot = await collectionRef
          .where('comprado', isEqualTo: true)
          .get();

      // 2. Añadimos cada uno al 'batch' para eliminarlos
      for (var doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 3. Ejecutamos la eliminación de todos a la vez
      await batch.commit();
    } catch (e) {
      // Opcional: Mostrar un error si algo falla
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al limpiar la lista: $e')),
        );
      }
    }
  }
  // -----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    // --- Obtener datos del usuario desde Provider ---
    final userProfile = Provider.of<UserProfile>(context);
    final String familiaID = userProfile.familiaID;
    // ------------------------------------------------

    final Stream<QuerySnapshot> itemsStream = FirebaseFirestore.instance
        .collection('families')
        .doc(familiaID)
        .collection('shoppingList')
        .orderBy('timestamp', descending: true)
        .snapshots();

    return Scaffold(
      // --- CAMBIO 2: Añadimos el botón de 'limpiar' a la AppBar ---
      appBar: AppBar(
        title: const Text('Lista de Compras'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Limpiar ítems comprados',
            onPressed: _clearCompletedItems, // Llama a la nueva función
          ),
        ],
      ),
      // -----------------------------------------------------------
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: itemsStream,
              builder:
                  (
                    BuildContext context,
                    AsyncSnapshot<QuerySnapshot> snapshot,
                  ) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text('Error al cargar la lista'),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text('La lista está vacía.'));
                    }

                    // Ordenamos la lista en Dart
                    final docs = snapshot.data!.docs;
                    docs.sort((a, b) {
                      Map<String, dynamic> dataA =
                          a.data()! as Map<String, dynamic>;
                      Map<String, dynamic> dataB =
                          b.data()! as Map<String, dynamic>;
                      bool boughtA = dataA['comprado'] ?? false;
                      bool boughtB = dataB['comprado'] ?? false;

                      if (!boughtA && boughtB) return -1;
                      if (boughtA && !boughtB) return 1;
                      return 0;
                    });

                    return ListView(
                      padding: const EdgeInsets.only(
                        top: 8.0,
                        bottom: 8.0,
                      ), // Padding
                      children: docs.map((DocumentSnapshot document) {
                        Map<String, dynamic> data =
                            document.data()! as Map<String, dynamic>;
                        String itemID = document.id;
                        bool isBought = data['comprado'] ?? false;

                        // --- CAMBIO 3: Usamos un Card para un mejor look ---
                        // (Esto recupera el estilo que definimos en el Tema)
                        return Card(
                          child: ListTile(
                            title: Text(
                              data['nombre'] ?? 'Sin nombre',
                              style: TextStyle(
                                decoration: isBought
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: isBought ? Colors.grey[600] : null,
                                fontWeight: isBought
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                              ),
                            ),
                            // 4. Checkbox al inicio (más limpio)
                            leading: Checkbox(
                              value: isBought,
                              activeColor: Theme.of(context).primaryColor,
                              onChanged: (bool? value) {
                                FirebaseFirestore.instance
                                    .collection('families')
                                    .doc(familiaID)
                                    .collection('shoppingList')
                                    .doc(itemID)
                                    .update({'comprado': value ?? false});
                              },
                            ),
                            // 5. Mantenemos el borrado con long press
                            onLongPress: () {
                              FirebaseFirestore.instance
                                  .collection('families')
                                  .doc(familiaID)
                                  .collection('shoppingList')
                                  .doc(itemID)
                                  .delete();
                            },
                          ),
                        );
                        // ------------------------------------------------
                      }).toList(),
                    );
                  },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _itemController,
                    decoration: const InputDecoration(
                      hintText: 'Añadir ítem...',
                      // border: InputBorder.none, // El tema global ya lo maneja
                    ),
                    onSubmitted: (_) => _addItem(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle),
                  color: Theme.of(context).primaryColor,
                  onPressed: _addItem,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
