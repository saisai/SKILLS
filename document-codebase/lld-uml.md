# Class relationships, design principles, and UML

Read this when the user asks for low-level class relationships, DRY, YAGNI, KISS, SOLID, or a UML diagram. Facts come from the current tree. "Class" means the type the language uses: class, struct, interface, or trait. Skip a figure the code does not support, and say so in one sentence.

Update an existing page when one already covers that topic. Otherwise use the paths below. Cross-link the pages at the top. Link each written page from `docs/architecture.md`.

| Ask | Page |
|-----|------|
| Class relationships | `docs/lld-class-relationships.md` |
| Design principles | `docs/design-principles.md` |
| UML, or any named UML diagram | `docs/uml.md` |
| LLD as well | also `docs/lld.md` (the low-level design playbook in [reference.md](reference.md)) |

## Class relationships

**Read first:** types on the main path, fields that store another type, who calls the constructor, function parameters that take another type but do not store it.

**Page:** `docs/lld-class-relationships.md`. What these relationships are **in this project**. Not an OOP textbook.

**Kinds.** Assign a kind only from evidence in the code:

| Kind | Evidence | Mermaid |
|------|----------|---------|
| Association | A field refers to another type. Both can exist without the other. Neither creates nor destroys the other. | `Owner --> Other : field` |
| Aggregation | The owner holds a collection or pointer of parts created elsewhere. Parts are shared or outlive the owner. | `Owner o-- Part : field` |
| Composition | The owner creates the part, the part is not shared, and the part ends with the owner. A value field the owner constructs is composition. A pool, client, or connection the process injects is not. | `Owner *-- Part : field` |
| Dependency | A parameter, return, or local use. No stored field. | `Caller ..> Callee : function` |

Inheritance and interface realization, when the language has them: `<|--` and `<|..`. Document them in the same table. They are not a substitute for the four kinds above.

**Document:**

- One `classDiagram` of the main-path types with those arrows and the real field or function on the label.
- A table: from, to, kind, evidence (field or function, file).
- One sentence on what this page does not claim (imports alone are not composition).

**Do not:** relabel every import, or invent a part the constructor never builds.

## Design principles

**Read first:** duplicated helpers, parameters and exports nothing calls, the smallest module that does the job, interfaces and their implementers, constructors that receive an abstraction.

**Page:** `docs/design-principles.md`. Where **this** tree follows a principle, and where it does not. A principle with no example gets one sentence and no picture.

### DRY, YAGNI, KISS

One table:

| Principle | Where the code does this | Where it does not |
|-----------|--------------------------|-------------------|
| DRY | shared helper, file | the repeated block, or "not visible" |
| YAGNI | no unused feature on this path | unused parameter, export, or flag, or "not visible" |
| KISS | the small type that does one job | the extra layer, or "not visible" |

### SOLID with pictures

One Mermaid figure per principle this repo illustrates. Labels are real type names.

| Principle | Picture |
|-----------|---------|
| Single responsibility | `flowchart LR`: the type, the one job it owns, the neighbor that owns the rest |
| Open/closed | `classDiagram`: the extension point, and the type you add without editing the caller |
| Liskov substitution | `classDiagram`: the interface and the implementers a caller can swap |
| Interface segregation | `classDiagram`: the small interface and the methods the caller actually uses |
| Dependency inversion | `flowchart LR`: high-level type → abstraction ← adapter. The arrow points at the abstraction |

### SOLID with code

Under each picture, cite the type or function from the file. A few lines that show the principle. Do not rewrite the principle as new sample code. Do not paste the whole file.

## UML

**Page:** `docs/uml.md`, with one section per diagram the user named. If they said "UML" without a list, write all five sections below. If they named one, write that section only.

Draw a sequence or state figure once. If `docs/lld.md` already has that figure for the same path, the UML section links to it and does not redraw it. If the user asked only for UML, the figure lives on `docs/uml.md`.

Each section: what the diagram shows in this repo, the figure, one sentence on how to read it.

### Class diagram

`classDiagram` of the main-path types. Use the arrows and labels from the class-relationships page. When that page exists, link its table instead of copying it.

### Use case diagram

Actors and use cases the routes, commands, or screens actually offer. Mermaid has no use-case glyph:

```mermaid
flowchart LR
  actor((ActorName))
  actor --> uc([Verb from a real handler])
```

One node per handler, command, or screen. No use case without one of those.

### Sequence diagram

`sequenceDiagram` of one real request or job. Participants are types or processes from this repo. Messages are real function or store calls.

### Activity diagram

`flowchart TD` of the decisions on that same path. Diamonds are guards the function checks. Skip a branch the code does not have.

### State machine diagram

`stateDiagram-v2` when a status enum or lifecycle exists. Name the enum and the function that changes it. If there is no status, say so and do not invent states.

## How to change

1. Change the type, field, or transition in the source the diagram names.
2. Update the figure and the evidence table on the same page.
3. If LLD and UML share a figure, update the page that owns it and leave the link.
