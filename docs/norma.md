# Reglas IDEF0 para tikz-idef0

Reglas extraídas de las normas y **redactadas con palabras propias**. No contiene texto ni
figuras copiadas. Para el texto exacto hay que consultar la norma citada.

- **Norma que manda**: IEEE Std 1320.1-1998 (citada como "IEEE §x.y").
- **Secundaria**: FIPS PUB 183, 1993 (citada como "FIPS §x.y"). Se usa donde la IEEE no dice
  nada (sobre todo la hoja de diagrama) o como apoyo.
- Las secciones de FIPS con letra (A–D) y el Anexo C de la IEEE son **informativos**.

## Identificadores de las reglas

- Los IDs se asignan **por bloques de diez por sección** (§2 → R010–R019, §3 → R020–R029…),
  para poder añadir reglas a una sección sin renumerar. Por eso hay 107 reglas aunque el
  último ID sea R157.
- Los números libres de cada bloque quedan **reservados** para esa sección. El bloque
  R120–R139 se reserva para los diagramas de contexto opcionales A-1…A-9 (v1.1).
- La §7 tiene 12 reglas y ocupa R060–R071; la §8 empieza en R080.
- Ningún ID está retirado por ahora.
- **Los IDs son estables**: nunca se renumeran ni se reutilizan. Si una regla se elimina, su
  fila se queda con la marca "retirada" y la fecha.

## Leyenda

**Clase**
- **O** — obligatoria: la norma lo exige ("shall").
- **R** — recomendada: la norma lo presenta como lo normal o lo aconsejado, sin exigirlo.
- **E** — estilo: viene de un anexo informativo o de la práctica habitual.

**Paquete** (qué hace tikz-idef0 hoy; las mismas letras que la tabla "Rules of the standard" del
manual, y `texlua bench/inventory.lua -c` comprueba que coincidan)
- **D** — se cumple por construcción: el paquete lo dibuja así.
- **W** — el paquete lo comprueba: aviso; con `strict`, error para las reglas de clase O.
- **X** — comprobación entre una caja padre y su diagrama hijo, al final del documento.
- **L** — comprobación léxica (`lexical checks`, desactivada por defecto): siempre aviso, nunca
  error, aunque `strict` esté activo.
- **M** — no se puede comprobar: solo se explica en el manual.
- **F** — prevista para una versión posterior.

Hasta la Fase 7 la columna usaba V, V× y Vo (hoy W, X y L) y era la propuesta de la Fase 0.

## 1. Modelo y páginas

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R001 | Un modelo tiene, como mínimo, el diagrama de contexto A-0 y el diagrama A0, al menos una página de texto por diagrama y un glosario (por diagrama o uno global). | IEEE §4, §2.1.60 | O | M |
| R002 | Cada diagrama ocupa su propia página de diagrama. | IEEE §8.1 | O | D |
| R003 | La información general del modelo se asocia al diagrama A-0. | IEEE §8 | O | M |
| R004 | Página de texto (letra T): resume el diagrama y destaca lo importante; no repite caja por caja lo que ya se ve. | IEEE §8.2 | O | F |
| R005 | Glosario (letra G): define cada etiqueta de flecha y el nombre de cada caja hoja; el término aparece escrito igual que en los diagramas. | IEEE §8.3 | O | F |
| R006 | Página FEO (letra F): contenido gráfico de apoyo que no tiene que cumplir la sintaxis IDEF0. | IEEE §8.4, §2.1.51 | O | D |
| R007 | Se pueden definir otros tipos de página, cada uno con su propia letra. | IEEE §8.5 | R | F |

