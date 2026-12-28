# Arquitectura de tikz-idef0

Guía para el mantenedor: cómo está organizado el código, por dónde pasa una caja y una flecha,
qué se guarda y dónde buscar cuando llega un reporte de error. **No va a CTAN** (está en `docs/`).
Los nombres de secciones son los del manual de código (`tikz-idef0-code.pdf`); los números de
línea cambian, así que se buscan por nombre de sección o de macro.

## 1. Archivos

| Archivo | Qué es |
|---|---|
| `tikz-idef0.dtx` | Todo: manual de usuarios (parte `^^A`/`%` antes de `\section{tikz-idef0 implementation}`), implementación (`macrocode`) y driver del manual. |
| `tikz-idef0.ins` | Genera `tikz-idef0.sty`. |
| `tikz-idef0-code.tex` | Lee el `.dtx` en modo `full`: manual con la implementación e índice. El driver del `.dtx` usa `onlydoc`. |
| `build.lua` | l3build: motores, zip de CTAN, `tag` (versión y fecha en el `.dtx` y el README), `checkinit_hook` (comprobación del tutorial). |
| `config-memoize.lua` | Segunda configuración de pruebas: `testfiles-memoize/`, 8 compilaciones; XeLaTeX como motor `xepdf`, para que genere el PDF. |
| `testfiles/` | Pruebas `.lvt`/`.tlg`; `testfiles/support/idefz-test.tex` tiene las órdenes comunes (`\IGNORE`, `\FAMILY`…). |
| `examples/` | Galerías de desarrollo (no van a CTAN). |
| `bench/` | Herramientas: `bench.lua`, `identity.lua`, `inventory.lua`, `tutorial.lua`, `texlive.sh` (pruebas en la imagen del CI), `overleaf/`. |
| `docs/norma.md` | Las reglas R001–R157 con palabras propias; su columna "Paquete" debe coincidir con la tabla del manual (`inventory.lua -c`). |

## 2. Organización de la implementación

En el orden del `.dtx`:

1. **Identification, Dependencies, Package options**: `\ProvidesExplPackage`, TikZ y librerías, opciones
   `strict` y `externalize`.
2. **Messages**: todos los `\msg_new:nnn {tikz-idef0}`. `inventory.lua` los lee de aquí.
3. **Reporting a broken rule**: `\__idefz_report:nnnnnnn {clase}{reglas}{mensaje}…`. Toda regla pasa
   por aquí: decide aviso o error (`strict` solo convierte la clase `O`), aplica `ignore rules` y
   `validate=false`, guarda el aviso para memoize. Clases: `O` (obligatoria), `E` (recomendada o de
   estilo: siempre aviso), `K` (el paquete ignora una llave por una regla; no se puede apagar).
4. **Variables, Reading the keys of a box, Geometry of the box, The shape**: la forma PGF `idef0 box`
   (anchors `I1`…`M9`, `call`, anclas `… free`), fracciones de cada lado, número de caja.
5. **Diagrams**: llave `at` de los anchors (R038), cajas en un diagrama (tamaño uniforme, escalera),
   números de diagrama y de nodo, A-0, y todas las **comprobaciones** de cajas, flechas, padre ↔
   hijo y léxicas.
6. **The diagram sheet**: marco, campos, CONTEXT, tamaños, `new page`, colocación de la escalera en el
   campo de mensaje.
7. **Arrows**: registro de cajas del dibujo, ramificaciones y uniones, rutas, lectura del trazo
   (flechas a mano), etiquetas, códigos, túneles, notas, cruces y choques.
8. **Commands**: `\idefbox`, `\idefarrow`, notas y marcas. Son una capa: escriben el `\node`,
   `\coordinate` o `\draw` que escribiría el usuario con los estilos, así que las reglas se
   comprueban en un solo lugar.
9. **Keys and styles**: llaves `/idef0/…` y estilos `idef0 …`. Una llave global nueva va también en
   `\c__idefz_options_clist` y en una línea `\KEY` de `testfiles/memoize-options.lvt`.
10. **Externalization**: memoize (`\idefzreplay`) y la librería `external`.
11. **Environments**: `idef0sheet` e `idef0diagram`.

