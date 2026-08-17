import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dondoni/core/network/api_exception.dart';
import 'package:dondoni/core/repositories/profil_repository.dart';

class EditProfilePage extends StatefulWidget {
  final String currentName;
  final String currentEmail;
  final String currentCity;

  const EditProfilePage({
    super.key,
    required this.currentName,
    required this.currentEmail,
    required this.currentCity,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final ProfilRepository _profils = ProfilRepository();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _cityController;

  bool _enregistrement = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _emailController = TextEditingController(text: widget.currentEmail);
    _cityController = TextEditingController(text: widget.currentCity);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  /// Enregistre le profil sur le serveur, puis rafraîchit le cache local.
  ///
  /// L'écran ne se ferme pas si l'appel échoue : la saisie reste récupérable.
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate() || _enregistrement) return;

    final name = _nameController.text.trim();
    final city = _cityController.text.trim();
    final email = _emailController.text.trim();

    setState(() => _enregistrement = true);

    try {
      final profil = await _profils.mettreAJour(
        nomComplet: name,
        email: email,
        ville: city,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_name', profil.nomComplet ?? name);
      await prefs.setString('profile_city', profil.ville ?? city);
      await prefs.setString('profile_email', profil.email ?? email);

      if (mounted) {
        Navigator.pop(context, true);
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.red.shade700, content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _enregistrement = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final primaryColor = theme.colorScheme.primary;
    final isFrench = Localizations.localeOf(context).languageCode == 'fr';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Curved Green Header showing "Informations personnelles"
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: Stack(
                children: [
                  // Back Button top left
                  Positioned(
                    left: 12,
                    top: 40,
                    child: IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  // Background arches decoration
                  Positioned(
                    right: -40,
                    top: -40,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.05),
                          width: 20,
                        ),
                      ),
                    ),
                  ),
                  // Title Text
                  Positioned(
                    left: 24,
                    bottom: 32,
                    child: Text(
                      isFrench ? 'Informations\npersonnelles' : 'Personal\nInformation',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Form body
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isFrench
                          ? 'Modifiez vos informations personnelles ci-dessous :'
                          : 'Edit your personal details below:',
                      style: TextStyle(
                        color: onSurface.withValues(alpha: 0.6),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Nom et Prénom
                    TextFormField(
                      controller: _nameController,
                      style: TextStyle(color: onSurface),
                      textCapitalization: TextCapitalization.words,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return isFrench ? 'Veuillez saisir votre nom' : 'Please enter your name';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.person_outline),
                        labelText: isFrench ? 'Nom et Prénom' : 'Full Name',
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Ville
                    TextFormField(
                      controller: _cityController,
                      style: TextStyle(color: onSurface),
                      textCapitalization: TextCapitalization.words,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return isFrench ? 'Veuillez saisir votre ville' : 'Please enter your city';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.location_city_outlined),
                        labelText: isFrench ? 'Ville' : 'City',
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Email (Optionnel)
                    TextFormField(
                      controller: _emailController,
                      style: TextStyle(color: onSurface),
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.email_outlined),
                        labelText: isFrench ? 'E-mail (Optionnel)' : 'Email (Optional)',
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Submit Button
                    ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        minimumSize: const Size(double.infinity, 52),
                      ),
                      child: Text(
                        isFrench ? 'Enregistrer les modifications' : 'Save Changes',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