## 2. Cajas

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R010 | La caja es un rectángulo de esquinas rectas. | IEEE §5.1; FIPS §3.2.1.3 | O | D |
| R011 | La caja se dibuja con línea continua. | FIPS §3.2.1.3 | O | D |
| R012 | El nombre de la caja queda entero dentro de ella; la caja es lo bastante grande para contenerlo. | IEEE §5.1; FIPS §3.2.1.3 | O | D |
| R013 | El nombre de la caja empieza con un verbo en voz activa y dice lo que la función logra. | IEEE §5.1, §5.3a, §6.1a | O | M |
| R014 | El número de caja va dentro de la caja, en la esquina inferior derecha. | IEEE §5.1, §2.1.20 | O | D, W |
| R015 | El número de caja es un solo dígito (0–9); el 0 se reserva para la caja de la función A0 en los diagramas A-0 y A-1. | IEEE §2.1.20, §10.1 | O | W |
| R016 | Si la caja está descompuesta, su número se enmarca con una esquina cerrada (referencia de detalle de la caja). | IEEE §5.1, §2.1.17 | O | D, X |
| R017 | Una caja hoja (no descompuesta) no lleva esa esquina. | IEEE §7.8, §2.1.69 | O | D |
| R018 | Una caja con flecha de llamada no lleva referencia de detalle. | IEEE §5.5 | O | W |
| R019 | La DRE es una ayuda opcional durante el desarrollo; un modelo terminado y correcto puede prescindir de ella. | IEEE §5.1 (nota 1); FIPS §3.3.3 regla 6 | R | D |

## 3. Flechas: dibujo

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R020 | Las flechas se componen de tramos horizontales y verticales; nunca diagonales. | IEEE §5.2; FIPS §3.2.1.3, §3.3.3 regla 7 | O | D, W |
| R021 | Cada cambio de dirección se dibuja con un arco de 90°. | IEEE §5.2; FIPS §3.2.1.3 | O | D, W |
| R022 | Las flechas se dibujan con línea continua. | FIPS §3.2.1.3 | O | D |
| R023 | El extremo de la flecha toca el borde de la caja sin entrar en ella. | FIPS §3.2.1.3 | O | D |
| R024 | Las flechas se unen a los lados de la caja, nunca a las esquinas. | FIPS §3.2.1.3 | O | D |
| R025 | Flechas y cajas nunca comparten espacio: si una flecha pasa junto a una caja a la que no se une, la esquiva. | IEEE §9.1 | O | W |
| R026 | Las ramificaciones, las uniones y los codos también llevan esquinas curvas. | FIPS §B.2.4.3 | E | D |
| R027 | Una flecha puede ramificarse (branch/fork) o unirse (join); en el punto de unión confluyen tres o más tramos. | IEEE §5.2, §6.2 | O | D, W |
| R028 | Toda flecha termina en una punta de flecha en su extremo de destino. | IEEE §5.2, §2.1.8 | O | D |

## 4. Flechas: unión a la caja (ICOM)

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R030 | Solo hay cinco formas de unir una flecha a una caja: por la punta a la izquierda (input), arriba (control) o abajo (mechanism); por la cola a la derecha (output) o abajo (call). | IEEE §5.4, §6.1d | O | D, W |
| R031 | Toda caja tiene al menos un control y al menos un output. | IEEE §5.4, §6.1b; FIPS §3.3.3 regla 8 | O | W |
| R032 | Una caja puede tener cero o más inputs y cero o más mechanisms. | IEEE §5.4 | O | D |
| R033 | Una caja tiene como máximo una flecha de llamada. Con el paquete no se puede romper: solo existe una llave `call` por caja. Una flecha dibujada a mano con TikZ queda fuera de toda validación (ver nota al final de la §4). | IEEE §5.4, §5.5 | O | D |
| R034 | La flecha de llamada es recta, de un solo tramo, sale de la parte inferior y se coloca a la derecha de todos los mechanisms. | IEEE §5.5 | O | D |
| R035 | Justo encima de la punta de la flecha de llamada, a su derecha, se ponen sus referencias (una o varias; son referencias de página), sin squiggle. Varias forman una columna alineada a la izquierda, cuya última línea queda donde iría una sola. | IEEE §5.2, §5.5 | O | D |
| R036 | Una referencia de llamada no puede apuntar a un diagrama de contexto; debe apuntar a un diagrama de descomposición. | IEEE §5.5 | O | W |
| R037 | Si una caja puede llamar a varios diagramas, o si las flechas no coinciden con las del diagrama llamado, una nota de modelo lo explica. | IEEE §5.5 | O | M |
| R038 | Las posiciones se cuentan de izquierda a derecha para controles y mechanisms, y de arriba abajo para inputs y outputs. | IEEE §9.3.2, §9.4.2 | O | D, W |
| R039 | Cuando un mismo objeto es control e input de una caja y ambos papeles salen de la misma raíz, basta con dibujarlo como control; algún diagrama descendiente debe separar después los dos papeles. | IEEE §6.6; FIPS §B.2.4.1 | R | M |

