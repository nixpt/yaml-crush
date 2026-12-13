# yaml-crush

A YAML subset parser written in pure Crush, packaged as a capsule. Zero capabilities:
it only touches the standard library, so it runs anywhere Crush runs.

## API

```crush
import yaml { parse, parse_all, emit }

let doc = parse("name: CI\njobs:\n  test:\n    runs-on: ubuntu-latest\n")
print(doc["jobs"]["test"]["runs-on"])   // ubuntu-latest

let docs = parse_all("---\na: 1\n---\nb: 2\n")   // one value per document
print(emit(doc))                                   // block YAML back out
```

- `parse(text)` -> the first document as a Crush value (map / array / string / int / float / bool / null)
- `parse_all(text)` -> an array of documents, split on `---` / `...`
- `emit(value)` -> block YAML. It formats `json.stringify(value)` as YAML, so scalars and
  keys come out JSON-quoted (valid YAML) and any value JSON can serialize can be emitted.

## Supported

- comments (`#`), blank lines
- block mappings and sequences, nested by indentation
- sequence items that are scalars, mappings, or nested sequences (`- key: v`, `- - x`)
- plain, single-quoted (`''` escape) and double-quoted scalars (`\n \t \r \" \\ \/`)
- flow collections: `[a, b]`, `{k: v}`, nested
- block scalars `|`, `>` with `-` / `+` chomping
- scalar typing: `null`/`~`, `true`/`false` (and capitalized forms), integers, floats
- anchors (`&a`), aliases (`*a`) and merge keys (`<<: *a`) in block context
- multiple documents

## Not supported (yet)

- anchors / aliases inside flow collections, and merging a sequence of mappings
- tags (`!!str`), complex keys (`? key`), multi-line plain scalars
- block scalar indentation indicators (`|2`)
- timestamps stay strings

## Tests

```sh
./run-tests.sh
```

The suite covers the parser's own cases; `tests/check_real.crush` additionally parses real
fleet YAML files (GitHub workflows, identity bindings) and needs `--fs --fs-root <dir>`.