## 3. Flujo de una caja

1. `\idefbox[llaves]{nombre}{texto}` (Commands) comprueba que el nombre no esté reservado
   (`\__idefz_reserved:nn`: I, C, O, M solas o con número) y escribe
   `\node [idef0 box={…}] (nombre) {texto};`.
2. `idef0 box` lee las llaves de la caja (Reading the keys of a box): número, cuántas flechas por lado,
   `at`, llamada, detalle.
3. Dentro de un diagrama (Boxes in a diagram), la caja toma el tamaño uniforme y, si va en la
   escalera, su lugar; ambos valores salen del `.aux` de la compilación anterior.
4. La forma (`The shape`) dibuja el borde, el número y la flecha de llamada, y declara los anchors.
5. Al dibujarse, la caja se registra (`\__idefz_register_box:`, Boxes known in a picture) en
   `\g__idefz_boxes_prop`: así una ruta sabe, por las coordenadas, a qué caja y lado llega.
6. Al cerrar el diagrama, `\__idefz_diagram_end:` ordena las cajas libres, escribe las cajas en el
   `.aux` (CONTEXT de los hijos), cierra las notas y llama a las comprobaciones.

## 4. Flujo de una flecha

1. `\idefarrow[llaves]{orígenes}{destinos}{etiqueta}` (`\__idefz_cmd_arrow:nnnn`) lee cada extremo
   (`\__idefz_ends_read:nnN`): ancla de caja (`mix.I1`), frontera (`I`, `I1`), o nombre de
   ramificación, unión o coordenada. Varios destinos hacen una ramificación; varios orígenes, una unión.
   Los errores de extremos se dan aquí y la flecha no se dibuja.
2. Escribe `\draw [idef0 arrow={…}] … to … ;` (y el `\coordinate [idef0 fork/join]` si hace falta).
3. Cada `to` construye la ruta (Routes, `\__idefz_route_build:`): reconoce caja y lado de sus extremos,
   elige el tipo (recta, `z`, `bend`, `over`, `under`, lazos, `detour`…) y aplica `x`, `y`,
   `loop clearance`. Las esquinas se redondean con `rounded corners`; el radio se reduce si un tramo
   es corto.
4. Terminado el trazo, se lee la lista de trazos de pgf (`\__idefz_path_read:TF`; si no tiene la forma
   esperada, se usa la decoración y sale la nota `arrow-path-fallback`): tramos diagonales (R020),
   curvas que no son codos (R021), tramos registrados para cruces (R152) y choques (R041, R150).
   El aviso sale en `\__idefz_path_finish:`.
5. Etiqueta, código ICOM, túnel y marca de nota se colocan (Labels, ICOM codes and tunnels; Notes).
6. Al cerrar el diagrama, `\__idefz_check_arrows:` vuelve a ver todas las flechas: a qué está unido cada
   extremo, las *redes* (flechas unidas por ramificaciones y uniones cuentan como una), qué cajas
   conectan y las reglas (R025, R030, R031, R046/R066, R063, R065, R067…).

## 5. Lo que se guarda

**En el `.aux`** (se lee en la compilación siguiente; si cambia, aviso "Rerun"):

| Entrada | Para qué |
|---|---|
| `\idefz@diagram{id}{…}` | Tamaño uniforme, tamaño de la escalera, número de cajas en ella, orden de las cajas libres. `id` = referencia de página (número + modelo + tipo de página). |
| `\idefz@node{ref}{número}{caja}{nodo}` | `\idefnoderef` antes del dibujo. |
| `\idefz@boxes{ref}{…}` | Cajas de un diagrama: CONTEXT y título de sus hijos (R144, R146). |
| `\idefz@extent`, `\idefz@settle` | Espacio alrededor de la escalera en una hoja y la cuenta de reruns (máximo 3, `\c__idefz_settle_max_int`). |
| `\idefz@family` | Registro padre ↔ hijo; solo se usa con `\includeonly`. |

**En memoria hasta `\AtEndDocument`**: `\g__idefz_family_prop`, que compara padres e hijos de esta
misma compilación (`\__idefz_family_check:`; R016, R069, R071/R144, R083).

