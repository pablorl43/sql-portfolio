# Orden de ejecución de una consulta SQL

Este es el concepto transversal que aparece en casi todos los ejercicios del repo.
Entenderlo explica la mitad de los errores de principiante y de los "¿por qué el
alias sirve aquí pero no allá?".

## La idea central

SQL **no se ejecuta en el orden en que se escribe.** Aunque escribimos `SELECT`
primero, el motor lo procesa casi al final. El orden **lógico** de ejecución es:

```
1. FROM      (+ JOIN)   -> se arma la fuente de datos (tablas combinadas)
2. WHERE                -> se filtran filas individuales
3. GROUP BY             -> se agrupan las filas en montones
4. HAVING               -> se filtran los grupos ya formados
5. SELECT               -> se calculan las columnas de salida (aquí nacen los alias)
6. ORDER BY             -> se ordena el resultado
7. LIMIT                -> se recorta a las primeras N filas
```

(El orden de **escritura** es el mismo salvo que SELECT va escrito primero:
`SELECT ... FROM ... JOIN ... WHERE ... GROUP BY ... HAVING ... ORDER BY ... LIMIT`.)

## Consecuencias prácticas (que ya se vieron en los ejercicios)

### 1. El alias se puede usar en ORDER BY pero NO en WHERE
El `SELECT` (donde se define el alias) corre en el paso 5. Por tanto:
- **ORDER BY** (paso 6, después) **SÍ** puede usar el alias.
  Ej.: `ORDER BY total_orders` funciona aunque `total_orders` sea un alias.
- **WHERE** (paso 2, antes) **NO** conoce el alias todavía.
  Hay que repetir la expresión original en el WHERE.

### 2. WHERE filtra FILAS; HAVING filtra GRUPOS
- `WHERE` trabaja fila por fila, ANTES de agrupar.
  -> "al menos 2 posts" NO puede ir en WHERE (aún no hay grupos).
- `HAVING` trabaja sobre los grupos, DESPUÉS del GROUP BY.
  -> `HAVING COUNT(*) >= 2` sí.

### 3. El JOIN va pegado al FROM
El JOIN es parte de construir la fuente de datos (paso 1), no una cláusula
suelta al final. Escribirlo después del GROUP BY da error de sintaxis.

### 4. Sin ORDER BY, el orden NO está garantizado
Aunque un GROUP BY "parezca" devolver filas ordenadas, es coincidencia de la
implementación del motor. Si el orden importa, SIEMPRE poner ORDER BY explícito.
Confiar en el orden "que salió solo" es un "corre pero miente" que se rompe
cuando crecen los datos o cambia el servidor.

## Regla mnemotécnica

> **F**rom **W**here **G**roup **H**aving **S**elect **O**rder **L**imit
> (piensa: "los datos primero se juntan, se filtran, se agrupan, se re-filtran,
> y solo al final se eligen columnas, se ordenan y se recortan").
