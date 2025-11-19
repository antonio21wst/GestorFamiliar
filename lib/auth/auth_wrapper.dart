import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

// Importa tus pantallas y el modelo
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../models/user_profile.dart'; // Asegúrate que esta ruta sea correcta

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Escucha los cambios de estado de Firebase Auth (Login, Logout)
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Estado de carga (verificando token...)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. Si SÍ hay un usuario logueado (snapshot tiene datos)
        if (snapshot.hasData) {
          final user = snapshot.data!;

          // 3. Ahora, buscamos el perfil de este usuario en Firestore
          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .snapshots(),
            builder: (context, profileSnapshot) {
              if (profileSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (!profileSnapshot.hasData || !profileSnapshot.data!.exists) {
                // Si está logueado en Auth pero no tiene perfil en DB,
                // (pudo ser un error en el registro), lo mandamos al login.
                return const LoginScreen();
              }

              // 4. ¡Éxito! Tenemos el perfil de la base de datos
              final profileData =
                  profileSnapshot.data!.data() as Map<String, dynamic>;
              final userProfile = UserProfile.fromFirestore(
                profileData,
                user.uid,
              );

              // 5. Proveemos este perfil a HomeScreen y a todos sus hijos
              return Provider<UserProfile>(
                create: (_) => userProfile,
                child: const HomeScreen(),
              );
            },
          );
        }

        // 6. Si NO hay usuario (snapshot.hasData es false), muestra el Login
        return const LoginScreen();
      },
    );
  }
}
