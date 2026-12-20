# Rediseño "Fluent suave" de Double Commander — instrucciones para GitHub Copilot

> Cómo usar este archivo: guárdalo en la raíz del repositorio como `.github/copilot-instructions.md`
> (o ábrelo en el editor y pide a Copilot Chat "implementa la Fase 1 de este documento").
> Trabaja siempre **una fase y una tarea a la vez**.
>
> **Referencia visual en HTML:** copia `maqueta/double-commander-fluent.html` al repositorio en
> `docs/maqueta/double-commander-fluent.html`. Es una página autónoma (HTML + CSS, sin dependencias)
> con los dos temas y el botón de tema funcionando. Ábrela en el navegador para ver el objetivo.

---

## 0. Prompt para pegar en Copilot Chat

```
Eres un desarrollador senior de Free Pascal / Lazarus (LCL). Este repositorio es Double Commander,
un gestor de archivos de doble panel. Tu objetivo es implementar un rediseño visual estilo
Windows 11 (Fluent suave) descrito en COPILOT-rediseno-double-commander.md, SIN romper
la funcionalidad existente.

Referencia visual: docs/maqueta/double-commander-fluent.html. Léela antes de empezar: cada
variable CSS (--ac, --panel, --row...) es un token de color con valor claro y oscuro, y cada clase
(.pn, .row, .tab, .path, .fk...) corresponde a un componente de la aplicación (ver el comentario
inicial del archivo). Las medidas del CSS son las que hay que reproducir en Pascal.

Reglas:
1. Antes de editar, busca en el repositorio las unidades que dibujan cada componente
   (no asumas nombres de archivo: confírmalos con búsqueda) y dime cuáles son.
2. Haz cambios pequeños y compilables. Una tarea por vez, con un resumen del diff.
3. Todo cambio visual nuevo debe poder activarse/desactivarse con una opción
   ("Estilo Fluent") para no cambiar el aspecto por defecto de quien no lo quiera.
4. Los colores salen del sistema de colores existente (perfiles Light y Dark en colors.json)
   cuando exista un ajuste equivalente; no dejes colores fijos en el código si ya hay opción.
5. Respeta DPI alto: todas las medidas en px de este documento se multiplican por el
   factor de escala (Scale/PPI) del formulario.
6. Compatibilidad: no uses APIs que rompan Linux/macOS; lo específico de Windows va
   detrás de {$IFDEF MSWINDOWS}.
7. No añadas dependencias externas.
Empieza por la Fase 1, tarea 1.1.
```

---

## 1. Contexto

- Aplicación: **Double Commander** (Free Pascal, Lazarus/LCL), ventana principal con dos paneles de archivos.
- Meta: interfaz moderna, limpia, parecida al Explorador de Windows 11, con tema **claro y oscuro**.
- Estilo: **Fluent suave** — esquinas redondeadas, colores planos suaves, mucho aire, nada infantil ni "de dibujo".
- Maqueta aprobada por el usuario, **en HTML**: `docs/maqueta/double-commander-fluent.html`
  (copia del archivo `maqueta/double-commander-fluent.html`). Ventana de 1280×720 con tema claro y oscuro
  y botón de tema funcional. Es la **fuente de verdad visual**: si este documento y la maqueta difieren, manda la maqueta.
- Enlace de la maqueta en línea (solo lectura): https://claude.ai/artifact/GCSKyF11dFR2udKs4zKjns
- Pack de iconos ya creado: carpeta `FluentSuave` (tema compatible con `pixmaps/dctheme`).

### Decisiones del usuario (no cambiar)
- **Sin barra lateral de favoritos** (resta demasiado espacio).
- Botones **F3–F8 pequeños**, de **un solo color** (neutro), con un **icono pequeño** cada uno; solo la etiqueta "F3", "F4"… va en color de acento.
- Barra de título con un **botón de cambio de tema** claro/oscuro **antes del botón de minimizar** (luna en claro, sol en oscuro).
- Idioma de la interfaz del usuario: español.

---

## 2. Qué se resuelve con configuración y qué requiere código

| Elemento | Cómo |
|---|---|
| Paleta de colores | Perfiles **Light** y **Dark** de `colors.json` (el programa elige el perfil según el tema actual) |
| Iconos | Tema `FluentSuave` en `pixmaps/` (Opciones > Iconos > Tema de iconos) |
| Fuente, altura de filas, tamaño de iconos y barra de herramientas | Opciones existentes |
| Modo oscuro de la ventana | Ya soportado en Windows 10 (1809) y posteriores |
| Tarjetas redondeadas con sombra, pestañas con acento, ruta en segmentos, filas con esquinas redondeadas y barra de acento, etiquetas de color, buscador en píldora, fondo con degradado, botón de tema | **Código** (Fases 2 a 4) |

