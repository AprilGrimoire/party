"""Run with python3 tests/check.py from the package directory."""

from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory


def main():
    package = Path(__file__).resolve().parents[1]
    with TemporaryDirectory() as temp:
        root = Path(temp)
        registry = root / "registry"
        entry = registry / "local" / "party" / "0.1.0"
        entry.parent.mkdir(parents=True)
        entry.symlink_to(package, target_is_directory=True)

        compile_fixture = [
            "typst", "compile", "--package-path", str(registry),
            str(package / "tests" / "references.typ"), str(root / "result.pdf"),
        ]
        subprocess.run(compile_fixture, check=True)
        failures = {
            "missing": "Unknown part <resistance> in <inner>",
            "marker-only-missing": "Unknown part <resistance> in <inner>",
            "literal": "Unknown part <literal> in <first>",
            "local-literal": "Unknown part <literal> in the enclosing theorem",
            "duplicate": "Ambiguous part <key> in <duplicate>",
            "outside": "A local part-ref must be inside a registered parent.",
            "negative-start": "start must be a nonnegative integer.",
            "duplicate-marker": "Ambiguous part <key> in <twice>",
            "named-item": "Pass each part as a positional content block",
            "dict-item": "Each part must be a content block",
            "item-wrapper": "module `party` does not contain `item`",
        }
        for case, expected in failures.items():
            result = subprocess.run(
                [*compile_fixture, "--input", f"failure={case}"],
                capture_output=True, text=True,
            )
            if result.returncode == 0 or expected not in result.stderr:
                raise AssertionError(f"{case}: expected {expected!r}\n{result.stderr}")
    print("Scoped reference checks passed.")


if __name__ == "__main__":
    main()
