# Arquitectura de la capa visual Fluent

Este documento define la arquitectura objetivo de la reconstrucción visual.
La maqueta `doc/maqueta/double-commander-fluent.html` es la fuente de verdad
para geometría, color, tipografía y estados. Las instrucciones del proyecto y
este documento no pueden introducir medidas que contradigan el CSS aprobado.

## Principios

- La presentación Fluent se separa de la lógica de navegación, fuentes de
  archivos, selección, ordenación, operaciones e historial.
- El estilo clásico conserva su camino de ejecución y sigue siendo el modo
  predeterminado mientras no se valide toda la migración.
- Los controles nativos pueden actuar temporalmente como adaptadores
  funcionales; no se debe superponer un segundo renderizador mientras el
  control nativo siga pintando la misma superficie.
- Cada familia de controles se migra de forma coherente, no mediante ajustes
  aislados que compitan por geometría o eventos.
- No se declara una fase terminada sin compilación y prueba visual en los
  widgetsets objetivo.

## Capas y contratos

1. **Tema:** resuelve modo Light/Dark y proporciona una paleta semántica
   inmutable para cada repintado. Los controles no consultan directamente
   APIs del sistema operativo.
2. **Métricas:** `uFluentStyle.pas` centraliza las medidas de la maqueta y el
   escalado DPI. Los controles no codifican radios, márgenes, alturas ni gaps.
3. **Renderer:** `uFluentRenderer.pas` contiene primitivas sin estado para
   superficies, bordes, esquinas, indicadores, selección, casillas y chevrons.
   Cada rutina restaura los atributos del canvas que modifica.
4. **Controles:** separan modelo/estado, hit-testing, eventos y pintura.
5. **Composición:** organiza paneles, cabeceras, barras y zonas de trabajo.
6. **Adaptadores:** conectan controles nuevos con los contratos funcionales
   existentes de Double Commander.

## Estado de la implementación

### Fundación

- `uFluentTheme.pas` es el único punto de resolución del tema actual y de la
  paleta. La consulta del modo oscuro del sistema en Windows queda aislada en
  esta unidad. Existe una preferencia explícita System/Light/Dark para que la
  futura opción de usuario no requiera cambios en los controles. La preferencia
  System/Light/Dark ya se guarda en la configuración y se puede ciclar desde
  Configuration > Fluent theme; el cambio invalida las superficies y vistas.
- `uFluentStyle.pas` es propietario de la tipografía y las métricas DPI.
  `uFluentRenderer.pas` es propietario de las primitivas de dibujo. Las métricas incluyen dimensiones de ventana, barras,
  paneles, pestañas, rutas, cabeceras, filas, selección, etiquetas, campos y
  botones de función. Las primitivas restauran los atributos de canvas que
  modifican.
- `TFluentPanel`, `TFluentTabStrip`, la cuadrícula de archivos y el breadcrumb
  consumen el mismo resolver de paleta; no duplican comprobaciones de
  plataforma para elegir Light/Dark.
- La pintura de `TFluentTabStrip` restaura fuente, pincel y lápiz en un
  bloque `try..finally`, de modo que un error durante el dibujo no contamina
  el estado gráfico del siguiente control que comparta el canvas.
- Los controles que toman una copia temporal de la fuente del canvas
  realizan esa copia dentro del bloque protegido. Si falla la captura, el
  objeto temporal también se libera y no queda una asignación parcial fuera
  del ciclo de restauración.

### Controles existentes y migración requerida

- `TFluentPanel` es un contenedor propio derivado de `TCustomControl`. Debe
  conservar alojamiento, alineación, eventos y tab-order. La superficie
  redondeada no implica clipping automático de los controles hijos. La
  composición principal aplica 12 px de margen exterior y separación entre
  paneles en Fluent; al desactivarlo, restaura el espaciado clásico. Los hosts
  `TPanel` usan el color de fondo de ventana, mientras que `TFluentPanel`
  pinta su superficie con el color semántico Panel; así las esquinas revelan
  el fondo del contenedor y no una segunda superficie rectangular.
- `TfrmMain.UpdateFluentPresentation` centraliza la geometría de las barras
  principales: toolbar superior de 48 px con botones de 36 px, zona de comando
  de 44 px con campo de 32 px y barra inferior de funciones de 42 px. En Fluent
  se presentan F3–F8 y se ocultan F9–F10; el modo clásico restaura las
  dimensiones, visibilidad y distribución originales. La toolbar principal y
  la intermedia conservan sus acciones y elementos configurables; la principal
  usa un callback de pintura para los estados hover/pulsado y ambas aplican
  tipografía Fluent sin alterar la transparencia nativa.
- `TFileViewWithPanels` aplica una pie de panel de 26 px, tipografía
  secundaria y colores semánticos; la altura y fuente clásicas se restauran al
  desactivar Fluent.
- `TFluentTabStrip` es una banda visual independiente. No posee páginas ni
  vistas. `TFileViewNotebook` mantiene páginas, clonación, activación, cierre,
  persistencia y drag-and-drop; en Fluent solo oculta su banda nativa.
- `TFluentSearchBox` encapsula el campo editable, placeholder e icono. El
  borde cambia al color Accent cuando el editor recibe foco; Enter ejecuta la
  búsqueda y Escape limpia el texto. El adaptador conserva el comando de
  búsqueda existente.
- `TFluentBreadcrumb` es un control visual independiente que construye los
  segmentos de la ruta y expone la ruta completa de cada segmento. Incluye la
  acción de actualizar. El adaptador de `TFileViewHeader` conserva navegación,
  selección de la carpeta hija, historial, edición de ruta, doble clic, menú
  contextual, actualización y zoom de fuente.
  La cabecera alterna entre breadcrumb Fluent y etiqueta clásica según la
  opción existente; no duplica la lógica de navegación.
- El árbol de directorios separado conserva `TShellTreeView`, sus eventos,
  navegación y ordenación personalizada. Tras aplicar los colores clásicos de
  preferencias, la integración Fluent vuelve a aplicar la paleta semántica al
  fondo, selección y tipografía; la actualización del tema también sincroniza
  esos tres colores sin recrear el árbol.

- `TFileViewNotebook` sigue derivando de `TPageControl`. Su sustitución
  completa no es segura hasta extraer los contratos de páginas, terminales,
  vistas, notificaciones y drag-and-drop.
- `TColumnsFileView` conserva la cuadrícula y el motor de archivos. El dibujo
  Fluent de filas consume métricas compartidas para radios, márgenes, foco y
  casilla de selección, y utiliza primitivas comunes para el indicador de foco
  y la casilla. La cabecera fija Fluent usa el color semántico Header, tipografía
  secundaria, indicador de ordenación y un único separador inferior, evitando
  el bordeado clásico por celda. La representación de filas todavía vive dentro
  de `DrawCell`; su extracción completa debe aislarse del cálculo de
  propiedades, selección, virtualización, navegación y ordenación. No se
  reemplazará la cuadrícula por un control que duplique el almacenamiento de
  archivos.
- `TFileViewHeader`, `TFileViewFixedHeader` y `TPathLabel` contienen lógica
  de edición de ruta, navegación por directorios padre, historial, ordenación,
  tooltips y redimensionamiento. Los nuevos controles deben delegar esas
  acciones mediante adaptadores explícitos. La línea de comandos conserva
  `TComboBoxWithDelItems` para mantener historial y eliminación de entradas;
  su superficie y tipografía reciben la paleta Fluent, pero todavía no es un
  control editable redondeado autónomo.