**Con memoize**: cada diagrama se guarda con sus datos en `\idefzreplay{tipo}{datos}` dentro de la
caché, también sus avisos de reglas (que se repiten con la línea actual). La clave incluye versión,
motor, valores de las opciones globales (`\idefzoptions`), estilos `idef0 …` y `every …`, fuente,
color, archivo, tamaños guardados y caja padre. Solo se guarda un dibujo final (que no pediría otro
paso de escalera). Con `external`, los diagramas siempre se dibujan y se saltan en los procesos
secundarios.

## 6. Dónde buscar ante un reporte

| Síntoma | Sección del manual de código |
|---|---|
| Error o aviso con texto raro | Messages; quién lo da: buscar su nombre en el `.dtx` |
| Un aviso que debería ser error con `strict`, o al revés | Reporting a broken rule |
| Anchor mal colocado, `at` | Moving an anchor along its side; Geometry of the box |
| Cajas de distinto tamaño, escalera rara, "Rerun" que no para | Boxes in a diagram; The diagram sheet (settle) |
| Número de nodo o `\idefnoderef` que da **??** | Diagram numbers, node numbers and the context diagram |
| Ruta que va por donde no debe, radio extraño | Routes |
| Aviso de diagonal o de curva en una flecha correcta | Checking arrows drawn by hand |
| Etiqueta o código mal colocado, túnel | Labels, ICOM codes and tunnels |
| Aviso de cruce o de choque de más o de menos | Crossings and collisions |
| R025, R030, R031, R063, R065, R066 | Checking the arrows of a diagram |
| R016, R069, R070, R083, R084 entre diagramas | Checking a parent box and its child diagram |
| Error de un extremo en `\idefarrow` | Commands |
| Distinto con memoize o external | Externalization |
| Una versión nueva de pgf rompe la lectura del trazo | Routes (`\__idefz_path_read:TF`) y la nota `arrow-path-fallback` |

Antes de corregir: reproducir con un `.lvt` mínimo. Todo error que se corrige lleva su prueba de
regresión (CLAUDE.md, regla 5).

## 7. Cómo se prueba

- **`l3build check`**: primero `bench/tutorial.lua` (los avisos citados en el tutorial deben ser los
  reales) y luego todas las pruebas en pdfTeX, LuaTeX y XeTeX. Una sola: `l3build check -e pdftex
  nombre`; guardar un resultado nuevo: `l3build save nombre` (revisar el `.tlg` antes). Los `.tlg`
  por motor (`.luatex.tlg`, `.xetex.tlg`) existen solo cuando las fuentes cambian medidas.
- **`l3build check -c config-memoize`**: las pruebas de memoize (8 compilaciones cada una), en pdfTeX,
  LuaTeX y XeTeX. l3build da `-no-pdf` a todo motor cuyo nombre lleva "xetex", y memoize necesita el
  PDF: XeLaTeX corre como el motor `xepdf` (`specialformats`), con sus resultados en `.xepdf.tlg`.
- **`l3build doc`**: los dos manuales. El de usuarios debe salir sin overfull ni avisos.
- **Galerías** (`examples/*.tex`): compilan con la validación activa y sin avisos; se revisan a ojo
  tras cada cambio de dibujo.
- **`texlua bench/identity.lua`**: compila las galerías con y sin memoize hasta estabilizarse y
  compara páginas (600 ppp), mensajes y `.aux`. Antes de cada versión. `-e lualatex`, `-e xelatex`;
  `-x` compara con la librería external en su modo normal (con `-shell-escape`, solo en esta
  herramienta). Otros documentos como argumentos, p. ej. `examples/beamer-slides.tex` y
  `examples/standalone-pages.tex` (con `-x` se salta, porque external no funciona con la opción `tikz`
  de standalone). Hay una diferencia esperada: la página 9 de la galería de reglas (sección 18, dos
  dibujos sueltos que imprimen sus avisos). Con memoize sus avisos dicen "near line" en vez de "on line";
  con `-x`, además, external hace el dibujo de la macro `\CROSSING`, porque el paquete no ve sus cajas. Se
  acepta si es la única página distinta y, con `-x`, la única figura que hace external; en las demás
  galerías external no debe hacer ninguna figura. Se corre en la imagen del CI: la imagen no trae `pdftoppm`, así que se instala antes
  (`apt-get install poppler-utils`, sin `--userns=keep-id`).
