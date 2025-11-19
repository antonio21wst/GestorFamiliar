import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController =
      TextEditingController(); // Solo para registro
  final TextEditingController _familyController =
      TextEditingController(); // Solo para registro

  bool _isLoading = false;
  bool _isLogin = true; // Controla si estamos en modo Login o Registro

  // Función para Iniciar Sesión
  Future<void> _signIn() async {
    setState(() {
      _isLoading = true;
    });
    try {
      await _auth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      // No necesitamos navegar, el AuthWrapper se encargará
    } on FirebaseAuthException catch (e) {
      _showError("Error al iniciar sesión: ${e.message}");
    } finally {
      if (mounted)
        setState(() {
          _isLoading = false;
        });
    }
  }

  // Función para Registrarse
  Future<void> _register() async {
    if (_nameController.text.isEmpty || _familyController.text.isEmpty) {
      _showError("Por favor, completa todos los campos para registrarte.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Crear el usuario en Firebase Auth
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      User? newUser = userCredential.user;

      if (newUser != null) {
        // 2. Normalizar el ID de la familia (ej: "Familia Pérez" -> "familia_perez")
        String familiaID = _familyController.text
            .trim()
            .toLowerCase()
            .replaceAll(' ', '_');

        // 3. Crear el perfil del usuario en Firestore
        await _firestore.collection('users').doc(newUser.uid).set({
          'nombre': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'familiaID': familiaID,
        });

        // 4. Añadir este usuario a la lista de miembros de la familia
        await _firestore.collection('families').doc(familiaID).set({
          'members': FieldValue.arrayUnion([newUser.uid]),
        }, SetOptions(merge: true)); // 'merge: true' evita sobrescribir
      }
    } on FirebaseAuthException catch (e) {
      _showError("Error al registrarse: ${e.message}");
    } finally {
      if (mounted)
        setState(() {
          _isLoading = false;
        });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isLogin ? 'Bienvenido' : 'Crear Cuenta',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // --- Campos de Formulario ---
              if (!_isLogin) // Campo extra para el registro
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Tu Nombre'),
                ),
              if (!_isLogin) const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Contraseña'),
              ),
              const SizedBox(height: 16),
              if (!_isLogin) // Campo extra para el registro
                TextField(
                  controller: _familyController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de tu Familia',
                    hintText: 'Ej: Familia Pérez',
                  ),
                ),
              const SizedBox(height: 24),

              // --- Botones ---
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                ElevatedButton(
                  onPressed: _isLogin ? _signIn : _register,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: Text(_isLogin ? 'Entrar' : 'Registrarme'),
                ),

              TextButton(
                onPressed: () {
                  setState(() {
                    _isLogin = !_isLogin;
                  }); // Cambiar de modo
                },
                child: Text(
                  _isLogin
                      ? '¿No tienes cuenta? Regístrate'
                      : '¿Ya tienes cuenta? Inicia Sesión',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