**Nota sobre la validación.** El paquete solo puede comprobar lo que se dibuja con sus propios
comandos y llaves. Una flecha dibujada con `\draw` de TikZ, sin pasar por el paquete, no se
registra y queda fuera de todas las comprobaciones (R030–R039 y siguientes). El manual lo dice.
Sí se comprueba una flecha hecha a mano con el estilo `idef0 arrow`.

## 5. Nombres y etiquetas

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R040 | Por regla general, cada tramo tiene su etiqueta, un sustantivo o frase nominal; basta una para toda la flecha si es evidente que la cubre entera. En las flechas de llamada, en lugar de etiqueta van referencias de llamada. | IEEE §5.2, §5.3b | O | M |
| R041 | Cuando no es evidente a qué tramo pertenece una etiqueta, un squiggle (trazo corto en forma de «s») los conecta. | IEEE §5.2, §2.1.101 | O | D, W |
| R042 | Etiqueta ICOM: en una flecha de frontera, la etiqueta va pegada a la punta (output) o a la cola (input, control, mechanism) y nunca lleva squiggle. | IEEE §5.2, §2.1.59 | O | D, W |
| R043 | Los identificadores (nombre del modelo, nombres de caja, etiquetas) solo usan letras, dígitos, espacio y guion; se admiten otros caracteres solo en nombres propios. | IEEE §5.3 | O | L |
| R044 | En *title case* y con espacios simples: así se escriben nombres, etiquetas y demás identificadores. | IEEE §5.3 | O | L |
| R045 | Los identificadores nunca llevan abreviaturas. Tampoco llevan preposiciones, conjunciones ni artículos, salvo que formen parte de un término propio del área definido en el glosario. | IEEE §5.3 | O | L |
| R046 | Dos cajas distintas, o dos flechas distintas, no pueden tener el mismo identificador. | IEEE §5.3 | O | W |
| R047 | El nombre de una caja no incluye las palabras *function*, *activity* ni *process*. | IEEE §5.3a | O | L |
| R048 | Una etiqueta no puede ser solo *input*, *control*, *output*, *mechanism*, *call*, *object* o *data*. | IEEE §5.3b | O | L |
| R049 | Una flecha larga puede llevar su etiqueta repetida. | FIPS §B.2.4.2 | E | M |

## 6. Significado de las flechas (no comprobable automáticamente)

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R050 | En una ramificación o unión se conserva el significado: los tramos conectados, en conjunto, cubren exactamente lo que representa el tramo raíz, sin añadir ni dejar fuera nada. | IEEE §6.2 | O | M |
| R051 | La etiqueta de una flecha de frontera, o la de un tramo raíz, se propaga a los tramos sin etiqueta hasta encontrar uno etiquetado o un caso ambiguo. | IEEE §6.3 | O | M |
| R052 | Si la propagación de una etiqueta es ambigua, en un tramo o en la conexión de varios tramos a una misma caja, ese tramo necesita su etiqueta explícita. | IEEE §6.4, §6.5 | O | M |
| R053 | Todo input se transforma en algún output; los controles y los mechanisms no se transforman. | IEEE §6.1d | O | M |

