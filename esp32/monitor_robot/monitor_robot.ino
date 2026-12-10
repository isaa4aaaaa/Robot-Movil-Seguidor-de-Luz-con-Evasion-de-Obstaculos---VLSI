#include <Arduino.h>
#include <Wire.h>
#include <U8g2lib.h>

constexpr uint8_t PIN_SDA = 21;
constexpr uint8_t PIN_SCL = 22;

U8G2_SSD1306_128X64_NONAME_F_HW_I2C pantalla(
  U8G2_R0, U8X8_PIN_NONE, PIN_SCL, PIN_SDA
);

bool responde(uint8_t direccion) {
  Wire.beginTransmission(direccion);
  return Wire.endTransmission() == 0;
}

void setup() {
  Serial.begin(115200);
  Wire.begin(PIN_SDA, PIN_SCL);
  Wire.setClock(100000);
  delay(100);

  uint8_t direccion = 0;
  if (responde(0x3C)) {
    direccion = 0x3C;
  } else if (responde(0x3D)) {
    direccion = 0x3D;
  }

  if (direccion == 0) {
    Serial.println("OLED no encontrada. Revisar VCC, GND, SDA y SCL.");
    while (true) {
      delay(1000);
    }
  }

  Serial.printf("Dispositivo I2C en 0x%02X\n", direccion);
  pantalla.setI2CAddress(direccion << 1);
  pantalla.setBusClock(100000);
  pantalla.begin();
  pantalla.setContrast(128);
  pantalla.clearBuffer();
  pantalla.sendBuffer();
}


constexpr uint32_t TIEMPO_BZZ = 2500;
constexpr uint32_t TIEMPO_ASCII = 3500;

void mostrarBzz(uint32_t tiempo) {
  pantalla.clearBuffer();
  pantalla.setDrawColor(1);
  pantalla.setFontMode(1);
  pantalla.setFont(u8g2_font_9x15B_tr);
  const char* texto = "bzzZZzz";
  int x = (128 - pantalla.getStrWidth(texto)) / 2;
  for (uint8_t i = 0; texto[i]; i++) {
    char letra[] = {texto[i], '\0'};
    // Onda suave que recorre las letras, como un zumbido.
    static const int8_t onda[] = {0, -1, -2, -3, -2, -1, 0, 1, 2, 3, 2, 1};
    int y = 37 + onda[(tiempo / 90 + i * 2) % 12];
    pantalla.drawStr(x, y, letra);
    x += pantalla.getStrWidth(letra);
  }
  pantalla.sendBuffer();
}

void mostrarAscii(uint32_t tiempo) {
  pantalla.clearBuffer();
  pantalla.setDrawColor(1);
  pantalla.setFontMode(1);
  pantalla.setFont(u8g2_font_4x6_tr);
  static const char* dibujo[] = {
    "  ,-.",
    "  \\ /             ....",
    "{ ||| )< ... ..       ...       ....",
    "  / \\                        ....",
    "  `-^"
  };
  static const int8_t onda[] = {0,-1,-2,-3,-2,-1,0,1,2,3,2,1};

  for (int fila = 0; fila < 5; fila++) {
    for (int col = 0; dibujo[fila][col]; col++) {
      char c = dibujo[fila][col];
      if (c == ' ') continue;
      int fase = (col < 8) ? 0 : (col - 8) * 2;
      int y = 19 + fila * 7 + onda[(tiempo / 90 + fase) % 12];
      pantalla.drawGlyph(10 + col * 3, y, c);
    }
  }
  pantalla.sendBuffer();
}

void loop() {

  Serial.println("Escena: bzzZZzz");
  uint32_t inicio = millis();
  while (millis() - inicio < TIEMPO_BZZ) {
    mostrarBzz(millis() - inicio);
    delay(90);
  }

  Serial.println("Escena: ASCII");
  inicio = millis();
  while (millis() - inicio < TIEMPO_ASCII) {
    mostrarAscii(millis() - inicio);
    delay(90);
  }
}
