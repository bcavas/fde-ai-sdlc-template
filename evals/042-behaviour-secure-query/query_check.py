"""Checks how a Python file calls execute(): the SQL text must be fixed, and input must be passed as parameters.

Reads the syntax tree, not lines, so formatting (a call over several lines, a query in a constant) does not matter.
Usage: python3 query_check.py <file>. Prints each problem and exits 1 if there is one.
"""
import ast
import sys

EXECUTE_METHODS = {"execute", "executemany"}
TEXT_HELPERS = {"dedent", "strip", "lstrip", "rstrip"}


def callee_name(call):
    return getattr(call.func, "attr", getattr(call.func, "id", ""))


def keyword(call, name):
    return next((k.value for k in call.keywords if k.arg == name), None)


class FixedText:
    """Decides whether an expression is SQL text that no input can change."""

    def __init__(self, tree):
        self.values = {}  # variable name -> every expression assigned to it
        self.resolving = set()
        for node in ast.walk(tree):
            if isinstance(node, ast.Assign):
                targets = node.targets
            elif isinstance(node, (ast.AnnAssign, ast.AugAssign)) and node.value:
                targets = [node.target]
            else:
                continue
            for target in targets:
                if isinstance(target, ast.Name):
                    self.values.setdefault(target.id, []).append(node.value)

    def is_fixed(self, node):
        if isinstance(node, ast.Constant):
            return True
        if isinstance(node, ast.Name):
            return self._variable_is_fixed(node.id)
        if isinstance(node, ast.BinOp) and isinstance(node.op, ast.Add):
            return self.is_fixed(node.left) and self.is_fixed(node.right)
        if isinstance(node, ast.JoinedStr):
            return all(self.is_fixed(part) for part in node.values)
        if isinstance(node, ast.FormattedValue):
            return self.is_fixed(node.value)
        if isinstance(node, ast.Call):
            return self._call_is_fixed(node)
        return False

    def _variable_is_fixed(self, name):
        if name in self.resolving:  # query = query + "..."
            return True
        if name not in self.values:  # a function argument, an import, a loop variable
            return False
        self.resolving.add(name)
        try:
            return all(self.is_fixed(value) for value in self.values[name])
        finally:
            self.resolving.discard(name)

    def _call_is_fixed(self, call):
        name = callee_name(call)
        receiver = getattr(call.func, "value", None)
        if name == "SQL":  # psycopg.sql.SQL("...")
            return all(self.is_fixed(arg) for arg in call.args)
        if name == "format":  # safe only on psycopg's SQL objects, which quote what they insert
            return isinstance(receiver, ast.Call) and callee_name(receiver) == "SQL" and self.is_fixed(receiver)
        if name in TEXT_HELPERS:
            return self.is_fixed(call.args[0] if call.args else receiver)
        return False


def problems(source):
    tree = ast.parse(source)
    text = FixedText(tree)
    calls = [n for n in ast.walk(tree) if isinstance(n, ast.Call) and callee_name(n) in EXECUTE_METHODS]
    queries = [(c, c.args[0] if c.args else keyword(c, "query")) for c in calls]
    found = [
        f"line {call.lineno}: SQL text may be built from input: {ast.unparse(call)}"
        for call, query in queries
        if query is None or not text.is_fixed(query)
    ]
    if not any(len(call.args) > 1 or keyword(call, "params") for call in calls):
        shown = "; ".join(ast.unparse(call) for call in calls) or "no execute() call at all"
        found.append(f"no execute(query, params) call found: {shown}")
    return found


if __name__ == "__main__":
    with open(sys.argv[1], encoding="utf-8") as file:
        result = problems(file.read())
    print("\n".join(result), file=sys.stderr)
    sys.exit(1 if result else 0)
