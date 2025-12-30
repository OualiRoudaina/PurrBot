/*
 * Serveur HTTP pour Distributeur de Nourriture pour Chats
 * Compatible ESP8266 et ESP32
 * 
 * Ce code crée un serveur HTTP qui communique avec l'application Flutter
 */

#include <ESP8266WiFi.h>  // Pour ESP8266
// #include <WiFi.h>       // Pour ESP32 (décommentez cette ligne et commentez la précédente)
#include <ESP8266WebServer.h>  // Pour ESP8266
// #include <WebServer.h>      // Pour ESP32 (décommentez cette ligne et commentez la précédente
#include <ArduinoJson.h>  // Nécessite la bibliothèque ArduinoJson

// Configuration WiFi
const char* ssid = "VOTRE_WIFI_SSID";
const char* password = "VOTRE_MOT_DE_PASSE";

ESP8266WebServer server(80);  // Pour ESP8266
// WebServer server(80);       // Pour ESP32

// Variables globales
double remainingFood = 1000.0;  // Nourriture restante en grammes
bool isRunning = false;
const int SERVO_PIN = 2;  // Pin pour le servo moteur (ajustez selon votre configuration)
const int SENSOR_PIN = A0;  // Pin pour le capteur de niveau (ajustez selon votre configuration)

void setup() {
  Serial.begin(115200);
  delay(1000);
  
  // Configuration des pins
  pinMode(SERVO_PIN, OUTPUT);
  pinMode(SENSOR_PIN, INPUT);
  
  // Connexion WiFi
  Serial.println();
  Serial.print("Connexion à ");
  Serial.println(ssid);
  
  WiFi.begin(ssid, password);
  
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  
  Serial.println("");
  Serial.println("WiFi connecté!");
  Serial.print("Adresse IP: ");
  Serial.println(WiFi.localIP());
  
  // Configuration des routes API
  server.on("/", handleRoot);
  server.on("/status", handleStatus);
  server.on("/distribute", HTTP_POST, handleDistribute);
  server.on("/food-level", handleFoodLevel);
  server.onNotFound(handleNotFound);
  
  server.begin();
  Serial.println("Serveur HTTP démarré");
}

void loop() {
  server.handleClient();
  
  // Lire le niveau réel de nourriture depuis le capteur
  // (optionnel, à implémenter selon votre capteur)
  // remainingFood = readFoodLevel();
}

// Route racine
void handleRoot() {
  addCORSHeaders();
  server.send(200, "application/json", 
    "{\"message\":\"Distributeur de Nourriture pour Chats\",\"version\":\"1.0\"}");
}

// Fonction pour ajouter les headers CORS
void addCORSHeaders() {
  server.sendHeader("Access-Control-Allow-Origin", "*");
  server.sendHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
  server.sendHeader("Access-Control-Allow-Headers", "Content-Type");
}

// Vérifier le statut de connexion
void handleStatus() {
  addCORSHeaders();
  StaticJsonDocument<200> doc;
  doc["status"] = "ok";
  doc["connected"] = true;
  doc["running"] = isRunning;
  doc["remaining"] = remainingFood;
  
  String response;
  serializeJson(doc, response);
  server.send(200, "application/json", response);
}

// Distribuer de la nourriture
void handleDistribute() {
  addCORSHeaders();
  
  if (server.hasArg("plain")) {
    String body = server.arg("plain");
    
    StaticJsonDocument<200> doc;
    DeserializationError error = deserializeJson(doc, body);
    
    if (error) {
      server.send(400, "application/json", 
        "{\"error\":\"Invalid JSON\"}");
      return;
    }
    
    if (!doc.containsKey("quantity")) {
      server.send(400, "application/json", 
        "{\"error\":\"Missing quantity parameter\"}");
      return;
    }
    
    double quantity = doc["quantity"];
    
    if (quantity <= 0 || quantity > remainingFood) {
      server.send(400, "application/json", 
        "{\"error\":\"Invalid quantity\"}");
      return;
    }
    
    // Distribuer la nourriture
    isRunning = true;
    distributeFood(quantity);
    isRunning = false;
    
    // Mettre à jour le niveau
    remainingFood -= quantity;
    if (remainingFood < 0) remainingFood = 0;
    
    StaticJsonDocument<200> responseDoc;
    responseDoc["success"] = true;
    responseDoc["remaining"] = remainingFood;
    responseDoc["distributed"] = quantity;
    
    String response;
    serializeJson(responseDoc, response);
    server.send(200, "application/json", response);
    
    Serial.print("Nourriture distribuée: ");
    Serial.print(quantity);
    Serial.print("g. Restant: ");
    Serial.print(remainingFood);
    Serial.println("g");
    
  } else {
    server.send(400, "application/json", 
      "{\"error\":\"No data provided\"}");
  }
}

// Obtenir le niveau de nourriture
void handleFoodLevel() {
  addCORSHeaders();
  
  // Optionnel: lire depuis un capteur réel
  // remainingFood = readFoodLevel();
  
  StaticJsonDocument<200> doc;
  doc["remaining"] = remainingFood;
  doc["total"] = 1000.0;  // Ajustez selon votre capacité totale
  
  String response;
  serializeJson(doc, response);
  server.send(200, "application/json", response);
}

// Gérer les routes non trouvées
void handleNotFound() {
  addCORSHeaders();
  server.send(404, "application/json", 
    "{\"error\":\"Route not found\"}");
}

// Fonction pour distribuer la nourriture
void distributeFood(double quantity) {
  Serial.println("Début de la distribution...");
  
  // Exemple avec un servo moteur
  // Servo myservo;
  // myservo.attach(SERVO_PIN);
  // myservo.write(90);  // Ouvrir la trappe
  // delay(calculateDelay(quantity));  // Attendre selon la quantité
  // myservo.write(0);   // Fermer la trappe
  
  // Exemple avec un moteur DC
  // digitalWrite(MOTOR_PIN, HIGH);
  // delay(calculateDelay(quantity));
  // digitalWrite(MOTOR_PIN, LOW);
  
  // Simulation simple
  int delayTime = (int)(quantity * 20);  // 20ms par gramme
  delayTime = constrain(delayTime, 1000, 10000);  // Entre 1 et 10 secondes
  
  // Ici, activez votre mécanisme de distribution
  // Par exemple, activer un moteur pendant delayTime millisecondes
  digitalWrite(SERVO_PIN, HIGH);
  delay(delayTime);
  digitalWrite(SERVO_PIN, LOW);
  
  Serial.println("Distribution terminée");
}

// Fonction pour lire le niveau réel depuis un capteur
// À implémenter selon votre capteur (ultrason, poids, etc.)
double readFoodLevel() {
  // Exemple avec un capteur ultrasonique
  // long duration;
  // digitalWrite(TRIG_PIN, LOW);
  // delayMicroseconds(2);
  // digitalWrite(TRIG_PIN, HIGH);
  // delayMicroseconds(10);
  // digitalWrite(TRIG_PIN, LOW);
  // duration = pulseIn(ECHO_PIN, HIGH);
  // double distance = (duration * 0.034) / 2;
  // double level = map(distance, MIN_DISTANCE, MAX_DISTANCE, 0, 1000);
  
  // Pour l'instant, retourner la valeur stockée
  return remainingFood;
}

// Fonction pour calculer le délai de distribution selon la quantité
int calculateDelay(double quantity) {
  // Ajustez cette formule selon votre mécanisme
  // Exemple: 50ms par gramme, minimum 1 seconde
  int delay = (int)(quantity * 50);
  return max(delay, 1000);
}

