"""Pruebas reproducibles. Python puro; MARS opcional mediante --mars RUTA_JAR."""
import argparse
from pathlib import Path
import subprocess
import re
import sys

ROOT = Path(__file__).resolve().parent
BASE = 'tests/'
OLD = BASE + 'fases_anteriores/'
VALIDOS = [BASE + n + '.txt' for n in ('caso_valido', 'caso_recursion', 'caso_error_division', 'caso_error_recursion', 'caso_error_return', 'caso_defensa', 'caso_regresion', 'caso_extras', 'ejemplo_a', 'ejemplo_b1', 'extra_mixto')]
VALIDOS += [str(p.relative_to(ROOT)) for p in sorted((ROOT / OLD).glob('caso_valido*.txt'))]
VALIDOS += [OLD + 'ejemplo_enunciado_2.txt']
INVALIDOS = {
    OLD + 'caso_error_lexico.txt': ('[ERROR LÉXICO]', 6),
    OLD + 'caso_error_sintactico.txt': ('[ERROR SINTÁCTICO]', 2),
    OLD + 'caso_error.txt': ('[ERROR SEMÁNTICO]', 6),
    OLD + 'ejemplo_enunciado_1.txt': ('[ERROR SEMÁNTICO]', 1),
}
SALIDAS = {
    'caso_valido': 'Nota 1: 8\nNota 2: 9\nNota 3: 7\nPromedio: 8\nEstado: Aprobado',
    'caso_recursion': '\n'.join([f'factorial de {i} = {n}' for i,n in enumerate([1,2,6,24,120,720],1)] + [f'fib {i} = {n}' for i,n in enumerate([0,1,1,2,3,5,8,13,21,34])]),
    'caso_error_division': 'Antes de dividir\n[ERROR DE EJECUCION] Division entre cero',
    'caso_error_recursion': '[ERROR DE EJECUCION] Desbordamiento de pila: mas de 1000 llamadas anidadas',
    'caso_error_return': "[ERROR DE EJECUCION] La funcion 'obtener' termino sin retornar un valor",
    'caso_defensa': 'Suma: 6\nWhile: 2\nFactorial: 120',
    'caso_regresion': '10 5\n1 2\n5\n7\n2.5\n4 5',
    'caso_extras': 'Hola mundo 1 1\n2.5 10 -3 1',
    'ejemplo_a': 'grande 12.0',
    'ejemplo_b1': 'Resultado: 16',
}

def run(args):
    p = subprocess.run(args, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                       encoding='utf-8', errors='replace', timeout=30)
    return p.returncode, p.stdout


def assembly_labels_unique(path):
    asm = path.read_text(encoding='utf-8')
    labels = re.findall(r'^([A-Za-z_][A-Za-z_0-9]*):', asm, re.M)
    return len(labels) == len(set(labels))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--mars', type=Path, help='Ruta al archivo Mars4_5.jar')
    args = parser.parse_args()
    if args.mars and not args.mars.is_file():
        parser.error('No se encontró el archivo JAR indicado')
    failures = []
    checks = 0
    def check(ok, title, detail=''):
        nonlocal checks
        checks += 1
        print(('OK   ' if ok else 'FALLO') + ' ' + title)
        if not ok:
            failures.append(title)
            print(detail[-1800:])
    for source in VALIDOS:
        rc, out = run([sys.executable, 'main.py', source, '--ast', '--tokens', '--cuadruplos', '--asm'])
        check(rc == 0 and all(x in out for x in ('AST ORIGINAL','AST DECORADO','TABLA DE SÍMBOLOS','CUÁDRUPLOS','COMPILACIÓN EXITOSA')) and 'Traceback' not in out and assembly_labels_unique(ROOT / Path(source).with_suffix('.asm')), source, out)
        if source.startswith(BASE) and '/' not in source[len(BASE):] and args.mars and Path(source).stem in SALIDAS:
            rc, out = run(['java','-jar',str(args.mars.resolve()),'nc','ae1','se2',str(Path(source).with_suffix('.asm'))])
            check(rc == 0 and out.strip() == SALIDAS[Path(source).stem], 'MARS '+source, out)
    for source, (message, minimum) in INVALIDOS.items():
        rc,out = run([sys.executable,'main.py',source,'--tokens','--ast'])
        check(rc == 1 and out.count(message) >= minimum and 'Traceback' not in out and '[ERROR INTERNO]' not in out, source, out)
    # Comprueba los cuádruplos de la regresión (no basta generar un archivo).
    from lexer import Lexer
    from sintactico import Parser
    from semantico import AnalizadorSemantico
    from intermedio import IntermediateCodeGenerator
    ast, errors = Parser(Lexer((ROOT / BASE / 'caso_regresion.txt').read_text()).tokenize()[0]).analizar()
    sem = AnalizadorSemantico(); sem.analizar(ast)
    gen = IntermediateCodeGenerator(); quads = gen.generate(ast)
    main_types = gen.types['main']
    saved = [q.result for q in quads if q.op == '=' and q.arg1 == 'x' and q.result.startswith('.t')]
    check(not errors and not sem.errores and gen.types['']['t1'] == 'int' and
          main_types['a'] == 'int' and main_types['a.1'] == 'float' and len(saved) >= 3 and
          any(q.op == 'param' and q.arg1 == saved[0] for q in quads), 'Regresión de temporales, argumentos y ámbitos', str(quads))
    rc,out = run([sys.executable,'main.py',OLD+'caso_error.txt'])
    signatures = ('no declarada','ya declarada','Tipos incompatibles','no aplicable','espera 1 argumento','debe retornar un valor')
    check(rc == 1 and all(x in out for x in signatures), 'Las seis verificaciones semánticas en una corrida',out)
    # Plegado y mirilla: generar y validar también el modo optimizado.
    for source in ('caso_extras','caso_regresion','caso_error_division','caso_recursion'):
        path = BASE + source + '.txt'
        rc,out = run([sys.executable,'main.py',path,'--optimizar','--advertencias','--cuadruplos'])
        check(rc == 0 and 'COMPILACIÓN EXITOSA' in out, 'Optimizado '+source, out)
        if args.mars:
            rc,out = run(['java','-jar',str(args.mars.resolve()),'nc','ae1','se2',BASE+source+'.asm'])
            check(rc == 0 and out.strip() == SALIDAS[source], 'MARS optimizado '+source, out)
        run([sys.executable,'main.py',path])  # deja el ensamblador normal
    print(f'\nResultado: {checks-len(failures)}/{checks} pruebas aprobadas.')
    if not args.mars:
        print('MARS NO EJECUTADO. Para verificar salidas reales: python verificar.py --mars Mars4_5.jar')
    return int(bool(failures))

if __name__ == '__main__':
    sys.exit(main())
