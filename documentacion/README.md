# Documentación técnica

Documentos de la integración `robot_seguidor_luz` para DE10-Lite y Quartus Prime Lite 24.1.

- [Arquitectura](arquitectura.pdf): módulos, señales y órdenes de motores.
- [FSM](fsm.pdf): estados, condiciones, salidas, búsqueda con los cuatro LDR y evasión.
- [Conexiones](conexiones.pdf): esquema general, pines JP1/GPIO/FPGA, divisor ECHO, potencia y capacitores.
- [Pulsador y RGB](boton_rgb.pdf): resistencias y cableado detallado de los controles externos.

Las fuentes `.tex` acompañan a cada PDF. Compilar con pdfLaTeX dos veces. Requieren Babel español, TikZ, graphicx, booktabs, float, amsmath e hyperref. El dibujo de pulsador/RGB utiliza además Latin Modern. No dependen de los documentos locales de planificación.

La luz trasera provoca dos giros temporizados hacia el mismo lado, separados por reposo y mediciones nuevas. Si aparece luz frontal se interrumpe la secuencia. Los 250 ms por giro son el valor inicial para probar, no una medida angular. El proyecto conserva los pines de las pruebas previas.

La alimentación representada corresponde al montaje informado por el equipo. Conservar la separación entre potencia de motores y alimentación de sensores/FPGA, con tierra común. Identificar cada pin por su etiqueta, no por el color del cable.