## Política de DPI y tipografía

- Las medidas de la maqueta se expresan a 100 % (96 DPI).
- Las medidas horizontales usan `FluentScaleX`; las verticales, `FluentScaleY`.
- `TFont.Size` usa puntos: 13 px de la maqueta se representan como 10 pt y
  12 px como 9 pt a 96 DPI. No convertir tamaños de fuente como si fueran
  dimensiones de control.
- Los radios almacenados son radios; las primitivas convierten a diámetros
  cuando la API de dibujo lo requiere.
- Cualquier métrica nueva se incorpora a `TFluentMetrics`, no al control que
  la necesita.

## Secuencia de reconstrucción

1. Consolidar tema, paleta, tipografía y métricas DPI. (Base implementada;
   falta validar preferencia manual y detección del tema del sistema en los
   widgetsets objetivo.)
2. Renderer: las superficies, bordes, esquinas, indicadores, casillas y
   chevrons están centralizados. Siguen pendientes el clipping real de hijos,
   sombras compatibles con los widgetsets y su validación visual.
3. Extraer controles autónomos: pestañas, breadcrumb, búsqueda, botón de tema
   y controles F3–F8 implementados; la cabecera de la cuadrícula ya tiene una
   ruta de dibujo Fluent. Siguen pendientes la sustitución de los campos
   nativos por superficies editables redondeadas y la extracción de las
   cabeceras a controles autónomos.
4. Reconstruir composición de paneles, barras y ventana.
5. Integrar adaptadores funcionales y preservar el camino clásico. Los
   adaptadores de pestañas y breadcrumb ya están conectados.
6. Validar visualmente Light/Dark, 100/125/150 % y resolución 1024×600.

## Restricciones de validación

- No introducir dependencias externas.
- No usar APIs exclusivas de Windows fuera de unidades o bloques condicionados.
- No cambiar el motor de archivos ni la semántica de operaciones.
- No ejecutar CI automáticamente para esta rama.
- No declarar compilación, pruebas o compatibilidad multiplataforma sin
  resultados reales de compilación y ejecución.


## Auditoría estática — 2026-12-20

- Se corrigió el contrato de `TFluentMetrics`: las tres métricas utilizadas
  por los botones de función ya están declaradas y se eliminó la declaración
  duplicada de `PanelFooterHeight`.
- Las primitivas de dibujo se separaron de `uFluentStyle.pas` y se
  centralizaron en `uFluentRenderer.pas`.
- La casilla de selección de las filas utiliza ahora la misma primitiva de
  checkmark que el resto de los controles.
- El cambio de tema del sistema vuelve a aplicar la presentación Fluent, y las
  etiquetas del menú de tema se muestran en español.
- Esta auditoría es estática. No se ha ejecutado `lazbuild` ni se han
  realizado pruebas visuales o multiplataforma.


## Auditoría estática — 2026-12-20 (continuación)

- Los paneles de composición usan `Palette.Background`; las superficies
  redondeadas usan `Palette.Panel`. Se corrigió la asignación uniforme de
  `Palette.Panel` a todos los `TPanel`, que hacía desaparecer el contraste
  de las esquinas.
- La cabecera fija de la cuadrícula dibuja el indicador de ordenación mediante
  el renderer existente y evita la ruta de dibujo clásica de celdas fijas.
- Las toolbars superior e intermedia aplican tipografía y estados flat/
  transparentes a sus botones existentes, conservando el modelo de acciones.
- No se ha ejecutado compilación ni CI; la validación de runtime y de los
  widgetsets sigue pendiente.

- Se añadió un punto de extensión de dibujo a `TKASToolBar`: el adaptador de
  la ventana dibuja superficies redondeadas para hover y pulsado con
  `uFluentRenderer`. El componente KAS sigue siendo independiente del tema
  Fluent y el callback queda inactivo en modo clásico.
- Se centralizó el radio de los botones de la toolbar en
  `TFluentMetrics.ToolbarButtonRadius`.


## Auditoría estática — 2026-12-20 (tercera pasada)

- Se corrigieron las llamadas al renderer de los botones de función, búsqueda
  y tema: cada radio X/Y recibe ahora la métrica de radio correspondiente y
  el ancho del borde ocupa su parámetro correcto. Antes, parte de estas
  llamadas interpretaba el ancho del borde como radio vertical.
- El campo de búsqueda muestra un borde Accent mientras el editor interno
  tiene el foco y vuelve al borde normal al perderlo.
- La línea de comandos conserva el combo de historial original y ahora recibe
  explícitamente los colores y la tipografía de la paleta Fluent.
- Cambios revisados estáticamente; no se ejecutó compilación ni CI.


- El botón de tema distingue estados normal, hover, pulsado y deshabilitado.
  El estado pulsado usa Selection; los demás colores proceden de la paleta
  semántica.

- Los botones F3–F8 mantienen ahora una superficie transparente en estado
  normal, con borde y texto semánticos; hover y pulsado aplican Hover y
  Selection respectivamente, según la maqueta.

- Se ajustaron los diámetros de las esquinas de las filas: `TCanvas.RoundRect`
  recibe diámetros, mientras que `TFluentMetrics` almacena radios. Las filas
  usan ahora el doble de cada radio, coincidiendo con la maqueta.

- Una comparación métrica directa con el CSS aprobado corrigió también la
  separación entre pestañas (2 px, no 6 px) y el padding derecho del buscador
  (12 px). Las medidas de referencia siguen centralizadas en
  `TFluentMetrics`.

- La primera comparación de Focus oscuro dejó una discrepancia con el CSS
  aprobado; la paleta usa ahora el valor exacto `#3A526B` de la maqueta.
  El botón de tema conserva la superficie transparente y sin borde en reposo,
  y usa el color SecondaryText para su icono, como el control de referencia.

- El breadcrumb rellena explícitamente las esquinas exteriores con
  `Palette.Panel`, que es la superficie contenedora en la maqueta, y restaura
  el estado del pincel al terminar de pintar.
- `TFluentPanel.Paint` restaura los atributos del canvas después de dibujar,
  tanto en Fluent como en modo clásico.
- `TFluentTabStrip.Paint` restaura fuente, pincel y pluma después de dibujar
  pestañas, acento y controles de desbordamiento.

- En filas Fluent, la primera columna conserva el color principal y las
  columnas de metadatos usan SecondaryText. Las filas seleccionadas o con
  foco elevan todas sus columnas al color principal, como en la maqueta.
- La primera cabecera de columna queda resaltada en Accent y negrita incluso
  cuando no es la columna de ordenación; las demás solo se resaltan al ordenar.


### Integración nativa desde el diseño Figma

- El diseño editable **Double Commander — Fluent Native UI** se usa como
  referencia de composición para las superficies de ventana, barras, paneles,
  pestañas, rutas, cabeceras, filas y barra de funciones. Sus coordenadas
  absolutas no se trasladan literalmente: la implementación LCL conserva
  alineación, anclajes, tamaños mínimos y comportamiento adaptable.
- `TFluentSurfacePanel` (`uFluentSurfacePanel.pas`) es un
  `TCustomControl` nativo con `csAcceptsControls` y
  `csOpaque`. Sustituye los hosts `TPanel` creados en
  tiempo de ejecución para la barra superior y la barra de estado. Pinta
  únicamente la superficie de fondo y deja que los controles hijos mantengan
  sus propias interacciones y renderizado.
