# Formal Verification of P02 with LPTP: Experiment Report

## 1. Problem Statement

P02: Find the last but one element of a list. The predicate
`my_last_but_one(X, L)` unifies `X` with the last but one element of `L`, or
fails if `L` has fewer than two elements.

## 2. Prolog Code

```prolog
my_last_but_one(X, [X, _Y]).
my_last_but_one(X, [_Y | L]) :- my_last_but_one(X, L).
```

Two clauses: a base case on a two-element list, and a recursive case that
skips the head. The head-only variable is named (`_Y`) rather than anonymous,
so the ground representation has no existential variables (`[x,y]/0`,
`[x,y,l]/0`).

The clause heads overlap: on `[a,b]` both clauses match, and the second one
then fails on `[b]`. This overlap is what makes uniqueness harder than in
P01 (see §5).

## 3. Properties Proved

Ten lemmas/theorems were formally verified. They use only `lib/list/list`.

### 3.1 Termination (`my_last_but_one:termination`)

```
all [x,l]: succeeds list(?l) => terminates my_last_but_one(?x,?l)
```

Induction on `succeeds list(?l)`, curried over `x`. Both steps are closed by
`by completion`. The proof is identical in shape to P01.

### 3.2 Type Preservation (`my_last_but_one:types`)

```
all [x,l]: succeeds my_last_but_one(?x,?l) => succeeds list(?l)
```

Induction on success. Base: build `list([?x,?y])` from `list([])` and
`list([?y])`. Step: the IH gives `list(L)`, hence `list([Y|L])`.

### 3.3 Groundness (`my_last_but_one:ground`)

```
all [x,l]: succeeds my_last_but_one(?x,?l) & gr(?l) => gr(?x)
```

Induction on success, curried as `gr(?l) => gr(?x)`. `gr_intro_variable`
extracts `gr(?x)` from `gr([?x,?y])` (base) and `gr(?l)` from `gr([?y|?l])`
(step).

### 3.4 Membership (`my_last_but_one:member`)

```
all [x,l]: succeeds my_last_but_one(?x,?l) => succeeds member(?x,?l)
```

Induction on success. Base: `member(X,[X,Y])` directly. Step: the IH and the
recursive clause of `member`.

### 3.5 Uniqueness (`my_last_but_one:uniqueness`)

```
all [x,l]: succeeds my_last_but_one(?x,?l) =>
  (all w: succeeds my_last_but_one(?w,?l) => ?x = ?w)
```

Induction on the first success, with the second call unfolded by completion
in each step:

- **Base** (`L = [X,Y]`): completion of `my_last_but_one(?w,[?x,?y])` gives
  `?w = ?x \/ succeeds my_last_but_one(?w,[?y])`. The second branch is closed
  by *two* nested completions: `[?y]` matches only clause 2, which yields
  `my_last_but_one(?w,[])`, which matches nothing, so `ff`.
- **Step** (`L = [Y|L']`): completion of `my_last_but_one(?w,[?y|?l])` gives
  `(ex v: ?w = ?y & ?l = [?v]) \/ succeeds my_last_but_one(?w,?l)`. In the
  first branch, the IH premise `my_last_but_one(?x,?l)` becomes
  `my_last_but_one(?x,[?v])`, refuted by the same double completion. The
  second branch is the IH.

### 3.6 Existence, auxiliary (`my_last_but_one:existence:aux`)

```
all [z1,z2,l]: succeeds list(?l) =>
  (ex x: succeeds my_last_but_one(?x,[?z1,?z2|?l]))
```

Induction on `list(?l)`, curried over both `z1` and `z2`. The step
instantiates the IH with `z1 := z2, z2 := y` to get a witness for
`[?z2,?y|?l]`, then adds `?z1` in front with clause 2.

### 3.7 Existence (`my_last_but_one:existence`)

```
all l: succeeds list(?l) & ?l <> [] & (all y: ?l <> [?y]) =>
  (ex x: succeeds my_last_but_one(?x,?l))
```

No induction. Two nested `def succeeds list(...) by completion` unfoldings.
The `[]` case contradicts `?l <> []`. The singleton case contradicts the
instance `?l <> [?z1]` of the universal hypothesis. The case
`[?z1,?z2|?l2]` delegates to the auxiliary lemma.