---

## 3. Paleta (tokens)

| Token | Claro | Oscuro |
|---|---|---|
| `bg1` (fondo, inicio del degradado) | `#EEF1F6` | `#1B1D24` |
| `bg2` (fondo, fin del degradado) | `#F6F2F8` | `#241F2B` |
| `panel` | `#FFFFFF` | `#2A2D36` |
| `header` (pestañas, cabecera de columnas, pie del panel) | `#F7F8FA` | `#30333D` |
| `field` (campos, botones, filas alternas) | `#F7F8FA` | `#323640` |
| `border` | `#DDE1E8` | `#3D414D` |
| `text` | `#1A1A1A` | `#F2F2F2` |
| `text2` (secundario) | `#575C66` | `#B9BDC8` |
| `accent` | `#0067C0` | `#60CDFF` |
| `row-selected` | `#E1EDFA` | `#2A4058` |
| `row-focus` | `#CBE0F5` | `#35516B` |
| `hover` | `#EDF0F5` | `#363A46` |
| `track` (fondo de barras de uso) | `#C9CED8` | `#454A57` |
| `tag-red` (texto / fondo) | `#B42318` / `#FDE7E7` | `#FFB4AB` / `#5A2A2A` |
| `tag-blue` (texto / fondo) | `#0B5CAD` / `#DDEBFA` | `#9ED4FF` / `#1F3F5C` |

Colores de iconos de la barra de herramientas (la acción de copiar usa el color de acento de cada tema; el resto es igual en ambos): azul `#0067C0`, morado `#7C5CE0`, ámbar `#E9A92E`, rojo `#E5484D`, verde `#1D8F4E`, gris `#8A93A5`.
Contraste mínimo: texto 4.5:1 (WCAG AA).

---

## 4. Tipografía y medidas (px a 100 % de escala)

- Fuente: **Segoe UI Variable** (alternativa Segoe UI, luego fuente del sistema). Tamaño base **13**, secundarios (cabeceras, pie, barra de estado, botones F) **12**.

| Componente | Medida |
|---|---|
| Ventana | esquinas 10, margen interior de la zona de paneles 12, separación entre paneles 12 |
| Barra de título | alto 36; botón de tema 30×26 (radio 6) antes de minimizar |
| Menú | alto 30; ítems con padding 6×10 y radio 6 |
| Barra de herramientas | alto 48; botones 36×36 (radio 8); iconos 16; separadores de 1×22 con margen 8; buscador 260×32 radio 16 a la derecha |
| Panel (tarjeta) | radio 10; borde 1; sombra suave `0 2 10 rgba(20,30,60,.10)` (claro) / `0 2 12 rgba(0,0,0,.35)` (oscuro); el panel activo usa borde `accent` |
| Pestañas | alto 34; pestaña con radio superior 8, padding 7×14; la activa con línea de acento de 2 arriba; botón "+" |
| Ruta (breadcrumb) | alto 32, margen 8×10, radio 8, borde 1; segmentos separados por chevron de 12; botón "actualizar" a la derecha en `accent` |
| Cabecera de columnas | alto 28; texto 12 en `text2`; columna ordenada en `accent` semibold con flecha |
| Filas | alto 35; radio 6; margen lateral 6, padding 8; iconos de archivo 20; filas alternas con `field` |
| Columnas | Nombre flexible · Ext 60 · Tamaño 84 (derecha) · Fecha 136 |
| Fila seleccionada | fondo `row-selected` + casilla marcada de 16 en `accent` |
| Fila con foco | fondo `row-focus` + barra de acento de 3 a la izquierda |
| Etiquetas en fila | píldora, texto 11, padding 2×8, radio 10 (colores `tag-*`) |
| Pie del panel | alto 26; texto 12 `text2`; selección a la izquierda, recuento a la derecha |
| Línea de comandos | zona de 44; campo 32, radio 8, borde 1 |
| Botones F3–F8 | barra de 42; botones **30 de alto**, ancho al contenido, padding 0×14, radio 6, borde 1 transparente en reposo, hover `hover`; icono 14 en `text2`; etiqueta "Fn" en `accent` semibold; centrados con separación 8 |
| Barra de estado | alto 28; texto 12 `text2`; borde superior 1 |

Iconos de los botones F: F3 ojo, F4 lápiz, F5 copiar, F6 mover (flecha), F7 carpeta con "+", F8 papelera (todos de trazo 1.5, un solo color neutro).

---

## 5. Plan de trabajo por fases

