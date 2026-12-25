# Gestion locative – application mobile (Flutter)

Application mobile de gestion locative développée avec **Flutter**. Elle consomme l'API Laravel [Immo_API](https://github.com/2005-DK/Immo_API) et permet aux propriétaires et aux locataires de gérer leurs biens, leurs baux, leurs loyers et leurs demandes de maintenance.

## Fonctionnalités

- Connexion par e-mail ou avec Google, stockage sécurisé du token
- Gestion des biens et des logements, avec photos
- Baux, paiements, quittances et dépenses ; contrats et quittances en PDF (affichage et impression)
- Demandes de maintenance, profil utilisateur
- Tableaux de bord avec graphiques (revenus, occupation)
- Messagerie et notifications

## Technologies

- Flutter / Dart
- flutter_riverpod (gestion de l'état), go_router (navigation)
- dio (appels API), flutter_secure_storage
- fl_chart (graphiques), pdf et printing
- google_sign_in, image_picker

## Lancer le projet

```bash
flutter pub get
flutter run
```

## Auteur

Dosseh APETI – [github.com/2005-DK](https://github.com/2005-DK)