## 7. Diagramas de descomposición

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R060 | Todo diagrama, salvo el A-0, tiene entre 2 y 9 cajas. FIPS pide entre 3 y 6: se ofrece como opción validable. | IEEE §9.1, Tabla 1 nota f; FIPS §3.3.2.6, §3.3.3 regla 4 | O | W |
| R061 | Las cajas se colocan en diagonal desde arriba a la izquierda hasta abajo a la derecha ("escalera"). | IEEE §9.1, §10.1b; FIPS §B.2.4 | R | D |
| R062 | Las cajas se numeran 1, 2, 3… desde arriba a la izquierda. Si hay cajas fuera de la diagonal, la numeración sigue después de las de la diagonal, empezando abajo a la derecha y en sentido antihorario. | IEEE §10.1b | O | D, W |
| R063 | Ninguna caja queda aislada: desde cada una se llega, siguiendo flechas y cajas, a algún control de frontera y a algún output de frontera. | IEEE §9.2 | O | W |
| R064 | Un lazo de vuelta (*loopback*) hacia un control se dibuja por arriba ("up and over"); hacia un input o un mechanism, por abajo ("down and under"). | IEEE §9.2; FIPS §3.3.3 regla 12 | O | D, W |
| R065 | El extremo libre de una flecha de frontera lleva el código ICOM; el otro llega a una caja o a un punto de ramificación o unión, nunca a un segundo código. | IEEE §9.3, Tabla 5 | O | W |
| R066 | Las flechas de frontera de input, control o mechanism que representan lo mismo salen de una sola flecha que se ramifica; los outputs de frontera iguales se unen en un solo output. | IEEE §9.3; FIPS §3.3.3 regla 14 | O | W |
| R067 | Código ICOM de frontera: una letra (I, C, O o M) seguida de un entero positivo, en el extremo libre de la flecha. | IEEE §9.3.2 | O | D, W |
| R068 | Los códigos ICOM son opcionales, pero muy recomendados. | IEEE §9.3.1 | R | D |
| R069 | Cada flecha de la caja padre aparece en el hijo como flecha de frontera (salvo las que van en túnel), con la misma etiqueta y en correspondencia uno a uno. | IEEE §9.2, §9.3 | O | X |
| R070 | Un output de la caja padre es output de frontera en el hijo. Un input, control o mechanism puede cambiar de papel en el hijo. | IEEE §9.3.2 | O | X |
| R071 | El título del diagrama es el nombre de la caja padre y el número del diagrama es el número de nodo de esa caja. | IEEE §7.1; FIPS §C.4.4 | O | D, X |

## 8. Túneles

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R080 | Dos arcos pequeños, como paréntesis, en un extremo del tramo marcan el túnel. | IEEE §9.4.1, §2.1.107 | O | D, W |
| R081 | Para meter un input, control o mechanism en el túnel: paréntesis en la punta unida a la caja. Al reaparecer en un diagrama descendiente, paréntesis en la cola de la flecha de frontera, con código ICOM de caja completo o con una nota de modelo. | IEEE §9.4.1a | O | D, W |
| R082 | Para sacar un output: paréntesis en la punta del output de frontera, con código ICOM de caja completo o con una nota de modelo. Al reaparecer, paréntesis en la cola unida a la caja ancestro. | IEEE §9.4.1b | O | D, W |
| R083 | Una flecha en túnel se salta al menos un diagrama antes de volver a verse: no aparece en el diagrama vecino del punto donde desaparece (el que detalla la caja, si entra en una caja; el padre, si sale por el borde de un diagrama). | IEEE §9.4 | O | X |
| R084 | Código ICOM de caja completo: número de diagrama, punto, número de caja, letra ICOM y número (p. ej. `A42.3C3`). Para la caja 0 se usa `A-0.0Ln`, abreviable a `0Ln`, o `0L` si la flecha no aparece en el contexto. `A-1` no se usa en estos códigos. | IEEE §9.4.2 | O | W |
| R085 | En el A-0 los extremos libres de las flechas de frontera no llevan códigos ICOM ni túneles. | IEEE §7.2 | O | W |
| R086 | En los diagramas de contexto opcionales no hay túneles (salvo los que ya venían del A-0). | IEEE §7.6e, §9.4 | O | W |

## 9. Notas

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R090 | Nota de modelo: se identifica en el diagrama con un entero dentro de un cuadrado pequeño. En cada diagrama los números son consecutivos desde 1. | IEEE §9.5 | O | D, W |
| R091 | La forma `|n|` sirve solo para citar una nota en el texto, no dentro del diagrama. | IEEE §9.5, Tabla 6a | O | D |
| R092 | Si una nota se refiere a un elemento concreto, lo identifica con una referencia; su número puede repetirse junto a cada elemento al que se aplica. | IEEE §9.5 | O | D |
| R093 | Las notas de lector llevan su número en un círculo; son comentarios de una revisión, aparte del contenido, y no forman parte del diagrama. | IEEE §9.5, Tabla 6b (inf.); FIPS §B.2.5.2 | E | D |
| R094 | El número de una nota de modelo está en el mismo diagrama que la nota a la que se refiere. | IEEE §9.5 | O | W |