- La toolbar original `TKASToolBar` y sus `TKASToolItem`
  siguen siendo responsables de configuración, personalización, arrastre,
  atajos y ejecución de comandos. El nuevo host no reemplaza ni duplica esas
  acciones.
- El prototipo de Figma utiliza Inter como sustituto visual; la aplicación
  mantiene la tipografía de plataforma definida por `FluentTypography`
  (Segoe UI Variable en Windows).
- Esta migración no se considera validada hasta compilar con FPC/Lazarus y
  comprobar la presentación en los widgetsets soportados.


- `UpdateFluentPresentation` now recognizes `TFluentSurfacePanel`
  explicitly during recursive theme propagation. Native toolbar/status hosts
  receive the active Fluent background and typography when the theme changes,
  rather than relying only on one-time assignments at construction.


- `TFluentPanel.AdjustClientRect` reserves horizontal corner clearance
  only. The Figma composition intentionally keeps the tab strip flush with
  the panel top and the footer flush with its bottom; applying the corner
  radius as a vertical inset displaced both and reduced the usable height.


- The command-line area host in fmain.lfm is now TFluentSurfacePanel, replacing the legacy TPanel while retaining the original TComboBoxWithDelItems child. The combo remains the authoritative command editor so its history, keyboard navigation, deletion support, and existing event handlers are preserved. Its native combo frame is intentionally not faked or replaced until a cross-widgetset Fluent combo implementation can preserve those semantics.


- File-row outer corners now use `FluentDrawRoundedSurface`, the shared
  stateless renderer, rather than calling `Canvas.RoundRect` directly. This
  keeps row geometry on the common renderer path and ensures brush/pen state
  is restored around the rounded surface; the adjacent cell fills still join
  the rounded ends into one continuous multi-column row.


- The joins between the rounded first/last file cells and their square
  interior now derive their fill overlap from `FileRowRadiusX * 2` instead of
  a fixed 12-pixel literal. This keeps the multi-column row continuous when
  DPI scaling or the shared row-radius metric changes.


- File selection-slot and icon-to-text spacing now reuse the centralized
  `FileRowHorizontalPadding` metric instead of duplicating an 8-pixel value.
  Both positions therefore follow the same DPI-aware row spacing token.


- Sorted Fluent column headers reserve an explicit DPI-scaled gap after the
  sort-direction glyph. The gap is part of `TFluentMetrics`, so header text
  does not sit directly against the indicator and the classic header spacing
  remains unchanged.


- The tab strip's width cap, horizontal inset, overflow-arrow geometry, and
  arrow glyph offsets are now centralized in DPI-scaled `TFluentMetrics`.
  This removes duplicated geometry literals while preserving the existing
  tab overflow layout and hit rectangles.

- The tab baseline now uses the shared vertical inset metric instead of
  deriving the same four-pixel offset from a hard-coded 30-pixel height.

- `TFluentSpeedButton.Paint` now snapshots and restores the canvas font,
  brush, and pen in a `try..finally` block. The shared rounded-surface renderer,
  glyph, and caption therefore cannot leak drawing state into later controls,
  including when painting exits through an exception.

- `TFluentSearchBox.Paint` also restores pen and brush state through
  `try..finally`, including the pen style used by its search glyph. This keeps
  custom drawing isolated from the embedded editor and subsequent LCL paints.

- The theme toggle and breadcrumb now protect their complete paint routines
  with `try..finally`. They restore pen style as well as color/width, brush
  state, and (for the breadcrumb) the original canvas font, even if drawing
  raises an exception.

- Dynamically created `TCustomTreeView` controls (including the shell tree)
  now receive the active Fluent panel surface, secondary typography, and text
  color during recursive presentation updates. The native tree control and
  its navigation, selection, and sorting behavior remain unchanged.
- The disk-toolbar host `TKASToolPanel` derives from `TToolWindow`,
  not `TPanel`; it therefore has an explicit Fluent background and typography
  branch in recursive theme propagation. Its streamed parent-color/font
  inheritance is restored when Fluent mode is disabled.
- The native `TSynEdit` log window keeps its editor behavior and receives
  Fluent text-area, gutter, and typography colors. Returning to classic mode
  restores the standard editor surface, gutter color, and configured log font.
- Dynamically created virtual terminals receive the Fluent surface and
  foreground colors after their configured console font is applied. Per-tab
  terminals are themed at creation as well, without changing PTY ownership,
  terminal emulation, or synchronization behavior.
- The operations panel exposes a palette setter for its background, text, and
  borders. Its operation-state progress gradients remain sourced from the
  existing progress-color preferences; classic mode restores legacy surfaces.
- Disk-selection toolbars reuse the main toolbar's rounded hover/pressed
  surface renderer and Fluent typography. Their existing KAS tool buttons,
  actions, glyph loading, drag/drop handlers, and user-defined layout remain
  intact; classic mode removes the Fluent draw callback and restores inherited
  toolbar colors and button fonts.
- Native drive, directory-hotlist, and panel-navigation buttons retain their
  original widget classes, glyphs, actions, and configured flat behavior while
  receiving the Fluent foreground color.
- The tree-view menu popup adopts Fluent window, toolbar, label, and search
  field surfaces when Fluent mode is enabled. Its tree item colors remain under
  the existing user-configurable tree-menu color preferences.
- Dynamically assembled message dialogs apply Fluent window, panel, label,
  edit, combo-box, and standard-button colors at creation time. Their button
  actions, keyboard navigation, sizing, and clipboard-copy behavior are
  unchanged; classic dialogs retain inherited widget colors.
- File-operation progress dialogs receive Fluent window, panel, label, and
  button typography/surfaces at creation. The custom KAS progress bars retain
  their existing state-specific rendering and color preferences, and operation
  controls, pause/cancel behavior, and queue handling are not modified.
- The operation-queue confirmation dialog receives Fluent window and panel
  surfaces plus button typography. Queue selection, hotkey registration,
  command dispatch, and native button glyphs remain unchanged.
- The Find Files dialog applies Fluent surfaces and typography to its window,
  panels, labels, edit fields, combo boxes, checkboxes, and standard buttons.
  Search-result list font/drawing preferences and all search/plugin actions
  remain unchanged.
- The Multi-Rename dialog applies Fluent surfaces and typography to its window,
  panels, labels, edit fields, combo boxes, checkboxes, and standard buttons.
  The rename preview grid keeps its existing custom drawing and selection
  colors; preset, mask, preview, and rename actions are unchanged.
- The duplicate-selection dialog applies Fluent window and form-control
  surfaces/typography without changing its file-marking, sorting, or selection
  algorithms.
- The Options window receives Fluent window, panel, label, and standard-button
  chrome. Individual option-editor widgets, the options tree, and their
  specialized rendering/settings are deliberately left under their own
  implementations.
- The path-range, text-range, and search/replace helper dialogs apply Fluent
  window, panel, label, edit, radio-button, checkbox, and standard-button
  styling. Their text-selection calculations, search history, and native
  editing behavior remain unchanged.


- The About dialog applies Fluent window/panel surfaces, memo background,
  typography, and accent-colored title/home-page link while retaining version
  metadata, clipboard export, logo loading, and external-link behavior.
- The file-attributes editor applies Fluent panel/group-box surfaces and
  typography to its controls. Tri-state permission values, platform-specific
  attribute groups, reset behavior, and attribute-string generation remain
  unchanged.
