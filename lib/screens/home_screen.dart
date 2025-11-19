import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Importa las 4 pantallas de los módulos
import 'tasks_screen.dart';
import 'shopping_list_screen.dart';
import 'calendar_screen.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0; // Controla qué pestaña está activa

  // Lista de las pantallas (widgets) que se mostrarán
  // Estas pantallas ya pueden usar Provider.of<UserProfile>(context)
  // porque HomeScreen fue envuelto en un Provider por el AuthWrapper.
  static const List<Widget> _screens = <Widget>[
    TasksScreen(),
    ShoppingListScreen(),
    CalendarScreen(),
    ChatScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Añadimos un AppBar simple aquí, que puede tener el botón de Logout
      appBar: AppBar(
        title: const Text('Mi Hogar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () async {
              // Cerramos la sesión de Firebase
              await FirebaseAuth.instance.signOut();
              // El AuthWrapper detectará este cambio y mostrará LoginScreen
            },
          ),
        ],
      ),

      body: Center(child: _screens.elementAt(_selectedIndex)),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // Para que funcionen +3 items

        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle_outline),
            activeIcon: Icon(Icons.check_circle),
            label: 'Tareas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart),
            label: 'Compras',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'Calendario',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey[600],
        onTap: _onItemTapped,
      ),
    );
  }
}