- **`texlua bench/bench.lua -r <versión anterior>`**: velocidad respecto a TikZ normal (hoja típica,
  60 flechas, 30 hojas). Opciones: `-q` sin las 30 hojas, `-e lualatex`, `-o` genera
  `build/overleaf.zip`. Se comparan proporciones, no segundos.
- **`texlua bench/inventory.lua -c`**: todo nombre público documentado y en una tabla de llaves; la
  referencia de llaves en orden; la tabla de reglas con los mismos IDs, clase y letras del paquete
  que `docs/norma.md`; todo mensaje que no es de regla en "Other messages". Con `-k` imprime las filas
  de la referencia de llaves.
- **`texlua bench/tutorial.lua`**: la comprobación del tutorial, sola.

**Misma TeX Live que el CI.** Los `.tlg` se guardan con la TeX Live de la imagen
`texlive/texlive:latest` (hoy, 2026), la misma del CI, aunque la instalación local sea otra.
`bench/texlive.sh` corre cualquier orden en esa imagen con Podman, con el repositorio montado en
`/work`:

```
podman pull docker.io/texlive/texlive:latest   # al empezar y cuando cambie la imagen
bench/texlive.sh l3build check -q
bench/texlive.sh l3build check -q -c config-memoize
bench/texlive.sh l3build save -e luatex compat-babel
bench/texlive.sh                               # una terminal en el contenedor
```

Los archivos quedan con el usuario propio (`--userns=keep-id`); las cachés de fuentes de LuaLaTeX se
guardan en el volumen `tikz-idef0-texlive-home`. `IMAGE=...` elige otra imagen (p. ej. una TeX Live
anterior, para la 8d). Una lista de órdenes se le pasa por la entrada (`bench/texlive.sh sh -s <
guion.sh`). Para guardar un resultado nuevo, borrar antes `build/test`: el `.aux` de una corrida
anterior puede cambiar la escalera. `l3build save -e luatex` escribe el `.luatex.tlg` aunque sea igual
al `.tlg`: se borra si `cmp` no encuentra diferencias (solo se guardan los que difieren).

**Las pruebas solo registran lo del paquete.** Los mensajes de otros paquetes y del motor cambian
entre versiones de TeX Live, así que se dejan fuera del registro:

- `\OMIT ... \TIMO` alrededor de lo que los produce (p. ej. `\selectlanguage` de babel);
- lo que se carga la primera vez que se usa, antes de `\START` (p. ej. `\sbox0{$x$}` carga las
  fuentes matemáticas);
- si el mensaje ajeno sale en el mismo trozo que lo que se comprueba, se evita su causa (p. ej.
  `hyperref={draft}` en `beamer-overlays`, sin destinos repetidos por `\againframe`);
- `\nofiles` en las pruebas que no simulan el `.aux`: si no, el de un motor lo lee el siguiente.

## 8. Integración continua (Forgejo Actions)

`.forgejo/workflows/check.yml` corre en un contenedor `texlive/texlive:latest`:

- en cada push y pull request: `l3build check -c build` (solo la configuración principal; sin `-c`,
  l3build corre también la de memoize, que es el paso siguiente), `l3build check -c config-memoize` e
  `inventory.lua -c`. Un push que solo cambia archivos que ni el paquete ni estas comprobaciones leen
  (`CLAUDE.md`, `README.md`, `LICENSE`, `.gitignore`, `docs/architecture.md`, `examples/`, y
  `bench/bench.lua`, `identity.lua`, `texlive.sh` y `overleaf/`) no lanza el workflow (`paths-ignore`);
  `docs/norma.md` sí, porque lo lee `inventory.lua`;
- los lunes, o a mano (botón "Run workflow"): además `l3build doc` (el manual de usuarios sin overfull
  ni avisos) e `identity.lua` con pdfLaTeX y LuaLaTeX. XeLaTeX y `-x` quedan fuera por ahora: con
  XeLaTeX, memoize pierde la transparencia y coloca mal una figura abandonada (de memoize, no del
  paquete).

