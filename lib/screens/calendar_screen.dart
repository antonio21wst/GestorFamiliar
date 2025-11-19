// lib/screens/calendar_screen.dart
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/user_profile.dart'; // Importa tu modelo

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  // --- Variable para guardar el familiaID ---
  late String familiaID;
  bool _isInit = true; // Para cargar datos solo una vez
  // -------------------------------------------

  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  Map<DateTime, List<String>> _events = {};
  List<String> _selectedEvents = [];

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // No podemos usar Provider en initState, así que lo hacemos aquí
    if (_isInit) {
      // Obtenemos el familiaID del Provider
      familiaID = Provider.of<UserProfile>(context).familiaID;
      _loadEventsFromFirestore(); // Cargamos los eventos con el ID
      _isInit = false;
    }
  }

  void _loadEventsFromFirestore() async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('families')
        .doc(familiaID) // <--- CORREGIDO
        .collection('events')
        .get();

    final Map<DateTime, List<String>> fetchedEvents = {};

    for (var doc in querySnapshot.docs) {
      final data = doc.data();
      final String eventName = data['nombre'] ?? 'Evento';
      final DateTime eventDate = (data['fecha'] as Timestamp).toDate();
      final DateTime normalizedDate = DateTime(
        eventDate.year,
        eventDate.month,
        eventDate.day,
      );

      if (fetchedEvents[normalizedDate] == null) {
        fetchedEvents[normalizedDate] = [];
      }
      fetchedEvents[normalizedDate]!.add(eventName);
    }

    if (mounted) {
      setState(() {
        _events = fetchedEvents;
        _selectedEvents = _getEventsForDay(_selectedDay!);
      });
    }
  }

  List<String> _getEventsForDay(DateTime day) {
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return _events[normalizedDay] ?? [];
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    if (!isSameDay(_selectedDay, selectedDay)) {
      setState(() {
        _selectedDay = selectedDay;
        _focusedDay = focusedDay;
        _selectedEvents = _getEventsForDay(selectedDay);
      });
    }
  }

  void _addEvent(BuildContext context) {
    // Obtenemos el familiaID aquí porque este es un método nuevo
    final String currentFamiliaID = Provider.of<UserProfile>(
      context,
      listen: false,
    ).familiaID;
    final TextEditingController eventController = TextEditingController();
    DateTime eventDate = _selectedDay ?? DateTime.now();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Evento'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: eventController,
              decoration: const InputDecoration(labelText: 'Nombre del evento'),
            ),
            Text('Fecha: ${DateFormat.yMd().format(eventDate)}'),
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
              if (eventController.text.isNotEmpty) {
                DateTime dateToSave = DateTime.utc(
                  eventDate.year,
                  eventDate.month,
                  eventDate.day,
                  12,
                );
                FirebaseFirestore.instance
                    .collection('families')
                    .doc(currentFamiliaID) // <--- CORREGIDO
                    .collection('events')
                    .add({
                      'nombre': eventController.text,
                      'fecha': Timestamp.fromDate(dateToSave),
                    });
                Navigator.of(ctx).pop();
                _loadEventsFromFirestore();
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calendario Familiar')),
      body: Column(
        children: [
          TableCalendar(
            locale: 'es_ES',
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: _onDaySelected,
            eventLoader: _getEventsForDay,
            onFormatChanged: (format) {
              if (_calendarFormat != format) {
                setState(() {
                  _calendarFormat = format;
                });
              }
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
          ),
          const SizedBox(height: 8.0),
          Expanded(
            child: ListView.builder(
              itemCount: _selectedEvents.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 4.0,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: ListTile(title: Text(_selectedEvents[index])),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addEvent(context), // <--- CORREGIDO
        //child: const Icon(Icons.add),
        tooltip: 'Añadir evento',
        child: const Icon(Icons.add),
      ),
    );
  }
}
