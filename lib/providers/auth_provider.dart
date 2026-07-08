import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

enum UserRole { admin, employe }

class AuthUser {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final UserRole role;
  final String entrepriseNom;
  final String entrepriseId;
  final String? siteId;
  final String? siteNom;

  const AuthUser({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.role,
    required this.entrepriseNom,
    required this.entrepriseId,
    this.siteId,
    this.siteNom,
  });

  String get fullName => '$prenom $nom';
  String get initials =>
      '${prenom.isNotEmpty ? prenom[0] : ''}${nom.isNotEmpty ? nom[0] : ''}'
          .toUpperCase();

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final entreprise = json['entreprise'];
    final site = json['site'];
    return AuthUser(
      id: json['_id'] ?? '',
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] == 'admin' ? UserRole.admin : UserRole.employe,
      entrepriseNom: entreprise is Map ? entreprise['nom'] ?? '' : '',
      entrepriseId: entreprise is Map ? entreprise['_id'] ?? '' : entreprise?.toString() ?? '',
      siteId: site is Map ? site['_id'] : null,
      siteNom: site is Map ? site['nom'] : null,
    );
  }
}

class AuthProvider extends ChangeNotifier {
  final SharedPreferences prefs;
  
  AuthUser? _user;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this.prefs);

  AuthUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAdmin => _user?.role == UserRole.admin;

  // Login via API - CORRIGÉ (Ligne 79-80)
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Correction ici : on passe les arguments directement comme défini dans ton ApiService
      final data = await ApiService.login(email, password);

      _user = AuthUser.fromJson(data['utilisateur']);
      _isLoading = false;
      notifyListeners();
      
      return _user!.role == UserRole.admin ? '/admin/home' : '/employe/pointage';
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Erreur de connexion au serveur.';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Créer entreprise via API - CORRIGÉ
  Future<String?> creerEntreprise(Map<String, dynamic> userData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await ApiService.creerEntreprise(userData);
      _user = AuthUser.fromJson(data['utilisateur']);
      _isLoading = false;
      notifyListeners();
      return '/admin/home';
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Erreur serveur. Réessayez.';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Logout - CORRIGÉ (Ligne 122)
  Future<void> logout() async {
    await ApiService.logout();
    _user = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}