## 10. Numeración y referencias

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R100 | La letra de nodo es una mayúscula (normalmente A) y es la misma en todo el modelo. | IEEE §10.2a | O | W |
| R101 | Número de nodo = número del diagrama + número de caja (A21 + caja 4 = A214). En el diagrama A0 se omite el cero: A1…A9. | IEEE §10.2c | O | D |
| R102 | El número de un diagrama es el número de nodo de su caja padre. Los contextos sin padre usan los números predefinidos A-0 y A-1…A-9. | IEEE §10.3, Tabla 1 | O | D, W |
| R103 | A-0 identifica un diagrama, no una función. La función de la caja 0 es A0. | IEEE §10.2b, §10.3a | O | D |
| R104 | Referencia de diagrama: abreviatura del modelo, barra y número (`BT/A21`); dentro del mismo modelo basta el número. | IEEE §10.6 | O | D |
| R105 | Referencia de página: referencia de diagrama + letra de tipo (D, F, T, G, K) + número de secuencia si hace falta. Sin letra se entiende D; sin número, 1. | IEEE §10.7 | O | D |
| R106 | Referencias a elementos con punto: caja (`A42.3`), ICOM (`3I2`, `A42.3I2`), flecha (`2O3:3I2`), nota. | IEEE §11, Tablas 3–6 | O | D |
| R107 | Árbol e índice de nodos: opcionales; si existen, tienen el mismo contenido. | IEEE §10.4, §10.5 | R | F |

## 11. Diagramas de contexto

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R110 | El A-0 tiene una sola caja, numerada 0, que representa la función A0. | IEEE §7.2, §10.1a; FIPS §3.3.3 reglas 2–3 | O | W |
| R111 | El A-0 muestra el nombre del modelo con su abreviatura (2 o 3 caracteres alfanuméricos en mayúsculas), el punto de vista y el propósito. Estos textos no se marcan como notas de modelo. | IEEE §7.2–§7.5 | O | D, W |
| R112 | Un diagrama sin caja padre (A-0 o el contexto más alto) se titula "Context of …" seguido de la forma sustantiva del nombre de su caja principal. | IEEE §7.1 | O | D, W |
| R113 | El contexto padre del A-0 es TOP y el del contexto opcional más alto es NONE. | IEEE §7.2, §7.6; FIPS §C.4.1.5 | O | D |
| R114 | El A-1 contiene la caja 0 con exactamente las mismas flechas que la caja 0 del A-0, ni más ni menos. | IEEE §7.6 | O | F |
| R115 | En los contextos opcionales, la caja del ancestro de A0 lleva el número negativo predefinido de la Tabla 1, está descompuesta y lleva referencia de detalle. | IEEE §7.6, §10.1c, Tabla 1 | O | F |
| R116 | Si existe un contexto A-n, también existen todos los intermedios hasta A-1. | IEEE §7.6 | O | F |

## 12. Hoja de diagrama (SDF)

