# Arquitectura de la capa visual Fluent

Este documento define la dirección de la reconstrucción visual. La maqueta
`doc/maqueta/double-commander-fluent.html` sigue siendo la referencia de
geometría, color, tipografía y estados.

## Principio de separación

La capa visual no debe depender del dibujo interno de controles nativos para
conseguir la apariencia Fluent. Los controles nativos pueden seguir alojando
la lógica de navegación y las vistas existentes durante la migración, pero
su presentación debe quedar bajo control de componentes visuales propios.

No se modifica el motor de archivos, las fuentes de archivos, las operaciones,
el historial ni la lógica de navegación para resolver problemas de apariencia.

## Capas

1. **Fundación:** paleta, métricas DPI y primitivas de dibujo compartidas.
2. **Controles:** superficies, botones, pestañas, rutas, campos y cabeceras.
3. **Composición:** paneles, barras y distribución de la ventana.
4. **Adaptadores funcionales:** conectan los nuevos controles con las acciones
   y eventos existentes.
5. **Compatibilidad:** el estilo original permanece disponible y Fluent sigue
   siendo opt-in hasta completar y validar la migración.

## Reglas de implementación

- No duplicar radios, escalado, bordes o geometría en cada control.
- Los radios representan radios reales; las primitivas convierten a los
  diámetros requeridos por la API de dibujo.
- No dibujar controles Fluent encima de una superficie nativa que siga
  pintándose de forma independiente.
- La selección, activación, arrastre, cierre, teclado y accesibilidad deben
  conservar contratos funcionales explícitos.
- Migrar una familia de controles completa antes de pasar a la siguiente.
- Validar Windows y mantener compilabilidad en los demás widgetsets.
- No declarar una fase terminada sin compilación y prueba visual del usuario.