- The encoding-selection dialog styles its dynamically-created checkboxes and
  scroll surface after populating the list. Encoding choices and checkbox
  object-state mapping are unchanged.
- The checksum-verification window applies the Fluent palette to its SynEdit
  surface and gutter, and resolves neutral log headings against the current
  text color. Existing success/error log colors, keyboard handling, and
  verification-result generation are preserved.


- The Open With dialog applies Fluent window/panel surfaces, field and button
  typography, and a dark-aware application tree surface. Application discovery,
  category ordering, icons, custom command handling, and association actions
  remain unchanged.
- The hard-link dialog applies Fluent window, edit-field, label, and button
  colors/typography without changing path resolution, privilege elevation,
  logging, or hard-link creation behavior.


- The print-setup dialog applies Fluent window/group-box surfaces and
  typography while preserving the existing margin values, spin-edit controls,
  and modal validation behavior.
- The create-directory dialog styles its window, path combo box, labels,
  extended-syntax checkbox, and panel without changing autocomplete, history,
  path normalization, or extended-directory parsing.
- The file-mask dialog styles its input fields, template list, labels,
  checkboxes, and buttons while preserving search-template selection,
  attribute-filter editing, and legacy/full dialog modes.
- The symbolic-link dialog applies Fluent surfaces and typography to its
  fields, labels, checkbox, and buttons. Relative-path handling, elevation,
  logging, and symbolic-link creation remain unchanged.


- The archive-packing dialog applies Fluent surfaces and typography after its
  archive/plugin controls are populated. Packer selection, WCX/MultiArc option
  negotiation, archive naming, encryption, and volume settings are unchanged.
- The archive-extraction dialog applies Fluent surfaces and typography to its
  destination, password, mask, and extraction options. Archive capability
  checks, overwrite preferences, extraction masks, and operation queueing are
  unchanged.
- The directory-synchronization dialog applies Fluent window/panel surfaces and
  typography to standard controls. The custom-drawn comparison grid, configured
  synchronization status colors, progress-bar rendering, and synchronization
  model/actions are intentionally left under their existing renderers.


- The text editor applies the Fluent window, editor surface/text, and status-bar
  palette after loading its existing editor preferences. Syntax highlighting,
  encoding, line endings, search/replace, multi-caret editing, and file I/O are
  unchanged; configured editor font and editing options remain authoritative.
- The differ applies Fluent surfaces to its comparison panes and status bar.
  Text-difference highlighting, binary-difference colors, synchronized scrolling,
  comparison options, and custom diff renderers remain unchanged.
- The viewer applies Fluent surfaces to its text and folder-list areas and its
  status bar. Image backgrounds, image processing, WLX plugin rendering,
  transparency, and image-editing preferences remain unchanged.


- The file-properties dialog applies Fluent window, panel, tab, label, field,
  checkbox, and plugin-grid surfaces/typography. File metadata, plugin values,
  permission tri-state handling, owner/group selection, folder-size calculation,
  and property-operation behavior remain unchanged.
- The change-file-properties dialog applies Fluent surfaces and typography to
  timestamp, Windows attribute, and Unix permission controls. Date/time values,
  copy-from-source/target/clipboard actions, tri-state semantics, and recursive
  operation settings remain unchanged.
- The advanced change-file-properties loader applies Fluent surfaces and
  typography to its source selector, attribute options, and dialog buttons.
  Source selection and the selected property-copy options remain unchanged.


- The image-modification dialog applies Fluent window, panel, label, edit,
  spin-edit, radio-button, checkbox, and button styling. Image dimensions,
  aspect-ratio locking, JPEG quality, remembered destination paths, and
  copy/move destination selection retain their existing behavior.


- The command-line confirmation dialog applies Fluent surfaces and typography
  to its command, parameter, and working-directory fields without changing
  command confirmation or value propagation.
- The file-comment editor applies Fluent window and memo surfaces plus
  typography to its labels and buttons. Encoding display, comment editing,
  hotkey registration, and save behavior are unchanged.
- The hotlist import/export dialog applies Fluent window and tree-view surfaces,
  typography, and button styling. Directory-tree selection and import/export
  behavior remain unchanged.
- The external-file execution dialog applies Fluent window and label/button
  typography while retaining its size workaround, temporary file-source
  lifecycle, and wait/close behavior.


- The copy/move dialog applies Fluent window, panel, group-box, label, path-edit,
  checkbox, and button styling after its operation-specific option controls are
  created. Destination autocomplete, queue selection, operation options,
  hotkeys, and copy/move execution remain unchanged.


- The find-text dialog applies Fluent field, checkbox, label, and button styling
  without changing search history, matching options, or keyboard behavior.
- The sort-list dialog applies Fluent list, label, and button styling while
  retaining drag-and-drop ordering and its existing sorting behavior.
- The master-key dialog applies Fluent surfaces and typography to password,
  key-derivation, and work-factor controls. Argon2 selection, parameters,
  password validation, and key-derivation tests remain unchanged.


- The Windows file-unlock dialog applies Fluent surfaces and typography to its
  handle grid, fixed header, and action buttons. Handle selection, unlock and
  process-termination actions, and the existing column-sizing behavior remain
  unchanged.


- The packed-file information dialog applies Fluent window, panel, metadata
  field, label, and action-button styling after archive metadata is populated.
  Packer details, file attributes, size/compression calculations, and unpack
  or execute actions remain unchanged.


- The file-properties plugin grid now uses the same secondary surface and
  header colors as the rest of the Fluent dialog, including its fixed header
  font. Plugin-provided property rows and their data remain untouched.
- The print-setup dialog now applies Fluent colors and typography to its
  floating-point margin editors as well as its labels and group box. Margin
  values, precision, validation, and print settings are unchanged.


- The checksum-generation dialog applies Fluent colors to its output path,
  algorithm selectors, file-format options, and line-ending controls. Hash
  selection, output naming, stored preferences, and queue behavior are
  unchanged.
- The file-linker dialog applies Fluent surfaces and text colors to its file
  list, destination field, grouping panels, and action buttons. File ordering,
  target-path selection, and the combine operation are unchanged.
- The checksum benchmark window applies Fluent styling to its results grid,
  fixed header, caption, and close action. Benchmark execution, measurements,
  and result sorting are unchanged.


- The hotkey editor applies Fluent surfaces and typography to shortcut fields,
  command parameters, applicable-control groups, conflict labels, and actions.
  Shortcut capture, conflict detection, helper menus, and dynamically added
  shortcut sequence fields retain their existing behavior; shortcut glyphs
  use the Fluent accent instead of the classic red.


- The multi-rename wait dialog applies Fluent window, message, and button
  typography before opening the external editor. The editor launch, modal
  confirmation, and multi-rename workflow are unchanged.


- The options dialog now applies Fluent styling to its navigation tree, search
  field, and editor host. Newly instantiated option-editor frames are themed
  recursively after initialization, including labels, buttons, edits, combos,
  checkboxes, lists, trees, page controls, and scroll surfaces. Controls created
  lazily on first selection receive the active palette too. The editors retain their native
  control classes, configuration logic, and specialized drawing behavior. The options window also
  reapplies the current palette when it receives a system-theme change.


- Plugin option pages now style their native string grids with Fluent body and
  fixed-header surfaces/fonts. Plugin rows, activation state, drag-and-drop,
  and plugin-specific data remain unchanged.
