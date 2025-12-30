# Guide de Configuration

## Prérequis

1. **Flutter** installé (version 3.10.4 ou supérieure)
2. **Arduino IDE** installé
3. **ESP8266 ou ESP32** avec WiFi
4. **Bibliothèques Arduino nécessaires** :
   - ESP8266WiFi (pour ESP8266) ou WiFi (pour ESP32)
   - ESP8266WebServer (pour ESP8266) ou WebServer (pour ESP32)
   - ArduinoJson (version 6.x)

## Installation des dépendances Flutter

```bash
cd iot
flutter pub get
```

## Configuration Arduino

### 1. Installer les bibliothèques Arduino

Dans l'IDE Arduino, allez dans **Outils > Gérer les bibliothèques** et installez :
- **ArduinoJson** par Benoit Blanchon

### 2. Configurer le code Arduino

1. Ouvrez le fichier `arduino_example/arduino_server.ino`
2. Modifiez les lignes suivantes avec vos informations WiFi :
   ```cpp
   const char* ssid = "VOTRE_WIFI_SSID";
   const char* password = "VOTRE_MOT_DE_PASSE";
   ```
3. Ajustez les pins selon votre configuration matérielle :
   ```cpp
   const int SERVO_PIN = 2;  // Pin pour le servo/moteur
   const int SENSOR_PIN = A0; // Pin pour le capteur
   ```

### 3. Téléverser le code

1. Connectez votre ESP8266/ESP32 à l'ordinateur
2. Sélectionnez le bon port dans **Outils > Port**
3. Sélectionnez votre carte dans **Outils > Type de carte**
4. Cliquez sur **Téléverser**

### 4. Obtenir l'adresse IP

1. Ouvrez le **Moniteur série** (Ctrl+Shift+M)
2. Attendez la connexion WiFi
3. Notez l'adresse IP affichée (ex: `192.168.1.100`)

## Configuration de l'application

### 1. Lancer l'application

```bash
flutter run
```

### 2. Se connecter

- **Nom d'utilisateur** : `admin`
- **Mot de passe** : `admin123`

### 3. Configurer l'URL Arduino

1. Cliquez sur l'icône ⚙️ (Paramètres)
2. Entrez l'URL de votre Arduino (ex: `http://192.168.1.100`)
3. Cliquez sur **Tester** pour vérifier la connexion
4. Cliquez sur **Sauvegarder**

## Test de la connexion

1. Dans l'application, allez dans **Paramètres**
2. Cliquez sur **Tester**
3. Vous devriez voir "Connexion réussie !" en vert

## Dépannage

### L'application ne se connecte pas à l'Arduino

1. Vérifiez que l'Arduino et votre téléphone/ordinateur sont sur le même réseau WiFi
2. Vérifiez l'adresse IP dans le moniteur série
3. Testez l'URL dans un navigateur : `http://192.168.1.100/status`
4. Vérifiez que le pare-feu ne bloque pas les connexions

### Erreur de compilation Arduino

1. Vérifiez que vous avez installé toutes les bibliothèques nécessaires
2. Vérifiez que vous avez sélectionné le bon type de carte
3. Vérifiez la version d'ArduinoJson (doit être 6.x)

### La distribution ne fonctionne pas

1. Vérifiez que votre mécanisme de distribution est correctement connecté
2. Vérifiez les pins dans le code Arduino
3. Testez manuellement le servo/moteur
4. Vérifiez les logs dans le moniteur série

## Structure matérielle recommandée

- **ESP8266/ESP32** : Module WiFi
- **Servo moteur** : Pour ouvrir/fermer la trappe
- **Capteur ultrasonique** : Pour mesurer le niveau de nourriture
- **Alimentation** : 5V pour le servo, 3.3V pour l'ESP
- **Réservoir** : Conteneur pour la nourriture

## Sécurité

⚠️ **Important** : Ce code est fourni à titre éducatif. Pour un usage en production :

1. Changez les identifiants par défaut
2. Implémentez un système de hashage pour les mots de passe
3. Ajoutez une authentification pour l'API Arduino
4. Utilisez HTTPS si possible
5. Ajoutez une validation des entrées

## Support

Pour toute question ou problème, consultez :
- La documentation Flutter : https://flutter.dev/docs
- La documentation ESP8266 : https://arduino-esp8266.readthedocs.io/
- La documentation ArduinoJson : https://arduinojson.org/

