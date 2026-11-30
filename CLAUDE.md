# Baxa — repères pour Claude

Application de réservation de créneaux de passage (files d'attente → agenda) pour structures recevant du public au Sénégal (pharmacies, administrations, banques, hôpitaux, restaurants…). Trois espaces : **client**, **structure** (gérant), **staff** (membres d'équipe). Site : https://getbaxa.com.

## Façon de travailler
- Répondre **en français simple**.
- Quand l'utilisateur dit « ne code rien » : analyser le code, discuter, proposer — puis **attendre son feu vert** avant toute modification.
- Un **commit par chantier** (message en français) ; ne pousser sur GitHub que sur demande.
- Les déploiements sont lancés par l'utilisateur : lui donner la commande exacte.

## Architecture
- **App** : Flutter (`lib/`). Écrans dans `lib/page b-acceuil/{customer,company}/` et `lib/page d-début/`. Services partagés dans `lib/services/`, widgets dans `lib/widgets/`.
- **Serveur** : Firebase projet `baxa-5bab0`. Cloud Functions v2 (`functions/`, Node 22) en **africa-south1** (à côté de Firestore, Johannesburg) ; tâches planifiées et Cloud Tasks `company-jobs` en **europe-west1** ; file `reservation-notifications` en us-central1.
- **Tout ce qui touche aux réservations, places, plages, files et équipes passe par le serveur** (fonctions appelables `booking`, `companyBooking`, `companySchedule`, `companyAccount`, `checkInviteCode`, `joinTeamWithCode`, `leaveTeam`). Les règles Firestore (`firestore.rules`) interdisent ces écritures depuis l'app. Ne jamais réintroduire d'écriture directe de l'app sur ces données.
- **App Check est appliqué** (Firestore, Authentication, les 7 fonctions appelables). En debug : jeton de test enregistré dans la console ; en release : Play Integrity — une release installée à la main (hors Play Store) est bloquée.
- **Site** : `site/` (HTML statique) servi par Firebase Hosting.

## Tests (à lancer après chaque chantier)
- App : `flutter analyze lib` puis `flutter test`
- Fonctions : `cd functions && npm test`
- Règles Firestore + serveur (émulateur, Java 17) : `node test/firestore_rules/run.mjs`

## Déploiement
- **Seulement les fonctions modifiées**, et sous PowerShell **entre guillemets** à cause de la virgule :
  `firebase deploy --only "functions:booking,functions:companyBooking"`
- Tout déployer d'un coup sature le quota CPU d'africa-south1 : en cas d'échec « Quota exceeded », attendre 20–30 min et relancer la fonction seule (l'ancienne version reste active entre-temps).
- Règles : `firebase deploy --only firestore:rules` · Site : `firebase deploy --only hosting` (aperçu sans toucher au site en ligne : `firebase hosting:channel:deploy apercu --expires 7d`).
- Quand une fonction serveur ET l'app changent ensemble : déployer la fonction **avant** de lancer la nouvelle app.

## Règles du projet
- Les constantes partagées app/serveur sont des **MIROIRS** (ex. `lib/services/booking_constants.dart` ↔ `functions/booking.js`, `functions/invite.js`) : modifier les deux.
- Fuseaux horaires : jours et heures calculés dans le fuseau de la structure (`companies.timeZone`) ou du client (`users.timeZone`) — voir `functions/zone.js`.
- Confidentialité : le site décrit exactement ce que fait l'app. Toute nouvelle donnée collectée ou nouvel usage (ex. publicité, nouveau pays d'hébergement) → mettre à jour `site/confidentialite.html`, le formulaire « Sécurité des données » du Play Store et prévenir la CDP **avant** la version concernée. Aucune donnée de santé ne doit jamais être collectée.
- Âge minimum 15 ans (accord parental jusqu'à 18) ; comptes invités supprimés après 12 mois d'inactivité.
- L'écran de choix Client / Structure / Staff (`choose_page.dart`) s'affiche à chaque ouverture **volontairement** (tests à trois espaces sur un téléphone) : à remplacer par une entrée directe juste avant la publication.