La IEEE **no normaliza** la hoja de diagrama (IEEE Anexo C.1–C.2); remite a FIPS. Por eso
todas estas reglas son de estilo.

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R140 | La hoja tiene tres zonas: información de trabajo (arriba), mensaje (centro) e identificación (abajo). | FIPS §C.4, Fig. C4 | E | D |
| R141 | Campos de trabajo: Used At; Author, Project y Notes (1–10); Date y Rev; estado (WORKING, DRAFT, RECOMMENDED, PUBLICATION); Reader y Date; Context. | FIPS §C.4.1, Fig. C4 | E | D, W |
| R142 | Campos de identificación: Node, Title y Number, con una casilla pequeña para el número de página del kit. | FIPS §C.4.3–§C.4.5 | E | D |
| R143 | Node contiene la referencia completa de la página (modelo, número de nodo y, si no es diagrama, letra de tipo y número). | FIPS §C.4.3 | E | D |
| R144 | El campo Title de un diagrama coincide con el nombre de la caja padre (ver R071). | FIPS §C.4.4 | E | D, X |
| R145 | C-number: 2 o 3 iniciales del autor y un número secuencial; opcionalmente, entre paréntesis, el C-number de la hoja que sustituye. En la publicación se puede cambiar por un número de página. | FIPS §C.4.5.1 | E | D |
| R146 | Context: esquema de las cajas del diagrama padre con la caja padre resaltada y el número del diagrama padre abajo a la izquierda; TOP en el A-0 y NONE en el contexto más alto. | FIPS §C.4.1.5 | E | D |
| R147 | En la versión de publicación se puede quitar la zona de trabajo; entonces lo que había en Used At pasa al mensaje como nota de modelo. | FIPS §C.4, §C.4.1.6 | E | D |
| R148 | En Notes se tachan los números ya usados por notas de lector. | FIPS §C.4.1.2 | E | D, W |
| R149 | La hoja original es apaisada y pensada para papel carta. El paquete usa por defecto el área disponible del documento y ofrece `letter-landscape` y `a4-landscape`. | FIPS Fig. C4; IEEE Anexo C.1 | E | D, W |

## 13. Estilo de dibujo (FIPS Anexo B, informativo)

| ID | Regla | Fuente | Clase | Paquete |
|---|---|---|---|---|
| R150 | Los codos, cruces y etiquetas se colocan a una distancia razonable de las cajas. | FIPS §B.2.4.2 | E | W |
| R151 | Las flechas paralelas se separan bien entre sí. | FIPS §B.2.4.2 | E | W |
| R152 | Se minimizan los cruces y los codos. | FIPS §B.2.4.3 | E | W |
| R153 | Si una flecha se ramifica a varias cajas, llega a todas en la misma posición ICOM relativa. | FIPS §B.2.4.3 | E | M |
| R154 | Pocas flechas por lado: si hay demasiadas, se agrupan con una etiqueta más general y se ramifican después. | FIPS §B.2.4.3 | E | M |
| R155 | Convención "to all" para una flecha que llega a todas las cajas o sale de todas. | FIPS §B.2.4.3 | E | F |
| R156 | Se pueden añadir puntas de flecha intermedias donde ayuden a leer. | FIPS §B.2.4.2 | E | D |
| R157 | Los códigos ICOM se escriben en los extremos libres de las flechas de frontera. | FIPS §B.2.4.2 | E | D, W |

## 14. Diferencias IEEE 1320.1 ↔ FIPS 183

| Tema | IEEE 1320.1-1998 (manda) | FIPS 183 | Decisión propuesta |
|---|---|---|---|
| Cajas por diagrama | 2 a 9 (§9.1) | 3 a 6 (§3.3.2.6, §3.3.3) | Validar 2–9 por defecto; 3–6 como opción validable. |
| Números de caja | 1 a 9 | 1 a 6 | Se sigue la IEEE. |
| Caja descompuesta | Número enmarcado con una esquina cerrada (§5.1) | DRE escrita bajo la esquina inferior derecha (§3.3.3 regla 6) | Esquina cerrada por defecto; DRE opcional (R019). |
| Palabras prohibidas en etiquetas | input, control, output, mechanism, call, object, data (§5.3b) | function, input, control, output, mechanism, call (§3.2.2.3); también activity, process (§3.3.3) | Lista IEEE (R047, R048). |
| Mayúsculas | *Title case* obligatorio (§5.3) | En sus figuras, nombres de caja en mayúsculas | *Title case*: el usuario escribe el texto; el paquete no cambia mayúsculas. |
| Flecha de llamada | Recta, un tramo, a la derecha de los mechanisms; referencias encima de la punta (§5.5) | "Mechanism que apunta hacia abajo"; etiqueta con la referencia (§3.2.2.3) | Se sigue la IEEE. |
| Hoja de diagrama | No la normaliza (Anexo C.2) | Anexo C.4 (informativo) | Se implementa según FIPS, como estilo. |
| Túneles y códigos ICOM | Código ICOM de caja completo `A42.3C3`, `0C2`, `0O` (§9.4.2) | Nota de modelo con la referencia del otro extremo (§3.3.2.9) | Se sigue la IEEE. |

