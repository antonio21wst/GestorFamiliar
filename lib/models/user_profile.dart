// lib/models/user_profile.dart
class UserProfile {
  final String uid;
  final String nombre;
  final String email;
  final String familiaID;

  UserProfile({
    required this.uid,
    required this.nombre,
    required this.email,
    required this.familiaID,
  });

  // Método simple para convertir un Documento de Firestore a nuestro objeto
  factory UserProfile.fromFirestore(Map<String, dynamic> data, String uid) {
    return UserProfile(
      uid: uid,
      nombre: data['nombre'] ?? 'Sin Nombre',
      email: data['email'] ?? '',
      familiaID: data['familiaID'] ?? '', // ¡El campo clave!
    );
  }
}