**Huella de la ejecución de los lunes.** Si no cambió nada de lo que se prueba, la ejecución programada
no corre `check` ni `slow`: el resultado sería el mismo. El trabajo `gate` calcula una huella con los
archivos que leen esos trabajos (todos menos los de `paths-ignore` que tampoco lee `slow`: `examples/` y
`bench/identity.lua` sí cuentan; las dos listas del workflow van juntas) y con la suma de
`tlpkg/texlive.tlpdb` de la imagen, que cambia con cualquier paquete de TeX Live. La compara con la del
archivo `fingerprint` de una carpeta del servidor del runner, montada como `/state`. El trabajo
`remember` guarda la huella nueva solo si `check` y `slow` pasaron los dos. Un push, un pull request o
una ejecución a mano corren siempre. Sin la carpeta (o sin su línea en `valid_volumes`), no se salta
nada. Para que la huella cambie cuando sale una TeX Live nueva, el servidor descarga la imagen de vez en
cuando (`docker pull`); el runner usa la copia que ya tiene.

Preparación en el servidor (una vez): la carpeta `/srv/forgejo-runner/state/tikz-idef0`, su ruta exacta
en `container.valid_volumes` del `config.yml` del runner, y una tarea mensual que haga
`docker pull texlive/texlive:latest` y después `docker image prune -f`.

No usa secretos. La imagen trae `git` pero no Node.js, así que no se usa la acción `checkout` (que
necesita Node.js): cada trabajo clona el repositorio con `git` y el token automático del trabajo
(`github.token`) y pasa al commit del evento. Tiempos máximos: 90 min (`check`) y 120 min (`slow`).
En el contenedor de un equipo de escritorio, `check -c build` tarda unos 14 min, las pruebas de
memoize unos 2 e `identity.lua` unos 2.5 min por motor; un runner puede tardar bastante más, y los
tiempos máximos lo tienen en cuenta.

**¿Sirve un runner que ya existe?** En el servidor:

1. Versión y configuración: `forgejo-runner --version`; las etiquetas están en el archivo `.runner`
   del directorio donde se registró (campo `labels`) y en la interfaz web: Configuración del sitio, de
   la organización o del repositorio → Actions → Runners.
2. El workflow pide `runs-on: docker`. Sirve si alguna etiqueta se llama `docker` y es de tipo
   contenedor, p. ej. `docker:docker://node:20-bookworm` (la imagen que sigue a `docker://` da igual,
   porque el trabajo declara la suya). Si las etiquetas tienen otro nombre, basta con cambiar
   `runs-on` en el workflow. Una etiqueta `:host` no sirve.
3. Motor de contenedores: `docker info` o `podman info` (con Podman, el socket
   `systemctl --user status podman.socket` o el del sistema, y `docker_host` en el `config.yml` del
   runner).
4. Espacio: la imagen de TeX Live completa ocupa unos 5 GB descomprimida, más ~1 GB por trabajo;
   `df -h /var/lib/docker` (o `~/.local/share/containers` con Podman sin root).
5. Alcance: si el runner es de otra organización o de otro repositorio, no ve este; tiene que ser
   del sitio, de la organización dueña del repositorio o del propio repositorio.
6. En el repositorio: Configuración → Unidades → Actions activado.

**Registrar uno nuevo** (si no hay o no sirve):

1. Instalar `forgejo-runner` (binario de code.forgejo.org) y Docker o Podman.
2. En la web: Configuración del repositorio (o de la organización) → Actions → Runners → "Crear
   nuevo runner": da un token de registro de un solo uso (no es un secreto del repositorio).
3. `forgejo-runner register --instance https://<forgejo> --token <token> --name tex
   --labels docker:docker://node:20-bookworm --no-interactive`
4. `forgejo-runner generate-config > config.yml`, ajustar `docker_host` si es Podman, y arrancarlo
   como servicio: `forgejo-runner daemon --config config.yml`.
5. La primera ejecución descarga la imagen de TeX Live (varios minutos); las siguientes, no.