## 15. Alcance de v1.0 (aprobado el 2026-12-16)

**Decisiones del mantenedor**
1. **Número de cajas (R060)**: 2–9 por defecto (IEEE §9.1); 3–6 (FIPS §3.3.2.6, §3.3.3
   regla 4) como opción validable.
2. **Comprobaciones léxicas (R043, R044, R047, R048)**: desactivadas por defecto. Si se
   activan, solo dan avisos, nunca errores, aunque `strict` esté activo.
3. **Tamaño de la hoja (R149)**: por defecto, el área disponible del documento (`\textwidth`,
   o la página entera en `standalone`). Tamaños predefinidos: `letter-landscape` y
   `a4-landscape`.
4. **Diagramas de contexto A-1…A-9 (R114–R116)**: pasan a v1.1. La numeración de nodos y de
   diagramas de v1.0 ya acepta números negativos (A-1, A-21, caja -1…) para no tener que
   cambiarla después.
5. **Comprobación caja padre ↔ diagrama hijo (X)**: entra en v1.0. Se hace al final del
   documento, con los datos de la misma compilación; el `.aux` solo se usa para los capítulos
   que excluye `\includeonly` (Fase 5, entrega 5c, 2026-12-18).
6. **Etiqueta encima de otra flecha (R041)** (2026-12-21): decisión de diseño, no de la norma.
   Ninguna de las dos normas habla de una etiqueta, un código ICOM, una nota o una marca de nota
   que se encima con un tramo de otra flecha; se toma como un caso en que la relación entre la
   etiqueta y su tramo ya no se ve a simple vista (IEEE §5.2). Apoyo: FIPS §B.2.4.3, punto 6,
   pide dejar despejados los tramos con etiqueta. Siempre es aviso, nunca error con `strict`; se
   apaga con la llave `overlap warnings=false` (y con `validate=false`). No se compara con las
   flechas de la propia red (ramificaciones y uniones) ni con los codos redondeados. R150 no
   cambia: sigue tratando solo la distancia a las cajas.

**Dentro de v1.0**
- Caja de actividad: número, esquina de detalle, DRE opcional y nombre que ajusta el tamaño
  (R010–R019).
- Flechas ICOM y de llamada, con anchors repartidos por lado y numerados según R038 (R030–R038).
- Ruteo ortogonal con codos redondeados, ramificación y unión, lazos de vuelta y puntas
  intermedias (R020–R027, R064, R150, R151, R156).
- Etiquetas con squiggle, etiquetas ICOM y referencias de llamada (R035, R041, R042).
- Flechas de frontera con código ICOM, y túneles con código ICOM de caja completo
  (R065–R068, R080–R086).
- Notas de modelo y notas de lector (R090–R093).
- Diagramas A-0 (nombre, abreviatura, punto de vista y propósito), A0 y de descomposición, con
  escalera automática y numeración de cajas, nodos y diagramas (R060–R062, R100–R106,
  R110–R113).
- Hoja de diagrama completa según FIPS C.4, con estados, campo Context automático y versión de
  publicación (R140–R149).
- Modo FEO: mismo dibujo, sin validación (R006).
- Validación de todas las reglas W: avisos, y errores con `strict`.
- Comprobaciones entre diagramas (X: R016, R069–R071, R083, R144) cuando padre e hijo están en el
  mismo documento.
- Comprobaciones léxicas opcionales (L), con la decisión 2.

**v1.1**
- Diagramas de contexto opcionales A-1…A-9 (R114–R116); bloque de IDs R120–R139 reservado.

**Fuera (v1.x o nunca)**
- Páginas de texto y glosario (R004, R005): se escriben con LaTeX normal. En la v1.0 la
  llave `page type` de la hoja solo admite `diagram` y `feo`; `text` y `glossary` (hoja con
  letra T o G) quedan para la v1.1 (decisión del 2026-12-17, Fase 4).
- Árbol e índice de nodos (R107), convención "to all" (R155) y otros tipos de página (R007).
- Ruteo que esquiva cajas automáticamente (R025): el usuario indica el recorrido y el paquete
  pone las esquinas.
- Comprobaciones del significado de las flechas (R050–R053).
