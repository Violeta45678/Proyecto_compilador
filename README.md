# Proyecto Final: Compiladores

Compilador completo en Python, implementado a mano, sin generadores automáticos ni librerías de terceros. Recibe un archivo fuente, lo analiza (léxico, sintáctico, semántico), lo traduce a código de tres direcciones (cuádruplos) y produce un archivo `.asm` en MIPS32 que se ejecuta en el simulador MARS 4.5.

**Integrantes:**
- Violeta Sofia Martinez Puente
- Dalila Astrid Murcia Medina
- Marelin Valeriana Romualdo Leonor
- Lucio Luke Landero

Universidad de Sonsonate, Ingeniería en Sistemas Computacionales. Curso: Compiladores.

## Estructura del repositorio

```
.
├── main.py          # Punto de entrada (Fases 1 a 4)
├── lexer.py         # Analizador léxico (Fase 1)
├── sintactico.py    # Analizador sintáctico y AST (Fase 2)
├── semantico.py     # Tabla de símbolos, tipos y análisis semántico (Fase 3)
├── intermedio.py    # Generador de código intermedio, cuádruplos (Fase 4, parte A)
├── mips.py          # Generador de ensamblador MIPS32 (Fase 4, parte B)
├── GRAMATICA.md     # Gramática EBNF, precedencia y recuperación de errores
├── tests/
│   ├── caso_valido.txt / .asm           # promedio de 3 notas con funciones
│   ├── caso_valido_salida.txt           # consola del compilador para ese caso (con --cuadruplos)
│   ├── caso_recursion.txt / .asm        # factorial, Fibonacci y ciclos
│   ├── caso_error_division.txt / .asm   # división entre cero en ejecución
│   ├── ejemplo_a.txt / .asm             # ejemplo A del enunciado (float, while, if-else)
│   ├── ejemplo_b1.txt / .asm            # ejemplo B1 del enunciado
│   ├── extra_mixto.txt / .asm           # globales, ocultamiento, float, string, división negativa
│   ├── caso_defensa.txt / .asm          # funciones, if, for, while y recursión
│   ├── caso_error_recursion.txt / .asm  # límite de llamadas
│   ├── caso_error_return.txt / .asm     # función sin retorno
│   ├── caso_regresion.txt / .asm        # temporales, argumentos, ámbitos, etiquetas
│   ├── caso_extras.txt / .asm           # float, string, plegado y advertencias
│   ├── capturas/                       # capturas de MARS 4.5 (panel Run I/O)
│   └── fases_anteriores/                # casos de las Fases 1 a 3
├── verificar.py     # pruebas de regresión; MARS opcional
├── .gitignore
└── README.md
```

## Requisitos

