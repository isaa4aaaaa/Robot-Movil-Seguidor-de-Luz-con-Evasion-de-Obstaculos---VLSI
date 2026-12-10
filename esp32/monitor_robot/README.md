# Cara del robot

Este programa muestra una animación de abeja en la pantalla OLED del chasis. La ESP32 controla la pantalla por I2C. La DE10-Lite se encarga de la navegación.

| OLED 128 × 64 | ESP32 DevKitC V4 |
|---|---|
| GND | GND |
| VCC | 3V3 |
| SDA | GPIO21 |
| SCL | GPIO22 |

Abrir `monitor_robot.ino` con Arduino IDE. Seleccionar el soporte de tarjetas ESP32 y la placa ESP32 Dev Module. Instalar U8g2 desde el gestor de bibliotecas. Wire forma parte del soporte de la placa. Conectar por USB y cargar el programa.

Al arrancar, el programa busca la pantalla en 0x3C y 0x3D, inicializa el controlador con la configuración SSD1306 de 128 × 64 y reproduce las animaciones de zumbido y abeja ASCII. El monitor serie a 115200 baudios muestra la dirección encontrada o indica que la pantalla no respondió.
