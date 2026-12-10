# Sistema Experto para Diagnóstico de Fallas de Computadora

Sistema experto programado en Prolog (SWI-Prolog) que, a partir de los
síntomas reportados por el usuario, infiere las fallas más probables de
una PC y sugiere un plan de reparación.

**Paradigma:** Programación Declarativa (Programación Lógica)

## Descripción

El sistema simula el razonamiento de un técnico: hace preguntas sobre el
comportamiento del equipo, descarta las fallas imposibles, puntúa las que
quedan y las presenta ordenadas de mayor a menor probabilidad, cada una
con su plan de reparación.

## Requisitos

- SWI-Prolog 8.x o superior

Instalación en Linux (Debian/Ubuntu/Mint):

    sudo apt update
    sudo apt install swi-prolog

## Ejecución

    swipl diagnostico_pc.pl

Cuando aparezca el prompt, escribe (sin olvidar el punto final):

    ?- iniciar.

Responde cada pregunta con `si` o `no`. Para salir: `halt.`

## Funcionalidades

1. **Base de conocimiento con pesos:** cada falla tiene un puntaje base y
   una lista de síntomas. La puntuación es proporcional a los síntomas
   cumplidos, con un bono de 20 puntos si se cumplen todos.
2. **Interactividad en consola:** las respuestas se guardan
   dinámicamente con `assertz/1` (predicados `si/1` y `no/1`).
3. **Plan de acción:** cada diagnóstico muestra pasos concretos de
   reparación.
4. **Resultados ordenados:** los diagnósticos se recopilan con
   `findall/3` y se ordenan con `sort/4`.
5. **Preguntas adaptativas:** si una falla se descarta, el sistema deja
   de preguntar los síntomas que solo le importaban a ella.

## Fallas cubiertas

- Fuente de poder
- Memoria RAM
- Tarjeta de video
- Sobrecalentamiento
- Disco duro
- Sistema operativo
- Software / malware

## Fundamento teórico

- **Cláusulas de Horn:** cada regla tiene una cabeza (conclusión) y un
  cuerpo (condiciones).
- **Resolución SLD:** motor de inferencia de Prolog, que recorre el árbol
  de derivación y usa backtracking.
- **Negación como fracaso finito (`\+`):** descarta fallas en
  `relevante/1` y `candidato/2`.
- **Corte (`!`):** evita ramas innecesarias en `relevante/1`,
  `preguntar/2`, `descartada/1` y `clasificar/2`.
- **Predicados dinámicos:** `assertz/1` y `retractall/1` para guardar las
  respuestas durante la ejecución.

## Estructura del código

| Sección                 | Contenido                                                             |
| ----------------------- | --------------------------------------------------------------------- |
| 1. Base de conocimiento | `sintoma/2`, `falla/4`, `requisito/2`, `incompatible/2`, `solucion/2` |
| 2. Reglas de descarte   | `descartada/1`, `relevante/1`                                         |
| 3. Interacción          | `iniciar/0`, `preguntar/2`, `leer_respuesta/1`, `registrar/2`         |
| 4. Puntuación           | `puntaje/4`, `candidato/2`, `diagnosticar/0`, `mostrar/2`             |

## Cálculo de la puntuación

    Puntos = PuntajeBase * (SíntomasCumplidos / SíntomasTotales) + Bono

El bono es de 20 puntos si se cumplen todos los síntomas de la falla, y
0 en caso contrario. Solo se consideran fallas no descartadas con al
menos un síntoma presente.

## Alcance y limitaciones

- Interfaz únicamente por consola de SWI-Prolog.
- Dominio acotado a fallas comunes de PC.
- La puntuación es una aproximación con pesos, no un cálculo
  probabilístico formal.
- Es una herramienta orientativa y no reemplaza la revisión de un técnico.