- The syntax-highlighter options tree uses Fluent selected and unselected
  surfaces while retaining the per-language foreground, background, and frame
  color swatches drawn beside each syntax element.
- The shared options chrome now also themes notebook controls and their pages,
  covering legacy option frames that use TNotebook rather than page controls.


- Custom-column and hotkey option grids now use Fluent body surfaces, fixed
  header surfaces, and shared typography. Their existing grid editing,
  sorting, command-specific hotkey emphasis, and custom-column preview
  behavior remain owned by the original controls. Both grids refresh their
  Fluent palette when the application theme changes.


- File-association option lists retain their owner-drawn icons and text layout,
  but selected rows now use the Fluent selection surface and foreground.
  Their drawing handlers restore brush, pen, and font state after painting and
  show the focused-row indicator in Fluent mode. Classic selection colors
  remain unchanged when Fluent mode is disabled.
- The file-type color-category list follows the same Fluent selection surface
  and foreground for the selected row, while preserving each category's
  configured text color and the configured file-panel background for unselected
  rows. Its owner-draw handler now restores the canvas state after painting and
  retains the focused-row indicator. Classic cursor colors remain unchanged
  when Fluent mode is disabled.

- The shared options chrome now applies Fluent typography to radio buttons,
  including choices in legacy option frames. Their native radio indicators,
  checked state, keyboard navigation, and event handlers remain unchanged.

- Native list-view controls in option frames now explicitly detach their surface
  and font from parent inheritance before applying the Fluent secondary
  typography and palette. This keeps list backgrounds and text consistent
  when frames are created lazily or the application theme changes; list-view
  columns, sorting, selection, and item data are unchanged.

- Radio-group controls in lazily created option frames now receive the Fluent
  surface and secondary typography explicitly. Their individual radio items,
  selected index, keyboard interaction, and change notifications remain native.

- Option-frame check groups and track bars now receive the Fluent surface
  background. Check-group typography follows the secondary UI font; slider
  values, event handlers, and native interaction remain unchanged.

- Option-frame tree views now use the Fluent secondary surface for their
  background and the shared Fluent selection/foreground colors for selected
  rows. Tree navigation, multiselection, drag-and-drop, sorting, and each
  tree's existing item data remain unchanged.

- The directory-hotlist tree now keeps its focused and unfocused selection
  surfaces within the active Fluent palette. Its original system highlight and
  inactive-selection colors remain in effect when Fluent mode is disabled;
  multiselection and drag-and-drop behavior are unchanged.

- The icon-options page regenerates its folder and drive preview bitmaps when
  the application theme changes. In Fluent mode, the preview renderer receives
  the updated page surface color, preventing baked-in icon backgrounds from
  remaining on the previous light/dark theme. Icon size and theme selections
  are unchanged.

- Grouped file-name edits and extended spin edits in the options dialog now
  receive explicit Fluent surface and typography settings, including
  floating-point spin editors. The file chooser button, numeric buddy controls,
  validation, value ranges, and existing event handlers remain native and
  unchanged.

- Memo controls and string grids in dynamically created options pages now
  receive explicit Fluent surfaces, foreground typography, and grid-header
  colors. Memo editing, grid cell data, selection, and existing plugin
  configuration behavior remain unchanged.

- Static-text controls in dynamically created option frames now receive the
  Fluent background and secondary typography, including labels implemented
  with `TStaticText`. Their text content, alignment, and native interaction
  remain unchanged.

- The shared options chrome also covers specialized descendants of standard
  LCL controls: KAS group boxes inherit the Fluent group-box surface and
  typography, and auto-width combo boxes inherit the Fluent combo-box colors
  and font. Their autosizing and layout overrides remain intact. The external
  divider-bevel component is left on its own renderer because its implementation
  is not part of this repository and its drawing contract has not been verified.

- The favorite-tabs options tree now uses Fluent selection and foreground
  colors while focused, and the Fluent hover surface while unfocused. Its
  original system highlight colors are retained in classic mode; tree editing,
  multiselection, and drag-and-drop remain unchanged.

