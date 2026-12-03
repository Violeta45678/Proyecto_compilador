"""
MÓDULO: main.py
PROYECTO FINAL: COMPILADORES - FASES 1, 2, 3 Y 4
Punto de entrada del compilador completo. Ejecuta en orden: análisis léxico, sintáctico,
semántico, código intermedio (cuádruplos) y ensamblador MIPS32. La generación de código
solo corre si no hubo errores en las fases anteriores.

Uso:
    python main.py <ruta_del_archivo> [--tokens] [--ast] [--advertencias]
                   [--cuadruplos] [--asm] [--optimizar]

    --tokens        muestra todos los tokens (Fase 1 completa)
    --ast           imprime el AST original y AST decorado con el tipo calculado de cada expresión
    --advertencias  activa las advertencias [ADVERTENCIA] (variables sin usar, usadas
                    antes de recibir un valor y división entre la constante 0)
    --cuadruplos    además del código de tres direcciones, imprime la tabla de cuádruplos
    --asm           además de guardar el .asm junto al fuente, lo imprime en consola
    --optimizar     extras: plegado de constantes (intermedio) y peephole (MIPS)

El ensamblador se guarda con el nombre del fuente y extensión .asm (programa.txt -> programa.asm).
"""

import os
import sys
from lexer import Lexer
from sintactico import Parser
from semantico import AnalizadorSemantico, imprimir_ast_decorado
from intermedio import IntermediateCodeGenerator, format_code, format_quads
from mips import MipsGenerator, peephole

USO = ("Uso: python main.py <ruta_del_archivo> [--tokens] [--ast] [--advertencias] "
       "[--cuadruplos] [--asm] [--optimizar]")


def mostrar_fase1(tokens, errores_lex, con_tokens: bool):
    """Salida de la Fase 1: tokens y errores léxicos en el orden en que aparecen."""
    if con_tokens:
        print("===== FASE 1: ANÁLISIS LÉXICO =====")
        eventos = [("T", t.line, t.column, t) for t in tokens] + \
                  [("E", e.line, e.column, e) for e in errores_lex]
        eventos.sort(key=lambda x: (x[1], x[2]))
        for tipo, _, _, obj in eventos:
            if tipo == "T":
                lexema = f"'{obj.value}'"
                print(f"[TOKEN] Tipo: {obj.type:<16}| Lexema: {lexema:<14}| "
                      f"Posición: [Línea {obj.line}, Col {obj.column}]")
            else:
                print(f"[ERROR LÉXICO] {obj.message} '{obj.char}' en "
                      f"Posición: [Línea {obj.line}, Col {obj.column}]")
        print(f"\nResumen: {len(tokens)} token(s) válido(s), {len(errores_lex)} error(es) léxico(s).")
        print("\n===== FASE 2: ANÁLISIS SINTÁCTICO =====")
    else:
        for e in errores_lex:
            print(f"[ERROR LÉXICO] {e.message} '{e.char}' en "
                  f"Posición: [Línea {e.line}, Col {e.column}]")


def ejecutar() -> int:
    opciones = {"--tokens", "--ast", "--advertencias", "--cuadruplos", "--asm", "--optimizar"}
    args = [a for a in sys.argv[1:] if a not in opciones]
    con_tokens = "--tokens" in sys.argv[1:]
    con_ast = "--ast" in sys.argv[1:]
    con_advertencias = "--advertencias" in sys.argv[1:]
    con_cuadruplos = "--cuadruplos" in sys.argv[1:]
    con_asm = "--asm" in sys.argv[1:]
    optimizar = "--optimizar" in sys.argv[1:]
    if len(args) != 1:
        print(USO)
        return 1

    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")

    ruta = args[0]
    try:
        with open(ruta, "r", encoding="utf-8") as f:
            codigo = f.read()
    except FileNotFoundError:
        print(f"Error: no se encontró el archivo '{ruta}'.")
        return 1
    except (OSError, UnicodeDecodeError) as e:
        print(f"Error al leer el archivo '{ruta}': {e}")
        return 1

    # Fase 1: análisis léxico
    tokens, errores_lex = Lexer(codigo).tokenize()
    mostrar_fase1(tokens, errores_lex, con_tokens)

    # Fase 2: análisis sintáctico
    ast, errores_sint = Parser(tokens).analizar()
    for e in errores_sint:
        print(f"[ERROR SINTÁCTICO] {e.mensaje} en "
              f"Posición: [Línea {e.linea}, Col {e.columna}]")

    # Fase 3: solo si el AST está completo (sin errores léxicos ni sintácticos)
    if errores_lex or errores_sint:
        print("Análisis semántico omitido: corrija primero los errores anteriores.")
        return 1

    if con_ast:
        print("\n=== AST ORIGINAL ===")
        ast.imprimir()

    analizador = AnalizadorSemantico(advertencias=con_advertencias)
    analizador.analizar(ast)
    analizador.imprimir_reporte(resultado_final=False)
    if con_ast:
        print("\n=== AST DECORADO ===")
        imprimir_ast_decorado(ast)
    if analizador.errores:
        return 1                       # sin errores en las fases anteriores no hay código

    # Fase 4, parte A: código intermedio
    generador = IntermediateCodeGenerator(fold_constants=optimizar)
    codigo = generador.generate(ast)
    print("\n=== CÓDIGO INTERMEDIO (TRES DIRECCIONES) ===")
    print(format_code(codigo))
    if con_cuadruplos:
        print("\n=== CUÁDRUPLOS ===")
        print(format_quads(codigo))

    # Fase 4, parte B: ensamblador MIPS
    print("\n=== CÓDIGO MIPS ===")
    ensamblador = MipsGenerator(codigo, generador.types, generador.return_types).generate()
    if optimizar:
        ensamblador = peephole(ensamblador)
    lineas = ensamblador.rstrip("\n").split("\n")
    ruta_asm = os.path.splitext(ruta)[0] + ".asm"
    try:
        with open(ruta_asm, "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(lineas) + "\n")
    except OSError as e:
        print(f"Error al escribir '{ruta_asm}': {e}")
        return 1
    print(f"Ensamblador generado: {ruta_asm} ({len(lineas)} líneas)")
    print(f"Para ejecutarlo:  java -jar Mars4_5.jar nc {ruta_asm}")
    if con_asm:
        print()
        print("\n".join(lineas))
    print("\nResultado: COMPILACIÓN EXITOSA")
    return 0


def main() -> int:
    """Red de seguridad: un fallo interno se reporta como error, nunca como traceback."""
    try:
        return ejecutar()
    except RecursionError:
        print("[ERROR] El programa tiene expresiones o bloques anidados demasiado profundos para el compilador.")
    except Exception as e:  # noqa: BLE001
        print(f"[ERROR INTERNO] El compilador no pudo procesar el archivo ({type(e).__name__}: {e}).")
    return 1


if __name__ == "__main__":
    sys.exit(main())
