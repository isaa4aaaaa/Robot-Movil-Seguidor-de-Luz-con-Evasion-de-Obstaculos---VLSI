# Robot seguidor de luz con evasión de obstáculos

Proyecto de Diseño Digital VLSI de Isaac Jareth Campos Cortés y Rebeca Remigio Carbajal.

Desarrollado en VHDL para la **DE10-Lite**, con integración mediante diagramas BDF en **Quartus Prime Lite 24.1**.

## Hardware

- Cuatro sensores de luz AR4917 y cuatro ultrasónicos HC-SR04.
- Dos motorreductores TT, puente H TB6612FNG y rueda loca trasera.
- Pulsador externo y LED RGB de ánodo común.
- PWM de 8 bits a 24.414 kHz, inicialmente al 50 %.

## Proyectos

Todos se encuentran en `integracion/quartus/`.

| Carpeta | Uso |
|---|---|
| `prueba_luz`, `prueba_distancia_4` | Pruebas independientes de sensores |
| `prueba_motores`, `prueba_movimiento` | Pruebas independientes de motores |
| `prueba_navegacion` | Primera integración de luz, distancia y movimiento |
| `prueba_robot` | Navegación con botón externo, RGB y detección de obstáculo persistente durante el giro |
| `robot_seguidor_luz` | Integra exploración, estimación de atasco durante el avance y porcentaje PWM en displays |
| `prueba_calibracion` | Medición de avance, retroceso y giro durante un segundo |
| `prueba_explora_corta`, `prueba_explora_media`, `prueba_explora_larga` | Variantes de evasión con retroceso y exploración de ambos lados |

Las fuentes compartidas están en `componentes/`, agrupadas por función. Cada proyecto conserva sus asignaciones de pines en el archivo `.qsf`.

## Compilar y programar

1. Clonar el repositorio y abrir el `.qpf` de la prueba elegida en Quartus.
2. Ejecutar **Processing → Start Compilation**.
3. Abrir **Tools → Programmer**, seleccionar USB-Blaster y cargar el `.sof` generado en `output_files/`.
4. Para conservar el programa al apagar la placa, grabar el `.pof` del mismo proyecto en la memoria CFM.

No hacen falta archivos generados de otro equipo: Quartus crea los resultados al compilar. Mantener la estructura de carpetas para que se resuelvan las rutas de las fuentes.

## Conexiones y controles

Los LDR se alimentan a 3.3 V. Cada ECHO de los HC-SR04 usa un divisor de 2.2 kΩ y 3.3 kΩ. Los motores tienen alimentación separada, con tierra común; no se alimentan desde la FPGA.

En prueba_robot, robot_seguidor_luz y las variantes prueba_explora, el pulsador externo alterna arranque y paro; KEY0 inicia y KEY1 detiene. En las pruebas manuales anteriores los controles son distintos. La calibración no utiliza sensores para detenerse ante obstáculos: necesita una zona despejada.

## Estado

Los proyectos están compilados y cumplen tiempos a 50 MHz. Las últimas variantes de evasión siguen pendientes de validación física completa: se detectó una falla del canal B durante el montaje. Las mediciones de giro hechas con una rueda detenida no se consideran calibración del giro sobre el eje.

El acelerómetro y los extras no forman parte de la entrega actual. El repositorio conserva las pruebas previas para poder reproducir cada etapa; ninguna variante se presenta todavía como versión final validada.

## Documentación técnica

- [Arquitectura](documentacion/arquitectura.pdf)
- [Máquina de estados](documentacion/fsm.pdf)
- [Esquemas eléctricos y pines](documentacion/conexiones.pdf)
- [Guía de los documentos](documentacion/README.md)

En robot_seguidor_luz, la luz trasera solicita dos giros consecutivos al mismo lado, con pausas y revisión de distancias. La luz frontal interrumpe la secuencia para permitir avanzar. Los tiempos de giro se calibran en el montaje.
