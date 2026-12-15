# yaml-crush

A YAML subset parser and emitter written in pure Crush, packaged as a capsule.
Zero capabilities: it only touches the standard library, so it runs anywhere
Crush runs.

## API

```crush
import yaml { parse, parse_all, emit, emit_all }

let doc = parse("name: CI\njobs:\n  test:\n    runs-on: ubuntu-latest\n")
print(doc["jobs"]["test"]["runs-on"])   // ubuntu-latest

let docs = parse_all("---\na: 1\n---\nb: 2\n")   // one value per document
print(emit(doc))                                   // block YAML back out
print(emit_all(docs))                              // all documents, --- separated
```

- `parse(text)` -> the first document as a Crush value (map / array / string / int / float / bool / null)
- `parse_all(text)` -> an array of documents, split on `---` / `...`
- `emit(value)` -> block YAML. A real emitter: it walks the value and decides
  each node's shape by probing its JSON projection (the type_of-free scheme --
  source has no runtime type introspection). Keys and scalars stay plain when
  unambiguous and are double-quoted otherwise, so `parse(emit(v)) == v`.
- `emit_all(docs)` -> every document, separated by `---`.

## Supported

- comments (`#`), blank lines
- block mappings and sequences, nested by indentation
- sequence items that are scalars, mappings, or nested sequences (`- key: v`, `- - x`)
- plain, single-quoted (`''` escape) and double-quoted scalars (`\n \t \r \" \\ \/`)
- multi-line plain scalars (folded with spaces, indented continuations)
- flow collections: `[a, b]`, `{k: v}`, nested
- block scalars `|`, `>` with `-` / `+` chomping and indentation indicators
  (`|2`), in mapping and sequence context
- scalar typing: `null`/`~`, `true`/`false` (and capitalized forms), integers, floats
- anchors (`&a`), aliases (`*a`) and merge keys (`<<: *a` or `<<: [*a, *b]`) in
  both block and flow context; earlier mappings in a merge sequence win
- standard tags `!!str !!int !!float !!bool !!null` (coerce); custom tags are a
  documented no-op
- multiple documents

## Not supported (yet)

- complex keys (`? key`), directives (`%YAML`), and preserving custom tags
- timestamps stay strings
- full YAML 1.2 resolution rules (e.g. `yes`/`on` are strings, not booleans)

## Tests

```sh
./run-tests.sh
```

The suite covers the parser's own cases plus emitter round-trips;
`tests/check_real.crush` additionally parses real-world YAML (the GitHub workflows
of the crush-ast and capsules-hub repos), round-trips it through the emitter and
counts exact matches. It needs `--fs --fs-root <dir>` and is wired into
`run-tests.sh` when those checkouts sit next to this one (`PROJECTS=`).

## License

MIT OR Apache-2.0, at your option. See LICENSE-MIT and LICENSE-APACHE.