### Fase 1 — Sin tocar la lógica (configuración y recursos)
- **1.1** Crear los perfiles de color **Light** y **Dark** con la paleta de la sección 3 mapeada a los ajustes existentes (paneles, cursor, selección, texto, marcados, fondo alternativo).
  *Aceptación:* al cambiar entre tema claro y oscuro del sistema, los colores cambian sin reiniciar el código y cumplen el contraste.
- **1.2** Incluir el tema de iconos `FluentSuave` (carpeta `pixmaps/FluentSuave`) en la distribución y dejarlo seleccionable en Opciones > Iconos.
- **1.3** Valores por defecto recomendados para el estilo: fuente Segoe UI Variable 13, filas de 35, iconos de archivo 20, iconos de barra 16, barra de herramientas 36–40.

### Fase 2 — Dibujo de la lista de archivos (el cambio más visible)
Localizar la vista de columnas y su dibujo de celdas (buscar en el repositorio las unidades de la vista de columnas y su cuadrícula; no asumir nombres).
- **2.1** Filas con esquinas redondeadas (radio 6) y margen lateral 6.
- **2.2** Fila seleccionada con `row-selected` y casilla marcada; fila con foco con `row-focus` y barra de acento de 3 a la izquierda.
- **2.3** Filas alternas con `field`.
- **2.4** Cabecera de columnas con indicador de orden en `accent`.
  *Aceptación:* el rendimiento de desplazamiento no empeora de forma apreciable con 50 000 archivos; la selección múltiple y el cursor se distinguen claramente en ambos temas.

### Fase 3 — Estructura de la ventana
- **3.1** Paneles como tarjetas: borde 1, radio 10, sombra suave; panel activo con borde de `accent`.
- **3.2** Pestañas con línea de acento en la activa y botón "+".
- **3.3** Ruta en segmentos clicables con chevrons y botón de actualizar (conservar la edición de ruta al hacer clic en el área vacía).
- **3.4** Pie de panel con selección y recuento.
- **3.5** Barra de herramientas: iconos de 16, botones de 36, separadores, buscador en píldora (reutilizar el filtro rápido existente).
- **3.6** Botones F3–F8 según la sección 4 (30 de alto, icono + etiqueta, un solo color).
- **3.7** Fondo de ventana con degradado `bg1 → bg2`.
  *Aceptación:* todo respeta el escalado DPI y no hay recortes con la ventana en 1024×600.

### Fase 4 — Barra de título y botón de tema
- **4.1** Botón de tema (luna/sol) antes del botón de minimizar. Si la barra de título es la del sistema, ofrecer el botón en la fila del menú, alineado a la derecha, y documentar la limitación.
- **4.2** Al pulsarlo, cambiar el tema de la aplicación (claro/oscuro), recargar el perfil de colores correspondiente y guardar la preferencia.
- **4.3** Opción en Opciones: tema "Sistema / Claro / Oscuro".
  *Aceptación:* el cambio es inmediato, persiste al reiniciar y el icono refleja el tema activo.

### Fase 5 — Calidad
- Probar en Windows 10/11 con 100 %, 125 % y 150 % de escala, y comprobar que Linux/macOS siguen compilando.
- Revisar contraste en ambos temas.
- Añadir las cadenas nuevas a los archivos de traducción (español incluido).
- Documentar en un `README` corto cómo activar "Estilo Fluent".

---

## 6. Cómo compilar y probar
- Compilar con **Lazarus / lazbuild** siguiendo los scripts de compilación que ya trae el repositorio (busca los scripts de build en la raíz y la documentación de compilación).
- Después de cada tarea: compilar, abrir el programa y comparar con la maqueta, en claro y en oscuro.

## 7. Criterios de "hecho"
1. Con "Estilo Fluent" activado, la ventana se parece a la maqueta en ambos temas.
2. Con "Estilo Fluent" desactivado, el aspecto original no cambia.
3. No hay regresiones en navegación, selección, arrastrar y soltar, pestañas ni atajos de teclado.
4. Compila sin avisos nuevos en las plataformas soportadas.

## 8. Cómo leer la maqueta HTML
- Abre `docs/maqueta/double-commander-fluent.html` en el navegador y pulsa el botón de luna/sol de la barra de título para ver ambos temas.
- Los comentarios del inicio del archivo listan las variables de color (claro y oscuro) y qué clase corresponde a cada componente.
- Para cada tarea, localiza primero la clase equivalente en el CSS y copia sus medidas (alto, radio, padding, gap) a la unidad Pascal correspondiente.
- No copies el HTML al código de la aplicación: es solo referencia visual.