- Python 3.8 o superior, sin dependencias externas
- Java y `Mars4_5.jar` (https://dpetersanderson.github.io) solo para ejecutar el `.asm`

---

# Fase 4: Generación de código (intermedio y MIPS)

## Manual de usuario

Compilar un programa:

```bash
python main.py tests/caso_valido.txt
```

Se ejecutan en orden léxico, sintáctico, semántico, código intermedio y MIPS. La generación de código solo corre si las fases anteriores no reportaron errores; si los hubo, se muestra el resumen de errores como en la Fase 3 y no se crea ningún `.asm`. El ensamblador se guarda junto al fuente con extensión `.asm` (`tests/caso_valido.txt` produce `tests/caso_valido.asm`).

| Opción | Efecto |
|---|---|
| `--tokens` | tokens de la Fase 1 |
| `--ast` | AST original y AST decorado con el tipo de cada expresión |
| `--advertencias` | variables sin usar, usadas antes de recibir valor, división entre la constante 0 |
| `--cuadruplos` | además del código de tres direcciones, la tabla de cuádruplos |
| `--asm` | imprime el ensamblador en consola además de guardarlo |
| `--optimizar` | extras: plegado de constantes y peephole (ver más abajo) |

Ejecutar en MARS, desde la línea de comandos o en la interfaz gráfica:

```bash
java -jar Mars4_5.jar nc tests/caso_valido.asm
```

En la interfaz: `java -jar Mars4_5.jar`, abrir el `.asm`, **Run > Assemble** (F3) y **Run > Go** (F5). La salida aparece en el panel *Run I/O*.

Salida final del compilador (después de las secciones de las fases anteriores):

```
=== CÓDIGO INTERMEDIO (TRES DIRECCIONES) ===
<código numerado>

=== CÓDIGO MIPS ===
Ensamblador generado: tests/caso_valido.asm (el número de líneas depende del programa)
Para ejecutarlo:  java -jar Mars4_5.jar nc tests/caso_valido.asm

Resultado: COMPILACIÓN EXITOSA
```

## Código intermedio (Parte A)

Cada instrucción es un cuádruplo `(op, arg1, arg2, resultado)`. Los operandos son variables, temporales (`.t1`, `.t2`, ...) o constantes; las etiquetas son `L1`, `L2`, ...

| Cuádruplo | Texto | Significado |
|---|---|---|
| `(=, a, -, x)` | `x = a` | copia / asignación |
| `(+ - * /, a, b, t)` | `t = a op b` | aritmética |
| `(< > <= >= == !=, a, b, t)` | `t = a op b` | comparación (1 verdadero, 0 falso) |
| `(neg, a, -, t)` | `t = -a` | menos unario |
| `(itof, a, -, t)` | `t = (float) a` | conversión implícita int a float |
| `(label, -, -, L)` | `L:` | etiqueta |
| `(goto, -, -, L)` | `goto L` | salto incondicional |
| `(if_false, a, -, L)` | `if_false a goto L` | salta a `L` si `a` vale 0 |
| `(param, a, -, -)` | `param a` | pasa un argumento |
| `(call, f, n, t)` | `t = call f, n` | llamada con `n` argumentos (`t` opcional) |
| `(return, a, -, -)` | `return a` | retorno (`a` opcional) |
| `(func, f, params, -)` | `func f(p1, p2):` | inicio de función |
| `(end_func, -, -, -)` | `end_func` | fin de función |
| `(halt, -, -, -)` | `halt` | fin del programa |

**Estructura del programa generado:** primero el código global (variables globales y sentencias fuera de funciones), luego `call main, 0` (solo si existe `main`) y `halt`, y después cada función en el orden en que se declaró.

**Cómo traduce `intermedio.py` (clase `IntermediateCodeGenerator`):**

- *Expresiones:* cada operación crea un temporal nuevo. Se conserva el valor del operando izquierdo antes de evaluar el derecho, por si este modifica una variable; por ejemplo, `a + b * c` conserva `a` y `b` en temporales antes de calcular el producto y la suma.
- *Conversiones:* si el semántico aceptó una promoción int a float (operación mixta, asignación a float, argumento o return), se emite `itof` antes de usar el valor. El generador compara el tipo que `semantico.py` guardó en el nodo (`node.type`) con el tipo esperado.
- *if, while, for:* siguen los esquemas del enunciado. Las etiquetas se numeran al empezar a traducir la sentencia, así que las de un `if` exterior son menores que las de los anidados.
- *Llamadas:* se evalúan todos los argumentos primero y después se emiten los `param` y el `call`, de modo que `f(g(x), y)` no mezcla sus parámetros.
- *Declaraciones sin valor inicial:* reciben el valor por defecto del tipo (`0`, `0.0`, `""`).
- *Nombres:* una variable que oculta a otra se renombra con un número (`limite` pasa a `limite.1`, `limite.2`). El punto no es válido en identificadores del lenguaje, así que no choca con nombres del programador. Los temporales usan `.t1`, `.t2`, etc., un prefijo imposible en los identificadores del lenguaje. Las variables declaradas en bloques hermanos también reciben nombres distintos si es necesario.
- *Registro de tipos:* `IntermediateCodeGenerator.types[función][nombre]` guarda el tipo de cada variable, parámetro y temporal en orden de creación (la clave `''` es el código global), y `return_types[función]` el de cada función. La Parte B los usa para elegir entre instrucciones de enteros, de punto flotante y de strings.

### Ejemplo comentado

Fuente (`tests/ejemplo_b1.txt`):

```
int cuadrado(int n) {
    return n * n;
}

void main() {
    int x = cuadrado(4);
    imprimir("Resultado:", x);
}
```

Código intermedio (`python main.py tests/ejemplo_b1.txt --cuadruplos`):

```
   0: call main, 0              # entrada del programa
   1: halt
   2: func cuadrado(n):
   3:     .t1 = n               # conserva el valor del primer operando
   4:     .t2 = .t1 * n          # resultado de la multiplicación
   5:     return .t2
   6: end_func
   7: func main():
   8:     param 4               # argumento de cuadrado
   9:     .t3 = call cuadrado, 1
  10:     x = .t3
  11:     .t4 = x               # conserva el valor del argumento
  12:     param "Resultado:"
  13:     param .t4
  14:     call imprimir, 2
  15: end_func
```

## Ensamblador MIPS (Parte B)

### Modelo de memoria

- Variables globales: sección `.data`, etiqueta `g_var_N`.
- Textos de `imprimir` y constantes float: `.data` (`str1`, `dbl1`, ...).
- Locales, parámetros y temporales: registro de activación, direccionados con `$fp`.
- Cada valor ocupa 8 bytes. El int y el string (dirección de un texto) usan los primeros 4; el float es un `double` de 8 bytes. Por eso el mismo diseño sirve para los tres tipos.
- Traducción simple: cada cuádruplo carga sus operandos de memoria a registros, opera y guarda el resultado. No hay asignación de registros. Cada cuádruplo aparece como comentario `# ...` antes de sus instrucciones.

### Convención de llamadas

- `param a`: `addi $sp, $sp, -8` y guarda el valor en `0($sp)`. El primer argumento queda en la dirección más alta.
- `call f, n`: `jal f_<nombre>`; al regresar `addi $sp, $sp, 8*n` libera los argumentos. El resultado viene en `$v0` (int, string) o en `$f0` (float).
- Las funciones se etiquetan `f_<nombre>` para no chocar con la etiqueta `main`, que es el punto de entrada (alinea la pila, ejecuta el código global y llama a `f_main`).
- `return a`: deja el valor en `$v0` o `$f0` y salta a `__ret_<nombre>`, el epílogo, que restaura `$sp`, `$fp` y `$ra` y hace `jr $ra`.
- La recursión funciona porque cada llamada crea su propio registro de activación.

Prólogo de cada función (L = número de locales y temporales, sin contar parámetros):

```
addi $sp, $sp, -16
sw   $ra, 8($sp)
sw   $fp, 0($sp)
move $fp, $sp
addi $sp, $sp, -8*L
```

Registro de activación (la pila crece hacia abajo):

```
direcciones altas
        ┌──────────────────────────┐
        │ parámetro 0 (primero)    │  $fp + 16 + 8*(n-1)
        │ parámetro 1              │  $fp + 16 + 8*(n-2)
        │ ...                      │
        │ parámetro n-1 (último)   │  $fp + 16
        ├──────────────────────────┤
        │ $ra guardado             │  $fp + 8
        │ $fp del llamador         │  $fp + 0      <- $fp apunta aquí
        ├──────────────────────────┤
        │ local o temporal 0       │  $fp - 8
        │ local o temporal 1       │  $fp - 16
        │ ...                      │  $fp - 8*(i+1)
        │ local o temporal L-1     │  $fp - 8*L    <- $sp apunta aquí
        └──────────────────────────┘
direcciones bajas
```

Los parámetros los empuja quien llama (`param`), por eso quedan por encima del registro; las locales y temporales se reservan en el prólogo. Los temporales y variables de una función se numeran en el orden en que el generador intermedio los creó. El código global (fuera de funciones) usa un marco propio en `main:` para sus temporales.

### Traducción de operaciones

| Cuádruplo | Instrucciones (enteros) |
|---|---|
| `t = a + b` | `lw $t0, a` / `lw $t1, b` / `add $t0, $t0, $t1` / `sw $t0, t` (también `sub`, `mul`) |
| `t = a / b` | ... `beq $t1, $zero, __err_div` / `div $t0, $t1` / `mflo $t0` |
| `t = a < b` | ... `slt` (`sgt`, `sle`, `sge`, `seq`, `sne` para `> <= >= == !=`) |
| `t = -a` | `lw $t0, a` / `neg $t0, $t0` / `sw $t0, t` |
| `if_false a goto L` | `lw $t0, a` / `beq $t0, $zero, L` |

Las constantes se cargan con `li`. La división trunca hacia cero (`7 / 2 = 3`, `-7 / 2 = -3`). Las comparaciones dejan 1 o 0.

Float (extra): los valores son `double` en `$f0`, `$f2`: `l.d`, `s.d`, `add.d`, `sub.d`, `mul.d`, `div.d`, `neg.d`; las comparaciones usan `c.lt.d`, `c.le.d`, `c.eq.d` con `bc1t`/`bc1f` para dejar 1 o 0; `(float) a` se hace con `mtc1` y `cvt.d.w`. La división entre `0.0` también produce el error de división entre cero.

### Errores de ejecución

El código generado imprime el mensaje y termina:

| Situación | Mensaje |
|---|---|
| división entre cero | `[ERROR DE EJECUCION] Division entre cero` |
| más de 1000 llamadas anidadas (contador `__depth`) | `[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas` |
| función no `void` que llega a su final sin `return` | `[ERROR DE EJECUCION] La funcion 'nombre' termino sin retornar un valor` |

### Alcance y límites

- `imprimir(...)` acepta cualquier cantidad de argumentos de tipo int, float o string; los separa con un espacio y termina con salto de línea.
- Una variable `string` guarda la dirección de un texto. La concatenación (`+`) y la comparación (`==`, `!=`) llaman a las rutinas `__concat` y `__strequal` del *runtime* que trae la plantilla (`__concat` pide memoria con `sbrk`).
- Los textos se escriben tal cual en `.asciiz`; los caracteres fuera de ASCII (como la `ñ` de `"pequeña"`) pueden verse distintos según la codificación con que MARS lea el archivo.
- `main` no puede recibir parámetros.

### Extras (opción `--optimizar`)

- *Plegado de constantes* en el código intermedio (`fold` en `intermedio.py`): `.t1 = 2 * 3` pasa a ser el literal `6`. No pliega la división entre cero, para que el error ocurra al ejecutar, ni los resultados negativos o mayores que 2³¹-1 (el generador de MIPS reconoce como literales solo los números sin signo).
- *Peephole* sobre el ensamblador (función `peephole` en `mips.py`): elimina el `lw`/`l.d` que relee la dirección que el `sw`/`s.d` anterior acaba de guardar (si cambia el registro usa `move`/`mov.d`). Solo actúa cuando no hay etiquetas de por medio.
- *Float en MIPS* (ver arriba).
- *String en MIPS*: concatenación y comparación con `__concat` y `__strequal`.

Las salidas con y sin `--optimizar` son idénticas en todos los casos de `tests/`.

## Casos de prueba (Fase 4)

| Archivo | Qué comprueba | Salida esperada en MARS |
|---|---|---|
| `caso_valido.txt` | promedio de 3 notas con funciones | `Nota 1: 8` / `Nota 2: 9` / `Nota 3: 7` / `Promedio: 8` / `Estado: Aprobado` |
| `caso_recursion.txt` | recursión (factorial, Fibonacci), `for` y `while` | `factorial de 1 = 1` ... `factorial de 6 = 720` y `fib 0 = 0` ... `fib 9 = 34` |
| `caso_error_division.txt` | división entre cero | `Antes de dividir` y `[ERROR DE EJECUCION] Division entre cero` |
| `ejemplo_b1.txt` | ejemplo B1 del enunciado | `Resultado: 16` |
| `ejemplo_a.txt` | ejemplo A: float, `while`, `if-else`, conversiones | `grande 12.0` |
| `extra_mixto.txt` | globales, ocultamiento de nombres, float, string, división negativa | ver la ejecución en MARS |

Capturas de pantalla de MARS 4.5 (panel *Run I/O*) incluidas en `tests/capturas/`: `Caso_Valido.jpeg`, `caso_recursion.jpeg` y `caso_error_division.jpeg`. Para generar otras, ejecutar el `.asm` como se indica en el manual y capturar ese panel.

## Resumen de todas las fases

```
código fuente
   │  lexer.py        Fase 1: expresión regular -> lista de tokens (+ errores léxicos)
   ▼
tokens
   │  sintactico.py   Fase 2: descenso recursivo -> AST (+ errores sintácticos, recuperación en ';' y '}')
   ▼
AST
   │  semantico.py    Fase 3: tabla de símbolos con ámbitos, verificación de tipos
   ▼
AST decorado (node.type en cada expresión) + tabla de símbolos
   │  intermedio.py   Fase 4A: recorrido del AST -> cuádruplos, conversiones itof, registro de tipos
   ▼
cuádruplos
   │  mips.py         Fase 4B: un bloque MIPS por cuádruplo, registros de activación en la pila
   ▼
programa.asm  ->  MARS 4.5
```

`main.py` encadena todo y se detiene en la primera fase que reporte errores. La generación de código nunca corre sobre un AST con errores.

## Decisiones de diseño (Fase 4)

- El semántico guarda el tipo calculado en `nodo.tipo_calculado` (para `--ast`) y en `nodo.type` (que lee el generador). `ASTNode.tipo` ya es el tipo de nodo (`OpBinaria`, `Entero`), por eso el tipo de dato no puede llamarse `tipo`.
- Las plantillas de `intermedio.py` y `mips.py` usan los nombres `kind`, `children` y `value`. `ASTNode` los expone como alias de `tipo`, `hijos` y `valor`, así el AST de la Fase 2 no cambió.
- El AST envuelve el cuerpo de `if`, `else`, `while` y `for` en nodos `Entonces`, `Sino` y `Cuerpo`; `intermedio.py` los trata como transparentes (`stmt_Entonces`).
- `return_types` se llena para todas las funciones antes de traducir el código global, porque una variable global puede inicializarse con una llamada (`int c = f(2);`).
- El generador lleva su propia pila de ámbitos que replica la del semántico (la función comparte ámbito con sus parámetros; cada bloque y cada `for` abren uno nuevo) para resolver los nombres y renombrar las variables ocultas.
- Si dos bloques hermanos declaran la misma variable, la segunda también se renombra (`x.1`). Así cada variable tiene un solo tipo y una sola posición dentro de la función.
- Las variables del ámbito global van a `.data`; los temporales del código global y las variables de bloques globales usan un marco propio creado en `main:`.

# Fase 1: Análisis Léxico

Lee un archivo de texto con código fuente, reconoce los tokens del lenguaje y reporta los errores léxicos con su línea y columna. Usa una expresión regular del módulo nativo `re`.

## Ejecución

```bash
python main.py <ruta_del_archivo> --tokens
```

Con `--tokens` se imprime cada token y cada error léxico en el orden en que aparecen en el archivo. Sin esa opción solo se imprimen los errores léxicos y se continúa con la Fase 2.

```bash
python main.py tests/fases_anteriores/caso_valido_fase2.txt --tokens
python main.py tests/fases_anteriores/caso_error_lexico.txt --tokens
```

## Componentes reconocidos

| Categoría | Tipo de token | Elementos |
|---|---|---|
| Palabras reservadas | `PR_INT`, `PR_FLOAT`, `PR_CHAR`, `PR_STRING`, `PR_BOOL`, `PR_VOID`, `PR_IF`, `PR_ELSE`, `PR_WHILE`, `PR_FOR`, `PR_RETURN`, `PR_BREAK`, `PR_CONTINUE`, `PR_TRUE`, `PR_FALSE` | `int`, `float`, `char`, `string`, `bool`, `void`, `if`, `else`, `while`, `for`, `return`, `break`, `continue`, `true`, `false` |
| Identificadores | `ID` | Letra o `_` seguida de letras, dígitos o `_` |
| Enteros | `INT_LITERAL` | `[0-9]+` |
| Flotantes | `FLOAT_LITERAL` | `[0-9]+.[0-9]+` |
| Cadenas | `STRING_LITERAL` | Texto entre comillas dobles, con secuencias de escape (`\"`, `\\`) |
| Operadores aritméticos | `OP_ARIT` | `+` `-` `*` `/` |
| Operadores relacionales | `OP_REL` | `==` `!=` `<` `>` `<=` `>=` |
| Asignación | `OP_ASSIGN` | `=` |
| Delimitadores | `DELIM_LPAREN`, `DELIM_RPAREN`, `DELIM_LBRACE`, `DELIM_RBRACE`, `DELIM_COMMA`, `DELIM_SEMICOLON` | `(` `)` `{` `}` `,` `;` |

Se ignoran espacios, tabulaciones, saltos de línea y comentarios (`// ...` y `/* ... */`). Sus saltos de línea se cuentan para que la posición de los tokens siguientes sea correcta.

## Errores léxicos

El analizador no se detiene ante un error: lo registra y sigue con el resto del archivo.

| Error | Ejemplo | Qué consume |
|---|---|---|
| Carácter no reconocido | `$`, `@`, `#` | El carácter |
| Cadena sin cerrar | `"hola` | Hasta el final de la línea |
| Número mal formado | `123abc` | El número junto con las letras que lo siguen |
| Comentario multilínea sin cerrar | `/* ...` | Hasta el final del archivo |

## Formato de salida

```
[TOKEN] Tipo: PR_INT          | Lexema: 'int'         | Posición: [Línea 1, Col 1]
[TOKEN] Tipo: ID              | Lexema: 'limite'      | Posición: [Línea 1, Col 5]
[TOKEN] Tipo: OP_ASSIGN       | Lexema: '='           | Posición: [Línea 1, Col 12]
[ERROR LÉXICO] Carácter no reconocido '$' en Posición: [Línea 1, Col 14]
[TOKEN] Tipo: INT_LITERAL     | Lexema: '100'         | Posición: [Línea 1, Col 16]
```

## Decisiones de diseño (Fase 1)

- **Técnica:** una sola expresión regular compilada con grupos con nombre unidos con `|`. Se recorre con `finditer` y el primer patrón que coincide gana, por lo que el orden de `TOKEN_SPECIFICATION` importa (por ejemplo, `==` y `<=` van antes que `=` y `<`).
- **Palabras reservadas:** se reconocen con `\b` y se mapean con `KEYWORD_MAP`. `int` es `PR_INT`, pero `integer` es `ID`.
- **Posición:** línea y columna empiezan en 1; la columna es la posición del lexema menos el inicio de la línea actual.
- **Estructuras:** `Token(type, value, line, column)` y `LexicalError(message, char, line, column)`, ambas `NamedTuple`.
- **Errores:** los casos mal formados tienen su propio patrón para dar un mensaje específico; el resto cae en el comodín `MISMATCH`.

---

# Fase 2: Análisis Sintáctico

Parser descendente recursivo (una función por regla de la gramática) que consume la lista de tokens de la Fase 1, verifica la gramática, construye un AST y reporta errores sintácticos con línea y columna.

## Ejecución

```bash
python main.py <ruta_del_archivo>
```

```bash
python main.py tests/fases_anteriores/caso_valido_fase2.txt --ast
python main.py tests/fases_anteriores/caso_error_sintactico.txt
```

Primero se ejecuta el análisis léxico y se imprimen sus errores, y luego el sintáctico. Con `--ast` se imprime el AST original y después el decorado, con el tipo calculado de cada expresión. El programa devuelve código 0 si la compilación es exitosa y 1 en caso contrario.

## Construcciones soportadas

- Declaración de variables, con o sin inicialización y varias por línea: `int a = 1, b;`
- Asignaciones: `x = y + 2;` y encadenadas `a = b = c = 0;`
- Expresiones aritméticas y relacionales con paréntesis y menos unario
- Estructuras de control: `if`, `if-else` (incluido `else if`), `while` y `for` (con sus tres partes opcionales)
- Bloques con llaves y sentencia vacía `;`
- Declaración de funciones con parámetros y tipo de retorno
- Llamadas a funciones con argumentos, anidadas y recursivas
- `return` con o sin valor

La gramática completa en EBNF, la tabla de precedencia y los puntos de sincronización están en [`GRAMATICA.md`](GRAMATICA.md).

## Precedencia y asociatividad

| Nivel | Operadores | Asociatividad |
|---|---|---|
| 1 (menor) | `=` | derecha |
| 2 | `==` `!=` | izquierda |
| 3 | `<` `>` `<=` `>=` | izquierda |
| 4 | `+` `-` | izquierda |
| 5 | `*` `/` | izquierda |
| 6 (mayor) | `-` unario, paréntesis | derecha |

## Ejemplo de salida

Entrada `int x = factorial(5);`:

```
Análisis sintáctico completado sin errores.
Programa
└── Declaracion: int
    └── Variable: x
        └── Llamada: factorial
            └── Entero: 5

Errores léxicos: 0
Errores sintácticos: 0
Resultado: COMPILACIÓN EXITOSA
```

Salida de `tests/fases_anteriores/caso_error_sintactico.txt`:

```
[ERROR SINTÁCTICO] Se esperaba ';' pero se encontró 'int' en Posición: [Línea 2, Col 1]
[ERROR SINTÁCTICO] Se esperaba ')' pero se encontró ';' en Posición: [Línea 3, Col 15]
[ERROR SINTÁCTICO] Se esperaba una expresión pero se encontró '*' en Posición: [Línea 4, Col 5]
[ERROR SINTÁCTICO] 'else' sin 'if' correspondiente en Posición: [Línea 5, Col 1]
[ERROR SINTÁCTICO] Se esperaba ')' pero se encontró '{' en Posición: [Línea 6, Col 11]
[ERROR SINTÁCTICO] Se esperaba un tipo de dato pero se encontró ')' en Posición: [Línea 9, Col 14]
[ERROR SINTÁCTICO] El lado izquierdo de la asignación debe ser una variable en Posición: [Línea 12, Col 7]
[ERROR SINTÁCTICO] Se esperaba '}' pero se encontró fin de archivo en Posición: [Línea 14, Col 15]
Errores sintácticos: 8
```

## Casos de prueba

| Archivo | Descripción |
|---|---|
| `tests/fases_anteriores/caso_valido_fase2.txt` | Programa completo con todas las construcciones: declaraciones, funciones, `if-else`, `for`, `while`, llamadas y `return`. |
| `tests/fases_anteriores/caso_valido_expresiones.txt` | Precedencia, asociatividad y paréntesis. |
| `tests/fases_anteriores/caso_valido_control.txt` | Estructuras de control anidadas, `for(;;)`, bloques y sentencia vacía. |
| `tests/fases_anteriores/caso_valido_funciones.txt` | Funciones, parámetros, llamadas anidadas y recursión. |
| `tests/fases_anteriores/caso_error_sintactico.txt` | Ocho errores sintácticos de seis tipos distintos (`;` faltante, `)` faltante, expresión incompleta, `else` sin `if`, parámetro sin tipo, asignación a algo que no es variable, `}` sin cerrar), todos reportados en una sola ejecución. |
| `tests/fases_anteriores/caso_error_lexico.txt` | Seis errores léxicos (Fase 1). |

## Decisiones de diseño (Fase 2)

- **Una función por regla:** cada regla de la gramática es un método de `Parser` (`sentencia_if`, `aditivo`, `primario`, etc.), con la regla escrita como comentario encima.
- **Precedencia en la gramática:** una regla por nivel, de menor a mayor precedencia. La asociatividad por la izquierda se resuelve con un ciclo y la de `=` con recursión sobre `asignacion`.
- **Lookahead:** función y declaración empiezan igual (`tipo ID`), así que `elemento` mira dos tokens más adelante: si el tercero es `(`, es una función. Llamada e identificador se distinguen con un token (`ID` seguido de `(`).
- **`else` ambiguo:** se une al `if` más cercano porque el parser consume el `else` en cuanto aparece tras la sentencia del `if`. Un `else` suelto se reporta como error y se descarta solo ese token.
- **Asignación válida:** `asignacion` parsea el lado izquierdo como expresión y después verifica que sea un identificador; si no, reporta error. Así `a + 1 = 5;` se detecta sin complicar la gramática.
- **Recuperación en modo pánico:** al fallar una regla se lanza `ParseError`, que se captura en el ciclo del programa o del bloque. `sincronizar()` descarta tokens hasta un `;` (se consume), un `}` o el inicio de una sentencia (no se consumen). Si el error ocurre sin avanzar ningún token, se descarta uno para evitar un ciclo infinito.
- **AST para la Fase 3:** cada `ASTNode` guarda tipo, valor, hijos, línea y columna de su token de origen. Solo se imprime si no hubo errores sintácticos.


---

# Fase 3: Análisis Semántico

Recorre el AST de la Fase 2 con un visitante (`visit_<TipoDeNodo>`), construye la tabla de símbolos con ámbitos anidados, calcula el tipo de cada expresión y reporta los errores semánticos con línea y columna. Solo se ejecuta si el programa no tiene errores léxicos ni sintácticos; en ese caso se imprime `Análisis semántico omitido: corrija primero los errores anteriores.`

## Ejecución

```bash
python main.py <ruta_del_archivo> [--tokens] [--ast] [--advertencias]
```

```bash
python main.py tests/fases_anteriores/caso_valido.txt
python main.py tests/fases_anteriores/caso_error.txt
python main.py tests/fases_anteriores/caso_valido.txt --ast --advertencias
```

| Opción | Efecto |
|---|---|
| `--tokens` | Imprime los tokens de la Fase 1. |
| `--ast` | Imprime el AST original y AST decorado con el tipo de cada expresión (extra). |
| `--advertencias` | Activa las `[ADVERTENCIA]` por variables declaradas y no usadas (extra). No cuentan como errores. |

El programa devuelve 0 si la compilación es exitosa y 1 si hay errores de cualquier fase.

## Reglas de tipos

Tipos: `int`, `float`, `string`, `void` y un tipo interno `error` que se usa para no encadenar mensajes.

| Operación | Operandos | Resultado |
|---|---|---|
| `+` `-` `*` `/` | `int`, `int` | `int` |
| `+` `-` `*` `/` | `int`/`float` con al menos un `float` | `float` (el `int` se promueve) |
| `+` | `string`, `string` | `string` (concatenación) |
| `-` `*` `/` | con `string` | error |
| `<` `>` `<=` `>=` | numéricos | `int` (0 o 1) |
| `==` `!=` | numéricos entre sí, o `string` con `string` | `int` (0 o 1) |
| `-` unario | `int` / `float` | mismo tipo |
| `=` y declaración con valor | `int ← int`, `float ← float`, `float ← int`, `string ← string` | tipo del destino |
| `int ← float`, `string ← número`, `número ← string` | | error de asignación |
| Condición de `if`, `while`, `for` | `int` o `float` | cualquier otro tipo es error |
| Expresión con `void` | llamada a función `void` dentro de una expresión | error |

## Manejo de ámbitos

- La tabla de símbolos es una pila de ámbitos. Se abre uno al entrar a una función (que incluye sus parámetros), a un bloque `{ }` y a un `for` (para su variable de control), y se cierra al salir.
- La búsqueda empieza en el ámbito actual y sube hacia el global, por lo que una variable interna **oculta** (shadowing) a una externa con el mismo nombre sin error.
- Solo se reporta duplicado cuando el nombre ya existe **en el mismo ámbito**.
- Cada función se registra en el ámbito global **antes** de analizar su cuerpo, así que puede llamarse a sí misma (recursión). Una función debe declararse antes de usarse.
- `imprimir(...)` viene predefinida: acepta cualquier cantidad y tipo de argumentos y es `void`.
- Para la tabla final se guarda una lista plana de todos los símbolos en orden de declaración. El ámbito se muestra con su ruta (`main > bloque L33`).

## Verificaciones implementadas

| # | Verificación | Mensaje |
|---|---|---|
| 1 | Identificador no declarado (variable o función) | `Variable 'x' no declarada` / `Función 'f' no declarada` |
| 2 | Declaración duplicada en el mismo ámbito (variable, parámetro, función) | `Variable 'x' ya declarada en este ámbito (Línea N)` |
| 3 | Asignación o inicialización con tipos incompatibles | `Tipos incompatibles: no se puede asignar 'string' a 'x' de tipo 'int'` |
| 4 | Operación con operandos incompatibles | `Operador '-' no aplicable entre 'string' y 'string'` |
| 5 | Cantidad incorrecta de argumentos | `La función 'f' espera 1 argumento(s) pero recibió 2` |
| 6 | `return` con valor en función `void`, o sin valor en función que no es `void` | `La función 'f' debe retornar un valor de tipo 'int'` |

Verificaciones adicionales:

- Tipo de cada argumento contra el parámetro correspondiente.
- Tipo del valor retornado contra el tipo de la función.
- Condiciones de `if`, `while` y `for` que no son numéricas.
- Uso de una función `void` dentro de una expresión.
- `[ADVERTENCIA]` por variables no usadas (con `--advertencias`).

Los errores no detienen el análisis. Una expresión con error toma el tipo `error`, que es compatible con todo, para que un solo fallo no genere una cascada de mensajes.

## Formato de salida

Salida de `tests/fases_anteriores/ejemplo_enunciado_1.txt`:

```
=== ANÁLISIS SEMÁNTICO ===
[ERROR SEMÁNTICO] La función 'saludar' es de tipo 'void' y no puede retornar un valor en Posición: [Línea 10, Col 5]
[ERROR SEMÁNTICO] Variable 'contador' ya declarada en este ámbito (Línea 14) en Posición: [Línea 16, Col 9]
[ERROR SEMÁNTICO] Variable 'cantidad' no declarada en Posición: [Línea 17, Col 22]
[ERROR SEMÁNTICO] Tipos incompatibles: no se puede asignar 'string' a 'contador' de tipo 'int' en Posición: [Línea 18, Col 5]
...
Errores semánticos: 10
Resultado: 10 error(es) encontrados
```

Salida de `tests/fases_anteriores/caso_valido.txt` (fragmento):

```
=== ANÁLISIS SEMÁNTICO ===
Análisis semántico completado sin errores.

=== TABLA DE SÍMBOLOS ===
Nombre             | Categoría  | Tipo                   | Ámbito                | Línea
-------------------+------------+------------------------+-----------------------+------
limite             | variable   | int                    | global                | 5
factorial          | funcion    | int(int)               | global                | 9
n                  | parametro  | int                    | factorial             | 9
aplicarTasa        | funcion    | float(float, int)      | global                | 16
i                  | variable   | int                    | aplicarTasa > for L18 | 18
limite             | variable   | int                    | main                  | 29
limite             | variable   | int                    | main > bloque L33     | 34

Errores semánticos: 0
Advertencias: 0
Resultado: COMPILACIÓN EXITOSA
```

## Casos de prueba (Fase 3)

| Archivo | Descripción |
|---|---|
| `tests/fases_anteriores/caso_valido.txt` | Globales y locales, ocultamiento en dos niveles, funciones con parámetros, recursión, promoción `int → float`, concatenación de `string` e `imprimir`. Compila sin errores. |
| `tests/fases_anteriores/caso_error.txt` | Sintácticamente correcto, con 11 errores que cubren las 6 verificaciones obligatorias en una sola ejecución. |
| `tests/fases_anteriores/ejemplo_enunciado_1.txt` / `_2.txt` | Los dos ejemplos del enunciado; la salida coincide con la esperada. |

Los casos válidos de la Fase 2 siguen compilando sin errores semánticos, y los de error léxico y sintáctico omiten el análisis semántico.

## Decisiones de diseño (Fase 3)

- **Visitante sobre el AST de la Fase 2:** `AnalizadorSemantico.visit` despacha por `visit_<nodo.tipo>`, sin modificar la forma del árbol.
- **Posición de los errores:** el nodo `Parametro` guarda la línea y columna del **nombre** del parámetro (no del tipo), para que un duplicado apunte donde corresponde. Es el único cambio en `sintactico.py`.
- **Tipo `error`:** evita errores en cascada y permite seguir analizando el resto del programa.
- **Relacionales como `int`:** el lenguaje no tiene `bool` en operaciones, así que `<`, `==`, etc. producen `int` y las condiciones aceptan `int` o `float`.
- **AST decorado:** cada nodo de expresión recibe el atributo `tipo_calculado`, que `--ast` muestra entre corchetes.


## Verificación final y defensa

Ejecutar desde la raíz del proyecto:

```bash
python verificar.py
python verificar.py --mars Mars4_5.jar
```

El primer comando comprueba compilación y diagnósticos, no ejecuta MIPS. El segundo, con Java y el JAR oficial de MARS 4.5, también contrasta las salidas de los casos seleccionados y sus variantes optimizadas. Usar la configuración predeterminada de MARS (delayed branching desactivado y pseudoinstrucciones habilitadas). No confundir un `.asm` generado con una ejecución validada.

| Caso | Resultado esperado en MARS |
|---|---|
| `tests/caso_valido.txt` | notas 8, 9, 7; promedio 8; Aprobado |
| `tests/caso_recursion.txt` | factorial 1 a 6; Fibonacci 0 a 9 |
| `tests/caso_defensa.txt` | Suma: 6; While: 2; Factorial: 120 |
| `tests/caso_error_division.txt` | `[ERROR DE EJECUCION] Division entre cero` |
| `tests/caso_error_recursion.txt` | `[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas` |
| `tests/caso_error_return.txt` | `[ERROR DE EJECUCION] La funcion 'obtener' termino sin retornar un valor` |
| `tests/caso_regresion.txt` | 10 5 / 1 2 / 5 / 7 / 2.5 / 4 5 (una salida por línea) |
| `tests/caso_extras.txt` | Hola mundo 1 1 / 2.5 10 -3 1 |

Demostración completa de fases:

```bash
python main.py tests/caso_defensa.txt --tokens --ast --cuadruplos --asm
java -jar Mars4_5.jar nc tests/caso_defensa.asm
```

Errores de compilación:

```bash
python main.py tests/fases_anteriores/caso_error_lexico.txt --tokens
python main.py tests/fases_anteriores/caso_error_sintactico.txt
python main.py tests/fases_anteriores/caso_error.txt --ast
```

Los tres errores de ejecución se compilan primero y se ejecutan después en MARS.

**Estado de la verificación:**

- `python verificar.py` (sin MARS) aprueba las 27 pruebas de compilación, diagnósticos y regresión.
- Hay capturas reales de MARS 4.5 en `tests/capturas/` para tres casos: `caso_valido` (notas 8, 9, 7; promedio 8; Aprobado), `caso_recursion` y `caso_error_division` (`Antes de dividir` y el mensaje de división entre cero). Las tres corresponden a las salidas de la tabla.
- No hay captura de `caso_error_recursion` ni de `caso_error_return`. Sus salidas de la tabla son las esperadas según el código generado, no una ejecución registrada.
- No se incluyen evidencias simuladas. La compatibilidad con las plantillas originales no se ha comparado porque no se adjuntaron.

### Cambios de la revisión final

- `new_temp`: prefijo `.t` reservado, sin colisión con nombres como `t1`.
- `snapshot`: guarda valores antes de evaluar otros operandos o argumentos; el orden de evaluación definido es de izquierda a derecha.
- `declare`: distingue variables de bloques hermanos y de ámbitos anidados.
- MIPS: etiquetas globales numéricas y etiquetas de retorno separadas de las de función, evitando duplicados.
- `--ast` muestra el árbol original y decorado; se añadieron pruebas para los tres errores de ejecución, caso integral y extras.
- Se rechazan funciones `main` con parámetros (la entrada automática no pasa argumentos) y redefiniciones de la función predefinida `imprimir`.