### 3.8 Append characterization, forward (`my_last_but_one:append`)

```
all [x,l]: succeeds my_last_but_one(?x,?l) =>
  (ex [l1,w]: succeeds append(?l1,[?x,?w],?l))
```

Induction on success. Base witness: `L1 = [], W = Y`. Step: eliminate the
two-variable existential with `exist([l1,w], ...)`, and use the witness
`[Y|L1], W`. The existential uses `w`, not `y`, to avoid shadowing the step
variable `y`.

### 3.9 Append characterization, converse auxiliary (`my_last_but_one:append:converse:aux`)

```
all [x,w,l1,l]: succeeds list(?l1) & succeeds append(?l1,[?x,?w],?l) =>
  succeeds my_last_but_one(?x,?l)
```

Induction on `list(?l1)`. Base: completion of `append([],[X,W],L)` gives
`L = [X,W]`, which is clause 1. Step: completion gives `L = [Z|L3]` with
`append(L1',[X,W],L3)`. The IH and clause 2 finish it.

### 3.10 Append characterization, converse (`my_last_but_one:append:converse`)

```
all [x,w,l1,l]: succeeds append(?l1,[?x,?w],?l) =>
  succeeds my_last_but_one(?x,?l)
```

No induction. Obtain `list(?l1)` from `append:types:1`, then apply 3.9.

Together, 3.8 and 3.10 give the full specification:
`my_last_but_one(X, L)` holds if and only if `L = L1 ++ [X, W]` for some
`L1` and `W`.

## 4. Statistics

| Metric | Value |
|--------|-------|
| Lines in `p02.pl` | 3 |
| Lines in `p02.gr` | 8 |
| Lines in `p02.pr` | 313 |
| Lines in `p02_test.pl` | 102 (26 checks, all OK) |
| Lemmas/theorems | 10 (6 lemmas, 4 theorems) |
| Proof-to-code ratio | 104:1 |
| Errors on first attempt | 0 |

## 5. Difficulties and Lessons Learned

### LPTP must run under `swipl --traditional`

The installed binary is a SWI-Prolog `.qlf`. Without `--traditional`, SWI-Prolog 7+
treats `[]` as a reserved constant distinct from the atom `[]`. LPTP then
fails with `name/2: Type error: 'atomic' expected, found '[]'` on any proof
that touches lists. This includes the already-verified P01, which reports
errors on 5 of its 10 lemmas while still printing `p01 o.k.`. The working
command is:

```
printf "io__exec_file('tmp/p02.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf 2>&1
```

`src/prolog/swi.pl` documents this, but neither `CLAUDE.md` nor
`lptp-reference.md` did.

### "o.k." is not a success indicator by itself

LPTP prints `! LPTP-Message: <module> o.k.` even when lemmas fail. Always grep
for `LPTP-Error`. As a sanity check, a deliberately false step
(`succeeds member(?x,[?y])`) was injected into a copy of the file and was
correctly rejected.

### Overlapping heads need a double completion to refute

For P01, one completion step reached `my_last(?,[])`. For P02, the dead
branch is `my_last_but_one(?,[?v])`. Refuting it takes two completions,
`[?v]` → `[]` → nothing. LPTP derives the head mismatch `[] = [Y]` of clause
1 automatically, so only the recursive branch has to be stated.

### Completion with a head-only variable yields an existential

Clause 1's `Y` is not determined when the call is `my_last_but_one(?w,[?y|?l])`.
The completion branch is therefore `ex v: ?w = ?y & ?l = [?v]`. LPTP accepted
the bound variable under a different name (`v`), so alpha-renaming is fine.
When the call is `[?x,?y]`, all of the clause's variables are determined, so
no existential appears.

### Reuse of P01's structure

Every P02 proof is a direct adaptation of the corresponding P01 proof. The
only changes were a longer base pattern, an extra curried variable (`z2`,
`w`), and the nested completion in uniqueness. Because the existence and
append proofs were already factored as aux + main in P01, they carried over
unchanged in shape. All ten checked on the first run.
