"""
MÓDULO: intermedio.py
PROYECTO FINAL: COMPILADORES - FASE 4 (PARTE A)

Generador de Código Intermedio: recorre el AST decorado por la Fase 3 (cada
expresión tiene el atributo .type) y produce Código de Tres Direcciones,
representado internamente como una lista de Cuádruplos (op, arg1, arg2, result).
"""

from typing import Dict, List, NamedTuple, Optional

from sintactico import ASTNode

# ==============================================================================
# 1. ESTRUCTURAS DE DATOS
# ==============================================================================

class Quad(NamedTuple):
    """Cuádruplo: una instrucción de código de tres direcciones."""
    op: str
    arg1: Optional[str] = None
    arg2: Optional[str] = None
    result: Optional[str] = None

    def __str__(self) -> str:
        op, a1, a2, r = self
        if op == '=':
            return f"{r} = {a1}"
        if op in BINARY_OPS:
            return f"{r} = {a1} {op} {a2}"
        if op == 'neg':
            return f"{r} = -{a1}"
        if op == 'itof':
            return f"{r} = (float) {a1}"
        if op == 'label':
            return f"{r}:"
        if op == 'goto':
            return f"goto {r}"
        if op == 'if_false':
            return f"if_false {a1} goto {r}"
        if op == 'param':
            return f"param {a1}"
        if op == 'call':
            return f"{r} = call {a1}, {a2}" if r else f"call {a1}, {a2}"
        if op == 'return':
            return f"return {a1}" if a1 is not None else "return"
        if op == 'func':
            return f"func {a1}({a2 or ''}):"
        return op                                   # end_func, halt


BINARY_OPS = {'+', '-', '*', '/', '<', '>', '<=', '>=', '==', '!='}
ARITHMETIC_OPS = {'+', '-', '*', '/'}
COMPARISON_OPS = BINARY_OPS - ARITHMETIC_OPS
DEFAULTS = {'int': '0', 'float': '0.0', 'string': '""'}
INT_MAX = 2 ** 31 - 1

# ==============================================================================
# 2. GENERADOR
# ==============================================================================

