class UserModel {
  final String uid;
  final String name;
  final String email;
  final int? profilePicIndex; // índice para seleccionar una de las 3 fotos (0,1,2) o null si no asignada

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.profilePicIndex,
  });

  // Convertir de Firestore document a UserModel
  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profilePicIndex: map['profilePicIndex'],
    );
  }

  // Convertir UserModel a Map para guardar en Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      if (profilePicIndex != null) 'profilePicIndex': profilePicIndex,
    };
  }
}
