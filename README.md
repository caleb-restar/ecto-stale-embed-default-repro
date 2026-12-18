# Stale `embeds_one` default after an incremental build

**Disclaimer**
This content, and the example reproduction code provided, are generated using Claude Opus 5.5 (medium thinking).
The underlying issue is one that the author encountered and confirmed during normal work.

With `embeds_one ..., defaults_to_struct: true`, a schema's default embed goes stale when the embedded
schema changes an embed's module and the parent is not recompiled. A full build of the same code works.

Tested with Elixir 1.20.5 / OTP 29.1.1 and Ecto 3.15.0.

## Run it

```bash
./repro.sh
```

The script:

1. Compiles the "before" state: `ModuleA` embeds `EmbeddedModuleA`, and `EmbeddedModuleA.embedded_b` is an
   `EmbeddedModuleB`.
2. Changes only `EmbeddedModuleA`, so `embedded_b` becomes a new `EmbeddedModuleC`, which has an extra
   `field_b`. `module_a.ex` is not touched.
3. Builds incrementally (`mix compile`). Mix recompiles `EmbeddedModuleA` but not `ModuleA`.
4. Casts `%ModuleA{}` with `%{embedded_a: %{embedded_b: %{field_a: true}}}`, which raises.
5. Runs `mix compile --force` on the same code, and the same cast succeeds.

It exits 0 when it reproduces the problem.

## Output

```
%Repro.EmbeddedModuleA{}.embedded_b:         %Repro.EmbeddedModuleC{field_a: false, field_b: nil}
%Repro.ModuleA{}.embedded_a.embedded_b:      %Repro.EmbeddedModuleB{field_a: false}
FAIL: ** (ArgumentError) unknown field `:field_b` given to cast. ...
```

`%EmbeddedModuleA{}` has the new default, but `%ModuleA{}` still holds an `%EmbeddedModuleA{}` whose
`embedded_b` is the old `%EmbeddedModuleB{}`.

## Why

`defaults_to_struct: true` reads the embedded schema at compile time to build the default
(`schema.__schema__(:loaded)` in `Ecto.Schema.__embeds_one__/4`). But Ecto expands the embed's module alias
with `function: {:__schema__, 2}`, so the compiler records a runtime dependency only. `mix xref graph
--source lib/module_a.ex` shows the edge to `embedded_module_a.ex` without a `(compile)` label.

So `ModuleA`'s default is a snapshot of `EmbeddedModuleA` from the last time `module_a.ex` compiled.
Incremental builds don't refresh it when `EmbeddedModuleA` changes.

Adding a field to an embedded schema mostly gets away with this, because a stale default only lacks the new key.
Changing an embed's module does not: the old struct reaches the new schema's changeset. The exact error depends
on the code path. Here it's `cast/4` rejecting the new field. Through an ExMachina factory it shows up as
`expected changeset data to be a EmbeddedModuleC struct, got %{__struct__: EmbeddedModuleB, ...}` from
`Ecto.Changeset.Relation`.