class IntermediateCodeGenerator:

    def __init__(self, fold_constants: bool = False):
        self.fold_constants = fold_constants            # extra: plegado de constantes
        self.code: List[Quad] = []
        self.temp_count = 0
        self.label_count = 0
        self.scopes: List[Dict[str, str]] = [{}]       # nombre fuente -> nombre en el código
        self.rename_count: Dict[str, int] = {}
        self.global_names = set()
        self.functions: Dict[str, ASTNode] = {}
        self.current_return_type: Optional[str] = None
        # Tipo de cada variable y temporal, por función ('' = código global).
        # La generación de MIPS lo necesita para elegir instrucciones de enteros o de float.
        self.current_function = ''
        self.types: Dict[str, Dict[str, str]] = {'': {}}
        self.return_types: Dict[str, str] = {}

    # ---------- utilidades ----------
    def emit(self, op, arg1=None, arg2=None, result=None):
        self.code.append(Quad(op, arg1, arg2, result))

    def new_temp(self, type_: str) -> str:
        self.temp_count += 1
        name = f".t{self.temp_count}"
        self.types[self.current_function][name] = type_
        return name

    def new_label(self) -> str:
        self.label_count += 1
        return f"L{self.label_count}"

    def declare(self, name: str, type_: str) -> str:
        """Da a cada variable un nombre único cuando oculta a otra (limite -> limite.1)."""
        visible = any(name in s for s in self.scopes) or \
            (len(self.scopes) > 1 and name in self.global_names)
        if visible or name in self.types[self.current_function]:
            self.rename_count[name] = self.rename_count.get(name, 0) + 1
            ir_name = f"{name}.{self.rename_count[name]}"
        else:
            ir_name = name
        self.scopes[-1][name] = ir_name
        self.types[self.current_function][ir_name] = type_
        return ir_name

    def resolve(self, name: str) -> str:
        for scope in reversed(self.scopes):
            if name in scope:
                return scope[name]
        return name

    def snapshot(self, operand: str, type_: str) -> str:
        """Conserva el valor de una variable antes de evaluar otra expresión."""
        if operand.startswith(('"', '.t')) or operand[0].isdigit():
            return operand
        temp = self.new_temp(type_)
        self.emit('=', operand, None, temp)
        return temp

    def convert(self, operand: str, from_type: str, to_type: str) -> str:
        """Inserta la conversión implícita int -> float que validó la Fase 3."""
        if from_type == 'int' and to_type == 'float':
            t = self.new_temp('float')
            self.emit('itof', operand, None, t)
            return t
        return operand

    # ---------- programa ----------
    def generate(self, ast: ASTNode) -> List[Quad]:
        """
        Estructura del código generado:
          1. Código global (variables globales y sentencias fuera de funciones)
          2. call main, 0  (si existe main)  y  halt
          3. Cada función: func nombre(params): ... end_func
        """
        functions = [n for n in ast.children if n.kind == 'Funcion']
        for n in ast.children:
            if n.kind == 'Declaracion':
                self.global_names.update(v.value for v in n.children)
        for f in functions:
            self.functions[f.value] = f
            self.return_types[f.value] = f.detalle.replace('retorna ', '')   # el código global puede llamarlas

        for n in ast.children:
            if n.kind != 'Funcion':
                self.statement(n)
        if 'main' in self.functions:
            self.emit('call', 'main', '0')
        self.emit('halt')
        for f in functions:
            self.function(f)
        return self.code

    def function(self, node: ASTNode):
        name = node.value
        parameters, body = node.children
        self.scopes.append({})
        self.current_function = name
        self.types[name] = {}
        self.current_return_type = node.detalle.replace('retorna ', '')
        self.return_types[name] = self.current_return_type
        names = [self.declare(p.value, p.detalle) for p in parameters.children]
        self.emit('func', name, ", ".join(names) if names else None)
        for statement in body.children:             # el cuerpo comparte el ámbito de los parámetros
            self.statement(statement)
        self.emit('end_func')
        self.scopes.pop()
        self.current_function = ''
        self.current_return_type = None

    # ---------- sentencias ----------
    def statement(self, node: ASTNode):
        method = getattr(self, f"stmt_{node.kind}", None)
        if method is None:
            raise NotImplementedError(f"Sentencia no soportada: {node.kind}")
        method(node)

    def stmt_Declaracion(self, node: ASTNode):
        type_ = node.value
        for variable in node.children:
            if variable.children:
                initial = variable.children[0]
                value = self.convert(self.expr(initial), initial.type, type_)
            else:
                value = DEFAULTS[type_]
            self.emit('=', value, None, self.declare(variable.value, type_))

    def stmt_SentenciaExpresion(self, node: ASTNode):
        self.expression_statement(node.children[0])

    def expression_statement(self, node: ASTNode):
        """Una expresión usada como sentencia; una llamada no guarda su resultado."""
        if node.kind == 'Llamada':
            self.call(node, want_result=False)
        else:
            self.expr(node)

    def stmt_SentenciaVacia(self, node: ASTNode):
        pass

    def stmt_Bloque(self, node: ASTNode):
        self.scopes.append({})
        for statement in node.children:
            self.statement(statement)
        self.scopes.pop()

    def stmt_Entonces(self, node: ASTNode):
        self.statement(node.children[0])

    stmt_Sino = stmt_Cuerpo = stmt_Entonces            # envolturas del AST: solo contienen la sentencia

    def stmt_If(self, node: ASTNode):
        has_else = len(node.children) > 2
        else_label = self.new_label()
        end_label = self.new_label() if has_else else None
        cond = self.expr(node.children[0].children[0])
        self.emit('if_false', cond, None, else_label)
        self.statement(node.children[1])
        if has_else:
            self.emit('goto', None, None, end_label)
        self.emit('label', None, None, else_label)
        if has_else:
            self.statement(node.children[2])
            self.emit('label', None, None, end_label)

    # ---------- EJEMPLO RESUELTO ----------
    def stmt_While(self, node: ASTNode):
        start, end = self.new_label(), self.new_label()
        self.emit('label', None, None, start)
        cond = self.expr(node.children[0].children[0])
        self.emit('if_false', cond, None, end)
        self.statement(node.children[1])
        self.emit('goto', None, None, start)
        self.emit('label', None, None, end)

    def stmt_For(self, node: ASTNode):
        parts = {child.kind: child for child in node.children}
        self.scopes.append({})                      # el 'for' abre su propio ámbito
        if 'Inicio' in parts:
            initial = parts['Inicio'].children[0]
            if initial.kind == 'Declaracion':
                self.stmt_Declaracion(initial)
            else:
                self.expression_statement(initial)
        start, end = self.new_label(), self.new_label()
        self.emit('label', None, None, start)
        if 'Condicion' in parts:
            cond = self.expr(parts['Condicion'].children[0])
            self.emit('if_false', cond, None, end)
        self.statement(node.children[-1])
        if 'Actualizacion' in parts:
            self.expression_statement(parts['Actualizacion'].children[0])
        self.emit('goto', None, None, start)
        self.emit('label', None, None, end)
        self.scopes.pop()

    def stmt_Return(self, node: ASTNode):
        if not node.children:
            self.emit('return')
            return
        value_node = node.children[0]
        value = self.convert(self.expr(value_node), value_node.type, self.current_return_type)
        self.emit('return', value)

    # ---------- expresiones: retornan el operando que tiene el resultado ----------
    def expr(self, node: ASTNode) -> str:
        method = getattr(self, f"expr_{node.kind}", None)
        if method is None:
            raise NotImplementedError(f"expresión no soportada: {node.kind}")
        return method(node)

    def expr_Entero(self, node: ASTNode) -> str:
        return node.value

    expr_Flotante = expr_Entero

    def expr_Cadena(self, node: ASTNode) -> str:
        return f'"{node.value}"'

    def expr_Identificador(self, node: ASTNode) -> str:
        return self.resolve(node.value)

    def expr_Asignacion(self, node: ASTNode) -> str:
        value_node = node.children[0]
        value = self.convert(self.expr(value_node), value_node.type, node.type)
        target = self.resolve(node.value)
        self.emit('=', value, None, target)
        return target

    def expr_OpUnaria(self, node: ASTNode) -> str:
        operand = self.expr(node.children[0])
        t = self.new_temp(node.type)
        self.emit('neg', operand, None, t)
        return t

    def expr_OpBinaria(self, node: ASTNode) -> str:
        left_node, right_node = node.children
        left = self.snapshot(self.expr(left_node), left_node.type)
        right = self.expr(right_node)
        folded = self.fold(node.value, left, right, node.type)
        if folded is not None:
            return folded
        # operación mixta (aritmética o comparación): el operando int pasa a float
        if 'float' in (left_node.type, right_node.type) and 'string' not in (left_node.type, right_node.type):
            left = self.convert(left, left_node.type, 'float')
            right = self.convert(right, right_node.type, 'float')
        t = self.new_temp(node.type)
        self.emit(node.value, left, right, t)
        return t

    def expr_Llamada(self, node: ASTNode) -> str:
        return self.call(node, want_result=True)

    def call(self, node: ASTNode, want_result: bool) -> Optional[str]:
        name = node.value
        expected = None
        if name in self.functions:
            expected = [p.detalle for p in self.functions[name].children[0].children]
        arguments = []
        for i, argument in enumerate(node.children):            # se evalúan TODOS primero
            operand = self.expr(argument)
            if expected is not None:
                operand = self.convert(operand, argument.type, expected[i])
            arguments.append(self.snapshot(operand, expected[i] if expected is not None else argument.type))
        for operand in arguments:
            self.emit('param', operand)
        return_type = self.return_types.get(name, 'void')
        result = self.new_temp(return_type) if want_result and return_type != 'void' else None
        self.emit('call', name, str(len(arguments)), result)
        return result

    # ---------- extra: plegado de constantes ----------
    def fold(self, op: str, a: str, b: str, type_: str) -> Optional[str]:
        """Calcula `a op b` en compilación cuando ambos son literales numéricos sin signo.
        No pliega la división entre cero ni los resultados negativos o fuera de 32 bits."""
        if not (self.fold_constants and a[0].isdigit() and b[0].isdigit()):
            return None
        x = float(a) if '.' in a else int(a)
        y = float(b) if '.' in b else int(b)
        if op in COMPARISON_OPS:
            return str(int({'<': x < y, '>': x > y, '<=': x <= y,
                            '>=': x >= y, '==': x == y, '!=': x != y}[op]))
        if op == '/' and y == 0:
            return None
        if type_ == 'int':
            result = {'+': x + y, '-': x - y, '*': x * y, '/': int(x / y) if y else 0}[op]
            return str(result) if 0 <= result <= INT_MAX else None
        result = float({'+': x + y, '-': x - y, '*': x * y, '/': x / y if y else 0}[op])
        text = repr(result)
        return text if result >= 0 and 'e' not in text and 'inf' not in text else None


def format_code(code: List[Quad]) -> str:
    """Código de tres direcciones numerado; el cuerpo de las funciones va con sangría."""
    lines, inside = [], False
    for i, q in enumerate(code):
        if q.op == 'func':
            inside = True
        indent = "" if q.op in ('func', 'end_func', 'label') or not inside else "    "
        lines.append(f"{i:>4}: {indent}{q}")
        if q.op == 'end_func':
            inside = False
    return "\n".join(lines)


def format_quads(code: List[Quad]) -> str:
    """Tabla de cuádruplos: # | op | arg1 | arg2 | resultado."""
    rows = [(str(i), q.op, q.arg1 or "", q.arg2 or "", q.result or "") for i, q in enumerate(code)]
    headers = ("#", "op", "arg1", "arg2", "resultado")
    widths = [max([len(h)] + [len(r[c]) for r in rows]) for c, h in enumerate(headers)]
    fmt = lambda r: " | ".join(v.ljust(w) for v, w in zip(r, widths)).rstrip()
    return "\n".join([fmt(headers), "-+-".join("-" * w for w in widths)] + [fmt(r) for r in rows])