- The shared options theme helper now styles the LCL `TCustomEditButton`
  base class, covering both file-name and directory edit controls (including
  the toolbar's directory path field). Their embedded browse buttons and
  dialog behavior remain native.

- The shared options chrome helper now explicitly applies the Fluent background
  and secondary typography to LCL toolbars. Dynamically-created toolbar
  previews in the toolbar options page therefore follow theme changes without
  replacing their KAS toolbar buttons, glyphs, actions, or customization logic.

- The toolbar options page also applies the current Fluent palette at the point
  each preview toolbar is created. This covers toolbars added after the options
  dialog has already been themed, rather than relying only on the initial
  recursive theme pass. Preview toolbar buttons also use the shared Fluent
  renderer for hover and pressed surfaces; their KAS actions, glyph loading,
  drag-and-drop, and customization behavior remain unchanged. The preview
  renderer clears the native square hot fill to the toolbar background and
  restores the canvas brush state before painting rounded hover or pressed
  surfaces, matching the main toolbar.

- Owner-drawn frame-style and frame-edge previews in the editor color options
  now use Fluent surfaces and foreground colors, including the selected-row
  state. Their drawing handlers restore brush, pen, font, and pen-cap state
  after painting. The line patterns and configured edge-color preview remain
  intact.

- The main-command selector dialog now applies the Fluent palette to its
  window, panels, labels, filters, lists, and native buttons. Its owner-drawn
  command list uses Fluent category, selection, secondary-hint, and accent
  colors while preserving command icons, sorting, filtering, hotkeys, keyboard
  navigation, and the classic rendering path.

- The operations viewer now uses Fluent surfaces and typography for its
  operation and queue rows, selection state, progress tracks, status glyphs,
  separators, and expand indicators. Operation progress, pause/resume state,
  queue interaction, drag-and-drop, and the classic themed-tree rendering path
  remain intact.

- Runtime-created dialog API windows now apply Fluent surfaces and secondary
  typography after their initialization callback has populated the controls.
  The shared dialog host covers panels, group boxes, edits, combos, lists,
  labels, static text, checkboxes, radio buttons, and standard buttons without
  changing dialog callbacks, control names, message routing, or classic mode.


- The main-command selector's owner-drawn list now saves and restores the
  canvas font, brush, and pen around each item draw. This prevents Fluent
  category/selection/hint/hotkey colors and styles from leaking into later
  list items or other controls; command metadata, icons, selection updates,
  and the classic drawing path are unchanged.

- The main-command selector's owner-drawn list now restores the canvas font
  color/style and brush color after each item. The saved state uses scalar
  properties rather than per-row object allocations, preserving the rendering
  path's low overhead while preventing category, selection, hint, and hotkey
  styling from leaking into subsequent controls.
- The navigation tree menu's post-paint renderer now restores its font color
  and style plus brush color and style after drawing each row. Its configured
  shortcut, secondary-text, search-match, and selection colors remain intact.
- The operations viewer's custom tree-row renderer now restores font, brush,
  and pen state after each row, including progress tracks, status icons,
  expand indicators, and separators. The state snapshot uses scalar properties
  to avoid allocations in the frequently invoked paint callback.

- File-column header drawing now snapshots and restores the incoming
  `TTextStyle` around the custom header renderer. Per-column alignment for
  title-like headers remains active while drawing the cell, but no longer
  leaks into subsequent grid painting. This does not alter file-row rendering,
  sort indicators, user column alignment, or classic-mode colors.

- The file viewer now reapplies its Fluent window, text, folder-list, and status
  surfaces when the application theme changes. Its scaled-image fast path also
  restores the canvas brush and antialiasing mode after drawing, without
  changing image pixels, transparency backgrounds, or editing behavior.
- The text editor and file differ window now reapply their Fluent surfaces when
  the application theme changes. The editor continues to refresh its selected
  syntax highlighter, and the differ continues to retain configured added,
  deleted, and modified colors.
- The operations progress panel now restores the incoming canvas font, pen,
  and brush colors and styles after painting. Progress-state colors, gradients,
  paused/stopped patterns, and queue interaction remain unchanged.

- File-operation progress dialogs now reapply their Fluent window, panel, label,
  and button surfaces when the application theme changes while an operation is
  running. The progress bars retain their operation-state colors and native
  rendering, and the operation timer, pause/resume, cancellation, and queue
  behavior are not reinitialized by the theme notification.

- The checksum benchmark results window reapplies its Fluent palette on
  application theme notifications, including while the benchmark is running.
  Its result grid, benchmark operation, and completion handling are unchanged.

- Long-lived modal dialogs now refresh their Fluent styling when the application
  theme changes: copy/move options, duplicate selection, command-line execution
  confirmation, and the multi-rename path/text range selectors. Their existing
  controls and operation-specific behavior are retained; the recursive styling
  helpers are reused rather than rebuilding dialog state.
- The external-file execution wait window now reapplies its Fluent palette
  on runtime theme changes. Its wait-data completion and temporary file-source
  lifetime remain unchanged.

- The viewer's find dialog, hard-link creation dialog, hotlist import/export dialog,
  and editor search/replace dialog now reapply their Fluent window and control
  styling when the application theme changes. Their existing search history,
  tree selection, path handling, and dialog actions remain unchanged.

- The file-properties, open-with, viewer find, hard-link, hotlist import/export,
  and editor search/replace dialogs now refresh their Fluent control palette on
  runtime theme notifications. The refresh reuses each dialog's existing control
  styling and does not reload file metadata, application lists, search history,
  hotlist selections, or user-entered paths.

- The master-key, advanced file-properties loading, and file-description dialogs
  now reapply their Fluent surfaces and control typography when the application
  theme changes. The refresh does not reset password input, Argon2 parameters,
  selected property sources, description text, or registered hotkeys.

- The hotkey editor, custom-list sorting dialog, and image-modification dialog now
  reapply their Fluent palette when the application theme changes. The hotkey
  editor continues to style shortcut fields as they are created dynamically;
  sorting drag-and-drop, image paths, dimensions, quality controls, and shortcut
  editing behavior remain unchanged.

- The synchronization execution-options dialog and synchronization property-selection
  dialog now apply and refresh the Fluent palette, including the embedded file-property
  frame and generated button-panel controls. The plugin configuration dialog also
  refreshes its nested controls while preserving plugin paths, capability flags,
  extension lists, and existing plugin configuration actions.


- La auditoría de formularios detectó que `TfrmButtonForm` aplicaba el tema solo
  durante la construcción. Su rutina de estilo ahora es un método reutilizable
  y el formulario base responde a `CM_THEMECHANGED`; esto cubre también los
  diálogos derivados que no implementan un controlador propio.
- `TfrmSplitter` completa esa cobertura con los controles propios de división
  de archivos (grupo, selector de tamaño, unidades, campos y opciones) y
  vuelve a aplicar su estilo después de un cambio de tema. Se mantienen intactos
  el cálculo de volúmenes, las rutas, la validación y la ejecución de la operación.
- El splash de inicio conserva su geometría compacta y el logotipo original,
  pero ahora aplica la paleta Fluent a su superficie y etiquetas. `TfrmConnectionManager`
  no se incorpora a la migración porque su constructor
  y la carga de conexiones están actualmente comentados. El formulario
  `TfrmHackForm` es un contenedor vacío sin interfaz funcional.


- La auditoría de la composición principal detectó que el recorrido recursivo
  aplicaba el color Fluent a las etiquetas y botones nativos, pero conservaba
  parte de la tipografía heredada. Ahora los `TLabel`, `TSpeedButton` y
  `TButton` de la ventana principal usan el rol tipográfico secundario común,
  manteniendo los overrides semánticos posteriores (como las teclas de función),
  los glyphs, las acciones y el comportamiento clásico.


- La cabecera de los paneles de archivos conserva la fuente configurable del
  usuario en el modo clásico. En Fluent, la ruta de navegación nativa usa el
  rol tipográfico secundario compartido; al volver al modo clásico recupera la
  fuente configurada. La transición se aplica tanto al activar/desactivar la
  presentación como al actualizar las opciones de fuente, sin modificar la
  navegación, el historial ni la edición de rutas.


### Actualización por cambios de DPI

- La ventana principal vuelve a aplicar la composición Fluent cuando Lazarus
  notifica un ajuste de DPI, después de actualizar el espaciado y las
  restricciones del formulario. Así se recalculan las dimensiones asignadas
  explícitamente a barras, línea de comandos y teclas de función.
- La cuadrícula de archivos conserva su política existente de no autoescalar
  anchos de columnas, pero actualiza las métricas Fluent, la altura de filas y
  la altura de cabecera ante `lapAutoAdjustForDPI`. Esto evita mantener
  dimensiones de la escala anterior al mover la ventana entre monitores.


### Auditoría de contraste y estados de color

- Se compararon los tokens de las paletas Light/Dark con las variables CSS de
  la maqueta. Los colores de texto principal, texto secundario, acento y
  etiquetas semánticas se mantienen; no se modificaron por preferencia estética.
- Se corrigió el token Focus oscuro a `#3A526B`, que es el valor aprobado.
  El botón de cambio de tema usa `SecondaryText` en lugar de `Accent`, igual
  que el icono heredado del color secundario de la barra de título en la maqueta.
- Los estados hover y pressed siguen usando `Hover` y `Selection`; el estado
  disabled conserva `SecondaryText`. No se alteraron los colores semánticos
  de archivos, iconos ni operaciones.
- Auditoría estática: no se ejecutó compilación, CI ni prueba visual.
- Se amplió la comprobación a los estados que realmente se pintan: el cursor
  activo usa Text sobre Focus (12.77:1 Light; 7.22:1 Dark), las filas
  seleccionadas no enfocadas usan SecondaryText sobre Selection (5.24:1;
  5.14:1), y las filas normales usan SecondaryText sobre Panel (6.05:1;
  7.51:1). Los tres pares superan WCAG AA para texto normal.
- La cabecera de archivos y las pestañas inactivas usan SecondaryText sobre
  Header/Panel; las cabeceras destacadas usan Accent sobre Header/Panel.
  Los pares revisados superan 4.5:1 en ambos temas. Las etiquetas de estado
  rojo y azul también superan AA sobre sus fondos correspondientes.
- No se cambió ningún color: la revisión de los estados efectivos no encontró
  una combinación de texto que requiera alterar la maqueta aprobada.

- Contraste calculado con la fórmula WCAG para texto normal (referencia AA:
  4.5:1): Light, texto principal 16.10:1, secundario 6.05:1 y Accent
  5.67:1 sobre Panel; Dark, 12.61:1, 7.51:1 y 7.85:1 respectivamente.
  Las etiquetas semánticas también superan 5.5:1 en sus pares de fondo/texto.

### Restauración del tema clásico

- Al salir de Fluent, la ventana principal recupera el color nativo `clBtnFace`.
- Los paneles, editores, combos, etiquetas y botones nativos vuelven a heredar
  colores y fuentes de sus contenedores, deshaciendo las asignaciones explícitas
  aplicadas por la presentación Fluent.
- El árbol de directorios separado recupera los colores del panel de archivos
  (`ForeColor`, `BackColor` y `CursorColor`) y la fuente configurada en
  `gFonts[dcfMain]`. El registro SynEdit conserva su ruta específica de
  restauración y las operaciones mantienen su restauración propia.
- Los controles Fluent que permanecen ocultos en modo clásico se actualizan
  nuevamente al activar Fluent; no se sustituyen acciones ni controles nativos.

### Persistencia y cambios de tema

- `FluentStyleEnabled` y `FluentThemePreference` se leen y escriben en la
  configuración global. La preferencia usa `0` = sistema, `1` = claro y
  `2` = oscuro; valores fuera de ese intervalo se normalizan a sistema.
- La preferencia de tema se conserva aunque el estilo Fluent esté desactivado,
  de modo que al reactivarlo se recupera el modo elegido.
- El botón de la barra alterna entre claro y oscuro; el elemento de menú
  recorre sistema, claro y oscuro.
- `AppThemeChange` vuelve a aplicar la presentación Fluent tras una señal
  de cambio de tema del sistema. En Windows, el modo sistema consulta el
  estado oscuro de la integración `DARKWIN`; en otras compilaciones el
  modo sistema usa la paleta clara.
- El formulario de opciones y sus editores reciben `CM_THEMECHANGED` para
  actualizar los controles que implementan su propia presentación.

### DPI y escalado

- Las métricas geométricas Fluent se centralizan en `uFluentStyle` y parten
  de dimensiones de referencia a 96 DPI mediante `ScaleX` y `ScaleY`.
- La aplicación tiene `Scaled=True` y el manifiesto Windows declara
  `dpiAware=true`: la configuración actual es consciente del DPI del sistema,
  pero no declara `PerMonitorV2`.
- Tras `lapAutoAdjustForDPI`, la ventana principal vuelve a aplicar sus
  métricas y ambos `TFileViewNotebook` recalculan la altura de la tira de
  pestañas y la presentación de las cabeceras de cada vista.
- `TFluentSearchBox` recalcula las posiciones de su editor y placeholder
  durante `Resize`; las dimensiones de la barra Fluent y sus controles
  superiores se vuelven a asignar desde `UpdateFluentPresentation`.
- La implementación no debe describirse como compatible con DPI distinto
  por monitor: `ScaleX`/`ScaleY` usan el PPI global de pantalla y el manifiesto
  no solicita conciencia `PerMonitorV2`. La compatibilidad por monitor
  requiere una revisión independiente de la política DPI de Lazarus y de
  todos los diálogos/controles nativos antes de cambiar el manifiesto.

- Revisión de ventanas auxiliares: los formularios revisados conservan su
  geometría LFM y el ajuste estándar de Lazarus; no se añadieron llamadas
  indiscriminadas a `FluentScaleX/Y`, que podrían duplicar el escalado que
  realiza LCL sobre los controles del formulario.
- Controles creados dinámicamente: `TfrmChooseEncoding` crea sus casillas
  antes de aplicar recursivamente el tema; `TDialogBox` aplica el tema después
  de `DN_INITDIALOG`, cuando el callback ya ha creado los controles; y
  `TfrmOptions.CreateEditor` aplica el tema después de inicializar cada frame.
- La revisión detectó además que `TfrmAbout.CMThemeChanged` solo actualizaba
  los colores de enlaces y no la paleta Fluent del formulario. Se extrajo el
  recorrido de controles a `ApplyFluentAboutTheme` y ahora se reaplica la
  paleta y el color Accent cuando cambia el tema con el diálogo abierto.
- No se encontró evidencia suficiente para modificar las dimensiones de los
  diálogos revisados: sus controles se apoyan en el escalado LCL y no en
  métricas Fluent fijas. La validación de DPI por monitor sigue pendiente.

### Verificación de refresco de controles Fluent tras un ajuste DPI

Se revisó el recorrido de lapAutoAdjustForDPI y la actualización de los controles
que dependen de las métricas compartidas:

- TfrmMain.DoAutoAdjustLayout vuelve a ejecutar UpdateFluentPresentation
  después del ajuste de Lazarus y actualiza explícitamente ambos notebooks.
- TfrmMain.UpdateFluentPresentation vuelve a asignar las dimensiones y el
  espaciado de la toolbar, el botón de tema, la búsqueda, la línea de comandos,
  la barra de funciones y la barra de estado. También recalcula las etiquetas
  F3–F8 y la distribución de sus botones.
- TFileViewNotebook.UpdateFluentPresentation recalcula la altura de la tira
  de pestañas y propaga la actualización a las vistas con paneles.
- TFileViewHeader.UpdateFluentPresentation vuelve a asignar la altura y los
  márgenes de la ruta Fluent. TFileViewWithPanels.UpdateFluentPresentation
  actualiza la altura y la tipografía del pie de panel.
- TFluentSearchBox.Resize recalcula los límites del editor y del placeholder;
  además, la actualización de la ventana vuelve a establecer su altura.
- Los controles de dibujo (TFluentTabStrip, TFluentBreadcrumb, TFluentPanel,
  TFluentSpeedButton y TFluentThemeButton) consultan las métricas compartidas
  durante el dibujo, por lo que no conservan radios ni grosores geométricos
  codificados para un único DPI.

Esta revisión confirma la ruta de actualización para un cambio de DPI que
Lazarus notifique a la aplicación. No demuestra que Windows envíe ni que LCL
gestione correctamente cambios entre monitores con escalas distintas: las
funciones ScaleX/ScaleY continúan dependiendo del PPI global disponible en
LCL y el manifiesto no declara PerMonitorV2.

No se habilitó PerMonitorV2, no se modificó la política DPI del proyecto y no
se aplicó escalado manual a los diálogos. La comprobación de cambios reales
entre monitores y de los distintos widgetsets sigue requiriendo pruebas en
ejecución.
### Auditoría de tipografía y textos de la maqueta

Se compararon los roles tipográficos de Fluent con las reglas CSS de la maqueta:

- El texto principal de la maqueta usa 13 px; Fluent usa 10 pt mediante
  TFont.Size, equivalentes a aproximadamente 13,33 px a 96 DPI.
- El texto secundario de cabeceras, rutas, búsqueda, pies y botones usa 12 px
  en la maqueta; Fluent usa 9 pt, equivalentes a 12 px a 96 DPI.
- Las etiquetas de fila usan 11 px en la maqueta; el rol de etiqueta Fluent
  usa 8 pt, equivalentes a aproximadamente 10,67 px a 96 DPI.
- La familia configurada es Segoe UI Variable, coincidente con la primera
  familia de la pila tipográfica de la maqueta.

Se encontró y corrigió una diferencia textual en el buscador: el placeholder
decía «Buscar en archivos», mientras que la maqueta aprobada especifica
«Buscar en esta carpeta». El control ahora utiliza el texto de referencia.

El botón de tema dibuja su superficie de 30 × 26 px centrada dentro del host
de toolbar de 48 px; por tanto, el alto del control anfitrión no cambia el
tamaño visible del botón. Su ubicación continúa en el host de toolbar, no en
el área no cliente de la barra de título nativa de Windows. No se alteró esa
integración en esta revisión para evitar introducir una barra de título
personalizada o interferir con los controles de ventana del sistema.
### Auditoría de estados interactivos de controles Fluent

Se compararon los estados hover, pressed, disabled, selección y foco de los
controles propios con la maqueta aprobada.

Se corrigió un defecto en TFluentBreadcrumb: la zona de actualización no
mantenía un estado hover independiente del segmento de ruta. Esto impedía
actualizar de forma fiable el cursor al entrar en el botón de actualizar y
no proporcionaba una superficie hover/pressed coherente con el resto de
controles.

Ahora el control:
- Mantiene FHotRefresh separado de FHotIndex.
- Cambia el cursor a mano al entrar en el botón de actualización, incluso
  cuando no cambia el segmento bajo el puntero.
- Dibuja Palette.Hover al pasar el ratón por la zona de actualización.
- Dibuja Palette.Selection mientras se mantiene pulsado el botón izquierdo.
- Limpia ambos estados hover al abandonar el control y restaura el cursor.
- Conserva el callback OnRefreshClick y solo lo ejecuta si la liberación
  ocurre dentro de la zona que se pulsó.

Los controles TFluentSpeedButton, TFluentThemeButton y TFluentSearchBox
mantienen sus estados hover/pressed/foco mediante sus propios eventos y
usan la paleta compartida. Las pestañas no definen un estado hover individual
en la maqueta; por tanto, no se añadió uno que alterase la referencia.
Los estados de selección y foco de filas siguen gestionados por el renderer
de filas, conservando la selección de archivos y el cursor activo/inactivo.
### Auditoría de navegación por teclado y foco

Se revisaron los controles Fluent personalizados y la integración con la
ventana principal. La auditoría distingue entre controles que sustituyen
comportamiento existente y controles que solo dibujan una superficie.

Resultados confirmados:
- `TFluentSearchBox` mantiene el foco real en su `TEdit` interno. Enter
  ejecuta `OnSearch` cuando hay texto y Escape limpia el campo. El borde
  Accent refleja el foco del editor.
- `TFluentTabStrip` es una capa de presentación. La selección y gestión de
  páginas siguen perteneciendo a `TFileViewNotebook`; no se debe duplicar
  el modelo de páginas ni interceptar sus atajos desde el strip.
- Los botones F3-F8 conservan las acciones y atajos de la ventana principal.
  Sus etiquetas visuales son `TLabel` y no constituyen controles de foco
  independientes.
- `TFluentThemeButton` tiene `TabStop=False`. El cambio de tema también
  dispone de la acción de menú existente, por lo que el botón gráfico no
  sustituye esa vía de acceso.
- `TFluentSpeedButton` deriva de `TSpeedButton`, que no participa en el
  recorrido de tabulación. Las acciones originales y los atajos F3-F8
  permanecen en la ventana principal.

Implementación de navegación por teclado:
- `TFluentBreadcrumb` participa ahora en la tabulación (`TabStop=True`) solo
  cuando está visible y habilitado; el modo clásico conserva el control de
  ruta anterior y el breadcrumb permanece oculto.
- Al recibir foco, el control establece el primer segmento como elemento
  activo y dibuja un indicador Accent independiente del hover.
- Flecha izquierda/derecha recorre los segmentos y el botón de actualización;
  Inicio selecciona el primer segmento y Fin selecciona actualización.
- Enter y Espacio activan el segmento enfocado mediante `OnSegmentClick` o
  ejecutan `OnRefreshClick` cuando el foco está en actualización.
- La actualización es el último elemento de la secuencia: no se asignó F5 ni
  otra tecla global a esa acción.
- Al salir del control se limpia el índice de foco. No se intercepta Tab,
  Escape ni los atajos de archivo de `TfrmMain`; el manejo global sigue
  perteneciendo al formulario y a los controles que reciben el foco.

La navegación real sigue delegada a `TFileViewHeader`, que devuelve el foco a
la vista de archivos al activar una ruta. La auditoría es estática; no se
ejecutaron compilación, CI ni pruebas visuales.

Auditoría de teclado de pestañas Fluent:
- La banda de pestañas ahora recibe foco cuando está visible y participa en la tabulación.
- Flechas izquierda/derecha recorren pestañas y el control de nueva pestaña; Inicio y Fin llevan al principio y al botón de nueva pestaña.
- Enter/Espacio activan la pestaña enfocada o crean una nueva mediante los métodos existentes del notebook.
- El foco se representa con un contorno Accent, independiente del estado de pestaña activa.
- La activación se delega a TFileViewNotebook; no se cambia la gestión de páginas ni los atajos globales.
- Auditoría estática: no se ejecutaron compilación, CI ni pruebas visuales.


Ajuste de superficies de la barra F3–F8:
- El estado normal y deshabilitado de los botones usa el color de superficie del panel, no el fondo exterior de la ventana.
- Se conserva el borde semántico, el hover, la selección al pulsar y la jerarquía de texto; esto reproduce el fondo transparente de la maqueta sobre la superficie real del pie del panel.


Integración y foco del sistema de pestañas:
- Se eliminaron declaraciones duplicadas de los callbacks de activación y creación de pestañas en `TFileViewNotebook`; las implementaciones y asignaciones de eventos se mantienen únicas.
- Al desplazar la tira de pestañas con sus controles de desbordamiento, el índice de foco por teclado se sincroniza con el primer elemento visible para que el indicador no quede fuera del área presentada.
- El redimensionamiento de la barra F3–F8 continúa conectado al evento `OnResize` de su contenedor y recalcula las posiciones de los botones. Las etiquetas F3–F8 se dibujan dentro de cada botón.

Auditoría de activación de teclas de función Fluent:
- Las etiquetas F3–F8 ya no son controles independientes: se dibujan en `TFluentSpeedButton` y la interacción se recibe directamente en el botón.
- F3–F7 conservan sus acciones originales. F8 conserva su `OnClick` hacia `btnF8Click`, incluida la lógica de borrado y la distinción de Shift para el comportamiento de papelera.
- La corrección es estática; no se ejecutaron compilación, CI ni pruebas de interacción.

Auditoría de estados interactivos Fluent (hover, pressed, disabled y foco):
- `TFluentTabStrip` ahora representa hover y pressed en pestañas inactivas, botón de añadir y controles de desbordamiento; actualiza el cursor y limpia los estados transitorios al salir del control. La pestaña activa conserva su superficie de selección y acento.
- El indicador F3–F8 se dibuja dentro de cada `TFluentSpeedButton` y consulta el `Enabled` actual del propio botón durante cada repintado: usa Accent cuando está habilitado y SecondaryText cuando está deshabilitado. Al no existir controles de etiqueta separados, no hay estado duplicado que pueda quedar desincronizado tras un cambio dinámico de `TAction.Enabled`.
- El icono de actualización del breadcrumb deja de usar el acento cuando el panel no está activo o el control está deshabilitado.
- El selector de tema admite foco por teclado, activación con Enter/Espacio y contorno de foco Accent. Los controles de búsqueda, breadcrumb y pestañas mantienen sus mecanismos de foco existentes.
- F3–F8 siguen siendo `TSpeedButton`: no reciben foco de tabulación deliberadamente; sus acciones se mantienen accesibles mediante los atajos de teclado originales.
- No se ejecutaron compilación, CI ni pruebas visuales. La comprobación de runtime y la actualización de estados de acciones durante cambios asíncronos siguen pendientes de validación local.
