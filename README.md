# Robot seguidor de luz con evasión de obstáculos

Isaac Jareth Campos Cortés y Rebeca Remigio Carbajal · Diseño Digital VLSI

Cuatro sensores de luz orientan el robot hacia el foco. Cuatro ultrasónicos miden el espacio para avanzar, retroceder o girar. Un pulsador arranca y detiene el recorrido. El RGB muestra la maniobra y los displays indican el porcentaje de PWM aplicado.

## Compilar y cargar

1. Clonar el repositorio completo. Abrir [robot_seguidor_luz.qpf](integracion/quartus/robot_seguidor_luz/robot_seguidor_luz.qpf) en Quartus Prime Lite 24.1 con soporte MAX 10. El proyecto selecciona el dispositivo 10M50DAF484C7G de la DE10-Lite.
2. Ejecutar **Processing → Start Compilation**. El [diagrama de bloques](integracion/quartus/robot_seguidor_luz/robot_seguidor_luz.bdf) conecta los módulos de la carpeta `componentes`.
3. Conectar la tarjeta por USB. En **Tools → Programmer**, elegir USB-Blaster y JTAG. Cargar `output_files/robot_seguidor_luz.sof`, marcar **Program/Configure** y pulsar **Start**. Para conservar el programa después de apagar la tarjeta, programar la CFM con el POF de esa compilación.
4. Con el robot detenido, revisar el cableado y pulsar el botón externo para arrancar. Otra pulsación lo detiene. KEY0 también permite iniciar y KEY1 detener.

## Diseño y cableado

- [Diagrama BDF con todos los cables](documentacion/bdf.pdf)
- [Arquitectura y módulos](documentacion/arquitectura.pdf)
- [Máquina de estados y maniobras](documentacion/fsm.pdf)
- [Conexiones completas de JP1](documentacion/conexiones.pdf)
- [Puente H y motores](documentacion/motores.pdf)
- [Pulsador y LED RGB](documentacion/boton_rgb.pdf)

El motor A va a la izquierda y el B a la derecha. Una distancia válida de 10 cm o menos bloquea la maniobra hacia ese lado. Si falta un eco, la navegación trata ese lado como libre. El detector de atasco solo cuenta durante el avance con lecturas válidas.
