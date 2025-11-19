// lib/screens/tasks_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/user_profile.dart'; // Importa tu modelo

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  List<UserProfile> _familyMembers = [];
  bool _isLoadingMembers = true;
  late String _familiaID;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String currentFamiliaID = Provider.of<UserProfile>(context).familiaID;
    if (_isLoadingMembers || _familiaID != currentFamiliaID) {
      _familiaID = currentFamiliaID;
      _loadFamilyMembers();
    }
  }

  Future<void> _loadFamilyMembers() async {
    if (mounted) {
      setState(() {
        _isLoadingMembers = true;
      });
    }
    List<UserProfile> members = [];
    try {
      final usersSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('familiaID', isEqualTo: _familiaID)
          .get();
      for (var doc in usersSnapshot.docs) {
        members.add(
          UserProfile.fromFirestore(doc.data() as Map<String, dynamic>, doc.id),
        );
      }
    } catch (e) {
      print("Error cargando miembros: $e");
    }
    if (mounted) {
      setState(() {
        _familyMembers = members;
        _isLoadingMembers = false;
      });
    }
  }

  // --- CAMBIO 5: Nueva función para limpiar tareas completadas ---
  Future<void> _clearCompletedTasks() async {
    final batch = FirebaseFirestore.instance.batch();
    final collectionRef = FirebaseFirestore.instance
        .collection('families')
        .doc(_familiaID)
        .collection('tasks');

    try {
      // 1. Buscamos todas las tareas completadas
      final querySnapshot = await collectionRef
          .where('estado', isEqualTo: 'completado')
          .get();

      if (querySnapshot.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No hay tareas completadas para limpiar.'),
          ),
        );
        return;
      }

      // 2. Las añadimos al batch para borrarlas
      for (var doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }

      // 3. Ejecutamos el borrado
      await batch.commit();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tareas completadas eliminadas.')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al limpiar tareas: $e')));
      }
    }
  }
  // -----------------------------------------------------------

  void _addTask(BuildContext context) {
    final TextEditingController taskController = TextEditingController();
    DateTime? selectedDate;
    String? selectedMemberID = "Nadie";
    final nobody = UserProfile(
      uid: "Nadie",
      nombre: "Nadie",
      email: "",
      familiaID: "",
    );
    List<UserProfile> dropdownMembers = [nobody] + _familyMembers;

    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Nueva Tarea'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: taskController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de la tarea',
                    ),
                    autofocus: true,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedMemberID,
                    decoration: const InputDecoration(labelText: 'Asignar a'),
                    items: dropdownMembers.map((member) {
                      return DropdownMenuItem<String>(
                        value: member.uid,
                        child: Text(member.nombre),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setDialogState(() {
                        selectedMemberID = newValue;
                      });
                    },
                  ),
                  TextButton(
                    child: const Text('Seleccionar fecha límite'),
                    onPressed: () async {
                      selectedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: const Text('Cancelar'),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
                TextButton(
                  child: const Text('Guardar'),
                  onPressed: () {
                    final String taskName = taskController.text.trim();
                    final selectedMember = dropdownMembers.firstWhere(
                      (m) => m.uid == selectedMemberID,
                      orElse: () => nobody,
                    );

                    if (taskName.isNotEmpty) {
                      FirebaseFirestore.instance
                          .collection('families')
                          .doc(_familiaID)
                          .collection('tasks')
                          .add({
                            'titulo': taskName,
                            'estado': 'pendiente',
                            'asignadoA_id': selectedMember.uid,
                            'asignadoA_nombre': selectedMember.nombre,
                            'fechaLimite': selectedDate != null
                                ? Timestamp.fromDate(selectedDate!)
                                : null,
                            // --- CAMBIO 1: Añadimos un timestamp ---
                            'creadoEn': FieldValue.serverTimestamp(),
                            // ------------------------------------
                          });
                      Navigator.of(ctx).pop();
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingMembers) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tareas del Hogar')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // --- CAMBIO 2: Modificamos la consulta ---
    // Quitamos .where() y ordenamos por 'creadoEn'
    final Stream<QuerySnapshot> tasksStream = FirebaseFirestore.instance
        .collection('families')
        .doc(_familiaID)
        .collection('tasks')
        .orderBy(
          'creadoEn',
          descending: true,
        ) // Pedimos todas, ordenadas por fecha
        .snapshots();
    // ---------------------------------------

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tareas del Hogar'),
        // --- CAMBIO 5: Añadimos el botón de "Limpiar" ---
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Limpiar tareas completadas',
            onPressed: _clearCompletedTasks, // Llama a la nueva función
          ),
        ],
        // ----------------------------------------------
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: tasksStream,
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar tareas'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'No hay tareas. ¡Añade una!',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          // --- CAMBIO 3: Ordenamos la lista en Dart ---
          final docs = snapshot.data!.docs;
          docs.sort((a, b) {
            Map<String, dynamic> dataA = a.data()! as Map<String, dynamic>;
            Map<String, dynamic> dataB = b.data()! as Map<String, dynamic>;
            String estadoA = dataA['estado'] ?? 'pendiente';
            String estadoB = dataB['estado'] ?? 'pendiente';

            // Lógica: 'pendiente' viene ANTES que 'completado'
            if (estadoA == 'pendiente' && estadoB == 'completado') {
              return -1; // 'a' va primero
            }
            if (estadoA == 'completado' && estadoB == 'pendiente') {
              return 1; // 'b' va primero
            }
            return 0; // Si son iguales, mantiene el orden de 'creadoEn'
          });
          // -------------------------------------------

          return ListView.builder(
            padding: const EdgeInsets.only(top: 10.0, bottom: 80.0),
            itemCount: docs.length, // Usamos la lista ordenada 'docs'
            itemBuilder: (context, index) {
              DocumentSnapshot document =
                  docs[index]; // Usamos la lista ordenada 'docs'
              Map<String, dynamic> data =
                  document.data()! as Map<String, dynamic>;
              String taskId = document.id;

              String fechaLimiteStr = '';
              if (data['fechaLimite'] != null) {
                DateTime fecha = (data['fechaLimite'] as Timestamp).toDate();
                fechaLimiteStr = 'Límite: ${DateFormat.yMd().format(fecha)}';
              }

              // --- CAMBIO 4: UI Dinámica ---
              bool isCompleted = data['estado'] == 'completado';
              // -----------------------------

              return Card(
                child: ListTile(
                  leading: Checkbox(
                    // 4a. El valor ahora es dinámico
                    value: isCompleted,
                    activeColor: Theme.of(context).primaryColor,
                    // 4b. 'onChanged' ahora alterna el estado
                    onChanged: (bool? value) {
                      FirebaseFirestore.instance
                          .collection('families')
                          .doc(_familiaID)
                          .collection('tasks')
                          .doc(taskId)
                          .update({
                            // Si estaba completada, la pone pendiente.
                            // Si estaba pendiente, la pone completada.
                            'estado': isCompleted ? 'pendiente' : 'completado',
                          });
                    },
                  ),
                  title: Text(
                    data['titulo'] ?? 'Sin título',
                    // 4c. Estilo dinámico (tachado)
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: isCompleted ? Colors.grey[600] : null,
                    ),
                  ),
                  subtitle: Text(
                    'Asignado a: ${data['asignadoA_nombre'] ?? 'Nadie'} - $fechaLimiteStr',
                    // 4d. Estilo dinámico (tachado)
                    style: TextStyle(
                      decoration: isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: isCompleted ? Colors.grey[600] : null,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTask(context),
        tooltip: 'Añadir tarea',
        child: const Icon(Icons.add),
      ),
    );
  }
}
