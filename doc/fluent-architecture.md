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

## Fundación visual: métricas compartidas

La unidad `src/ufluentstyle.pas` es la propietaria de las métricas geométricas
Fluent. `TFluentMetrics` y `FluentMetrics` centralizan dimensiones de paneles,
pestañas, rutas, cabeceras, filas y barras a partir de las medidas de la maqueta
a escala del 100 %. Los controles no deben volver a codificar esos valores ni
aplicar su propio escalado.

- Las dimensiones horizontales se escalan con `FluentScaleX`; las verticales,
  con `FluentScaleY`.
- Los radios son radios, no diámetros; las primitivas de dibujo realizan la
  conversión requerida por la API gráfica.
- Los valores se mantienen en una sola estructura para que una futura
  sustitución de controles no cambie la geometría visual.
- La paleta continúa separada en `src/ufluenttheme.pas`; las métricas no
  contienen colores ni estado de tema.
- La primera integración de estas métricas se limita al panel Fluent y al
  renderizador actual de pestañas. No implica que el renderizador nativo de
  pestañas sea la arquitectura final.

## Auditoría de los componentes existentes

- `TFluentPanel` ya es un contenedor propio derivado de `TCustomControl`,
  conserva el alojamiento de controles hijos y los eventos usados por el
  formulario. Su geometría debe depender de la fundación compartida.
- `TFileViewNotebook` sigue derivando de `TPageControl`. La lógica de páginas,
  clonación de vistas, activación, cierre, reordenamiento y drag-and-drop está
  entrelazada con ese control. El dibujo Fluent actual está condicionado a
  Windows y se ejecuta después del pintado nativo. Por tanto, no es todavía
  una separación limpia entre presentación y comportamiento.
- `TColumnsFileView` mantiene el motor de listado y la interacción de archivos
  en la cuadrícula existente. Su dibujo de filas debe migrarse como una familia
  completa, sin sustituir la selección, ordenación, navegación ni virtualización.
- `TFileViewHeader`, `TFileViewFixedHeader` y `TPathLabel` contienen
  comportamiento de navegación, edición de ruta, historial, ordenación y
  redimensionamiento. No deben reemplazarse hasta definir adaptadores que
  preserven esos contratos.
- La reconstrucción debe seguir por familias: primero fundación y primitivas,
  después controles visuales autónomos, luego composición y finalmente
  adaptadores funcionales. El modo clásico debe continuar usando el camino
  original sin cambios visuales.

## Banda de pestañas independiente

`TFluentTabStrip` es un control visual autónomo. Se aloja como hermano superior
de `TFileViewNotebook`, no como dibujo superpuesto a su área nativa.

- En modo Fluent, `TFileViewNotebook` conserva la propiedad de las páginas,
  pero oculta las pestañas nativas. La banda independiente presenta los títulos
  y el estado activo.
- Los clics, doble clic, menú contextual, cierre con botón central, selección,
  creación de pestañas y arrastre se delegan al notebook existente.
- La banda no posee páginas ni vistas, no clona vistas y no altera la
  persistencia de pestañas.
- En modo clásico, la banda se oculta y se restaura la presentación nativa.
- La navegación por desbordamiento aparece cuando el número o longitud de
  pestañas excede el espacio disponible.
- `TFileViewPage` continúa siendo el propietario funcional de cada vista.

Esta primera integración requiere validación de compilación y de interacción
en Lazarus/Windows antes de considerarse terminada. Deben probarse el
drag-and-drop entre paneles, el menú contextual, el doble clic, el botón de
pestaña nueva y el cambio Fluent/clásico.
