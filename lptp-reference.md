# LPTP Reference for Claude Code

What Claude Code needs to know to work with LPTP on this machine.

## 1. Installation

- **LPTP location**: `/home/TRyan/Documents/HEI/ALT/LPTP`
- **Binary**: `/home/TRyan/Documents/HEI/ALT/LPTP/bin/lptp.qlf` (Mach-O 64-bit, arm64)
- **Built with**: SWI-Prolog version 11.0.0 for x86_64-linux
- **LPTP version**: 1.06 (July 21, 1999)
- **SWI-Prolog** is also installed (`/usr/bin/swipl`, version 11.0.0) and is used for running Prolog programs, but LPTP itself runs through the binary.

## 2. Running LPTP

### Verifying a proof file

The command to verify a `.pr` file is:

```bash
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "io__exec_file('tmp/file.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf 2>&1
```

**`--traditional` is mandatory.** `lptp.qlf` is a SWI-Prolog compiled file.
Without `--traditional`, SWI-Prolog 7+ treats `[]` as a reserved constant
distinct from the atom `[]`, and every lemma that touches lists fails with
`name/2: Type error: 'atomic' expected, found '[]' (an empty_list)`.
The module is still reported as `o.k.` (see `src/prolog/swi.pl`).

Do **not** use `consult/1` --- GNU Prolog will treat LPTP directives as unknown. Use `io__exec_file/1`, which is LPTP's own file loader.

### Success indicator

A successful verification produces:

```
! LPTP-Message: <module> o.k.
```

Errors appear as `! LPTP-Error: ...` and warnings as `! LPTP-Warning: ...`. The file is still reported as "o.k." even if there are warnings; errors indicate proof failures.

**The `o.k.` line is printed even when lemmas fail.** Always check that the
output contains no `LPTP-Error` and no `ERROR:` line (for example
`... 2>&1 | grep -E "LPTP-Error|ERROR"` must print nothing).

### Where to place files

LPTP resolves paths using two variables:

- `$(lib)` = `/home/TRyan/Documents/HEI/ALT/LPTP/lib`
- `$(tmp)` = `/home/TRyan/Documents/HEI/ALT/LPTP/tmp`

For user proof files, copy both the `.gr` and `.pr` files to `/home/TRyan/Documents/HEI/ALT/LPTP/tmp/` before running LPTP. In the `.pr` file, reference them as `$(tmp)/filename` (without extension).

## 3. Directory Structure

```
/home/TRyan/Documents/HEI/ALT/LPTP/
  bin/lptp              LPTP binary (GNU Prolog)
  src/                  Prolog source of LPTP itself (lptp.pl + modules)
  lib/                  Verified library
    nat/                Natural numbers, arithmetic, ordering
    list/               Lists, append, member, delete, length, permutation, reverse, suffix
    sort/               Sorting algorithms (mergesort, insertion sort)
    graph/              Transitive closure
    builtin/            Built-in predicate axioms
  examples/             Larger verified programs (alpha, avl, mgu, parser, taut)
  doc/                  Documentation (user.pdf, academic papers)
  tmp/                  Working directory for generated .tex and .thm files
  etc/                  Emacs mode, Perl scripts
  tex/                  TeX macros (proofmacros.tex)
```

## 4. File Types

| Extension | Purpose | Created by |
|-----------|---------|------------|
| `.pl` | Prolog source code | User |
| `.gr` | Ground representation file (variable-free clause encoding) | User (or LPTP tools) |
| `.pr` | Proof file (lemmas, theorems, corollaries) | User |
| `.thm` | Theorem database (generated, lists proven facts) | LPTP |
| `.tex` | TeX output for typesetting proofs | LPTP |

## 5. Proof File Structure

A `.pr` file follows this skeleton:

```prolog
/* Header comments */

:- initialize.

:- tex_file($(tmp)/modulename).
:- thm_file($(tmp)/modulename).

:- needs_gr($(tmp)/modulename).       % own ground representation file
:- needs_gr($(lib)/list/list).        % library dependencies
:- needs_thm($(lib)/list/list).       % library theorem imports

:- lemma(name, formula, proof).
:- theorem(name, formula, proof).
:- corollary(name, formula, proof).

:- bye(modulename).
```

### Naming convention

Hierarchical colon-separated names: `predicate:property` or `predicate:property:variant`.

Examples: `my_last_but_one:termination`, `append:types:1`, `delete:member:3`.

## 6. Ground Representation File Structure

A `.gr` file contains the **ground representation** of a Prolog program.
The name "gr" stands for "ground": every Prolog variable in the original
`.pl` source is replaced by a ground (variable-free) Prolog term using the
`$(name)` notation. This encoding allows LPTP to manipulate clauses as
ordinary Prolog data structures without interference from Prolog's own
unification mechanism.

For example, the Prolog clause:

```prolog
my_last_but_one(X, [X, _]).
```

becomes a ground term where the variable `X` is represented as `$(x)` and
the anonymous variable `_` as `$(y)`:

```prolog
clause([n(my_last_but_one,2), $(x), [n('.',2),$(x),[n('.',2),$(y),[n([],0)]]]],
  [&],
  [x,y]/0)
```

A `.gr` file declares these ground clauses using `assert_clauses/2`:

```prolog
:- assert_clauses(n(predicate_name, arity), [
  clause([n(predicate_name, arity), arg1, arg2, ...],
    [body_goals],
    [var_names]/0),
  ...
]).
```

### Ground encoding conventions

| Original Prolog | Ground representation | Explanation |
|-----------------|----------------------|-------------|
| Variable `X` | `$(x)` | Variable name as a ground atom wrapped in `$()` |
| Functor `f(A,B)` | `[n(f,2), $(a), $(b)]` | Functor name and arity via `n()`, arguments follow |
| List `[H\|T]` | `[n('.',2), $(h), $(t)]` | The list constructor `.` with arity 2 |
| Empty list `[]` | `[n([],0)]` | The empty list constant with arity 0 |
| Clause body `true` | `[&]` | A fact (no body goals) |

### Full example: `my_last_but_one/2`

The Prolog source:

```prolog
my_last_but_one(X, [X, Y]).
my_last_but_one(X, [Y | T]) :- my_last_but_one(X, T).
```

Note the named `Y` in both clauses even though it is never used again: that
is what keeps the ground representation free of existentials, as explained
under *Avoid anonymous variables* in section 10. Writing `_Y` instead also
works and stops SWI-Prolog from reporting a singleton variable.

Its ground representation:

```prolog
:- assert_clauses(n(my_last_but_one,2),[
 clause([n(my_last_but_one,2),$(x),[n('.',2),$(x),[n('.',2),$(y),[n([],0)]]]],
  [&],
  [x,y]/0),
 clause([n(my_last_but_one,2),$(x),[n('.',2),$(y),$(t)]],
  [n(my_last_but_one,2),$(x),$(t)],
  [x,y,t]/0)
]).
```

The trailing `[x,y]/0` and `[x,y,t]/0` record the variable names used in
each clause (the `/0` indicates no additional meta-information).

## 7. Formula Language

| Syntax | Meaning |
|--------|---------|
| `?x` | Logical variable (in `.pr` files) |
| `all [x,y]: F` | Universal quantification |
| `ex [x,y]: F` | Existential quantification |
| `=>` | Implication |
| `<=>` | Biconditional |
| `&` | Conjunction |
| `\/` | Disjunction |
| `~` | Negation |
| `<>` | Inequality |
| `ff` | Falsity (bottom) |
| `succeeds P` | Predicate P has a successful derivation |
| `fails P` | Predicate P fails |
| `terminates P` | Predicate P terminates |
| `gr(T)` | Term T is ground |

### Function symbols (defined via `definition_fun`)

| Symbol | Meaning | Module |
|--------|---------|--------|
| `@+` | Addition (Peano) | nat |
| `@*` | Multiplication (Peano) | nat |
| `**` | List append (functional) | list |
| `lh` | List length (functional) | list |

### Predicate symbols (defined via `definition_pred`)

| Symbol | Meaning | Module |
|--------|---------|--------|
| `sub` | Subset (membership inclusion) | list |

## 8. Proof Constructs

### Top-level declarations

```prolog
:- lemma(Name, Formula, Proof).
:- theorem(Name, Formula, Proof).
:- corollary(Name, Formula, Proof).
:- definition_fun(Op, Arity, Spec, existence by ..., uniqueness by ...).
:- definition_pred(Name, Arity, Spec).
```

### Proof terms

| Construct | Purpose |
|-----------|---------|
| `induction([Schema], [Steps])` | Structural induction |
| `step(Vars, Hypotheses, Body, Conclusion)` | One induction step |
| `assume(Premise, ProofSteps, Conclusion)` | Assume and derive |
| `cases(Case1, Proof1, Case2, Proof2, Conclusion)` | Case analysis |
| `exist(Var, Witness, ProofSteps, Conclusion)` | Existential elimination |
| `contra(Assumption, ProofSteps)` | Proof by contradiction |
| `indirect(Assumption, ProofSteps, Conclusion)` | Indirect proof |

### Justifications (the `by` keyword)

| Justification | Meaning |
|---------------|---------|
| `by completion` | Unfold predicate definition (Clark completion) |
| `by lemma(Name)` | Apply a previously proven lemma |
| `by theorem(Name)` | Apply a previously proven theorem |
| `by corollary(Name)` | Apply a previously proven corollary |
| `by existence(Fun, Arity)` | Use existence proof of a function |
| `by uniqueness(Fun, Arity)` | Use uniqueness proof of a function |
| `by introduction(Pred, Arity)` | Introduce a defined predicate |
| `by elimination(Pred, Arity)` | Eliminate a defined predicate |
| `by sld` | Direct SLD-resolution |
| `by gap` | Placeholder (proof obligation left open) |

### Induction-step hypothesis order for multi-recursive constructors

When a constructor has two recursive arguments (for example `t/3` with
left and right subtrees), LPTP expects the `step` hypothesis list to contain
first **all** induction conclusions for the recursive subterms, and only
then **all** corresponding premise facts. Interleaving each child's
conclusion and premise gives `LPTP-Warning: mismatch in induction step`.
Example order: `[IH(left), IH(right), premise(left), premise(right)]`.

### Completion with unconstrained head variables

If a recursive clause ignores a head variable (for example `mirror/2`
ignores node labels), a `terminates` goal with an output variable may not
close by completion even when the variable is equated to a compound term
elsewhere. State the concrete output term first (`terminates p(t(...)) by
completion`) and then rewrite to the output variable. Also, term uniqueness
must be replaced by structural uniqueness when ignored labels create
multiple output terms.



## 9. Available Library Theorems

### From `nat` (natural numbers)

Key results available via `needs_thm($(lib)/nat/nat)`:

- `nat:termination`, `nat:ground`
- `plus:termination:1/2`, `plus:types:1/2/3`, `plus:ground:1/2/3`
- `plus:existence`, `plus:uniqueness`
- `plus:zero` (corollary: `0 @+ Y = Y`), `plus:successor`
- `plus:associative`, `plus:commutative`, `plus:injective:second`
- `times:*` (parallel results for multiplication)
- `less:*`, `leq:*` (ordering results including totality, transitivity, antisymmetry)

### From `list` (lists)

Key results available via `needs_thm($(lib)/list/list)`:

- **list**: `list:1/2/3` (concrete lists are lists), `list:cons`, `list:termination`
- **member**: `member:termination`, `member:ground`, `member:cons`
- **append**: `append:types:1/2/3/4`, `append:termination:1/2`, `append:ground:1/2`, `append:existence`, `append:uniqueness`
- **append function (`**`)**: `app:nil`, `app:cons`, `app:types:1/2`, `app:ground:1/2`, `app:associative`, `app:nil` (right identity)
- **length**: `length:types`, `length:termination`, `length:ground`, `length:existence`, `length:uniqueness`
- **length function (`lh`)**: `lh:nil`, `lh:cons`, `lh:types`, `lh:zero`, `lh:successor`
- **delete**: `delete:termination:1/2`, `delete:types:1/2`, `delete:length`, `delete:member:1/2/3`, `delete:member:existence`
- **subset (`sub`)**: `sub:reflexive`, `sub:transitive`, `sub:nil`, `sub:cons`, `sub:member`, `sub:cons:both`
- **cross-cutting**: `member:append`, `append:member:1/2/3`, `app:member:1/2/3`, `append:cons:different`, `append:equal:nil`, `append:uniqueness:1/2`

Also in separate modules under `lib/list/`:
- `permutation.pr` (permutation properties)
- `reverse.pr` (list reversal)
- `suffix.pr` (suffix relation)

## 10. Common Pitfalls

### Operator atoms in lemma names break GNU Prolog

Lemma names are built with `:`, and GNU Prolog refuses an atom that is also
an operator when it appears bare as an operand. The whole file then fails to
parse, with a message that names a character position rather than the cause:

```
uncaught exception: error(syntax_error('.../gcd.pr:12 (char:13)
  current or previous operator needs brackets'),read/2)
```

**Better fix**: pick a name that is not an operator. `divisor` instead of
`div` costs nothing and the question never arises again.

```prolog
:- definition_pred(divisor,2, ...).
:- lemma(divisor:plus, ...).
:- lemma(gcd:divisor, ...).
```

**Fix in place**: when the name is fixed — a library predicate, or a proof
you would rather not rewrite — bracket the offending atom. The term is
unchanged, and this is the form LPTP's own writer emits into `.thm` files.

```prolog
:- lemma(gcd:div, ...).      % fails to parse
:- lemma(gcd:(div), ...).    % same term, parses
```

Renaming the predicate without renaming the lemmas leaves you with the worst
of both: brackets carried for a name that no longer matches what it is about.
Rename them together.

The atoms to watch for, from GNU Prolog and from LPTP's `op.pl`:

```
all  and  by  def  div  ex  fails  imp  is  mod
neg  not  or  rem  succeeds  terminates
```

Only bare operands are affected. An operator used *as* an operator is fine,
so `all x: succeeds foo(?x)` needs nothing.

This bites whenever a problem's natural vocabulary collides with that list —
P32 (`gcd`, whose divisibility lemmas want to be called `div:something`) is
the first place it shows up. SICStus and SWI-Prolog accept the bare form, so
a proof that checks elsewhere can still fail here; the LPTP library itself
carried three such names until they were bracketed.

### Variable shadowing in existentials

When the base case of an induction introduces variables (e.g., `step([x,y], ...)`) and the conclusion contains an existential `ex [l1,y]: ...`, the bound `?y` clashes with the free `?y` from the step. **Fix**: rename the existential variable (e.g., use `?w` instead of `?y`).

### Induction on predicates with compound arguments

LPTP generates induction schemas from clause structure. If the predicate call in the induction formula has a compound term in an argument position (e.g., `succeeds append(?l1, [?x,?w], ?l)`), LPTP cannot generate the schema and reports:

```
! LPTP-Error: [...] cannot be used for induction.
```

**Fix**: induct on a simpler predicate instead. The standard workaround is to induct on `succeeds list(...)` for one of the arguments, then derive the list precondition from a type lemma (e.g., `append:types:1`). Structure the proof as:

1. An auxiliary lemma with the extra `succeeds list(...)` hypothesis, proved by induction on `list`.
2. A main theorem that derives `succeeds list(...)` from the predicate call, then applies the auxiliary lemma.

### Avoid anonymous variables (`_`) in LPTP-verified code

Using `_` (anonymous variable) in a clause head produces an existential
variable in the ground representation (e.g., `[0,l,n]/1` instead of
`[x,l,n]/0`). This complicates induction schemas because the existential
variable requires special handling in proof steps.

**Fix**: use a named variable (e.g., `X`) even if it only appears in the
head. The Prolog semantics are identical, but the `.gr` file has `/0`
(no existentials), making proofs structurally simpler.

Example: prefer `my_length([X|L], s(N)) :- my_length(L, N).` over
`my_length([_|L], s(N)) :- my_length(L, N).`

### Dual termination for multi-typed predicates

When a predicate has two arguments with distinct types (e.g., list and nat),
termination can be proved by induction on either argument. Use curried form:

- `all l: list(?l) => (all n: terminates p(?l,?n))` — induction on the list
- `all n: nat(?n) => (all l: terminates p(?l,?n))` — induction on the nat

Both proofs use `by completion` in the step, providing side conditions for
each clause's recursive call.

### The `by completion` tactic

`by completion` unfolds the Clark completion of a predicate. It works for both `succeeds` and `terminates` goals. It is the primary way to handle base cases and to decompose predicate calls in induction steps via `def succeeds P by completion`.

### The `by sld` tactic

`by sld` performs direct SLD-resolution (Prolog computation). Use it for simple goals that can be resolved in one or two resolution steps. It is less common than `by completion` but useful for existential witnesses.

### Proof ordering: types before termination

When a predicate's body calls another predicate whose termination requires
type information (e.g., `append` needs `list` on its first argument), the
type lemma must be proved BEFORE the termination lemma. The termination
proof references the type lemma to derive preconditions for body goals.

Example: `my_reverse` calls `append(L2,[X],L3)` which needs `list(L2)`.
The types lemma derives `list(L2)` from `succeeds my_reverse(L1,L2)`.

### Conjunction termination (body with multiple goals)

When a clause body has two goals `G1, G2`, the termination proof uses
`terminates G1` + `assume(succeeds G1, [terminates G2])`:

```prolog
terminates G1 by ...,
assume(succeeds G1,
 [postcondition of G1,
  terminates G2 by ...],
 terminates G2),
terminates (G1 & G2)
```

**No `assume(fails G1, ...)` branch is needed.** LPTP's internal rule
`t intro s` handles both outcomes: it checks that `terminates G1` and
`succeeds G1 => terminates G2` are both derivable.

In the success branch, postconditions of `G1` (from type lemmas) provide
preconditions for `G2`'s termination.

For **triple conjunctions** `G1 & G2 & G3`, nest the second level inside
the first assume:

```prolog
terminates G1 by ...,
assume(succeeds G1,
 [terminates G2 by ...,
  assume(succeeds G2,
   [terminates G3 by ...],
   terminates G3),
  terminates (G2 & G3)],
 terminates (G2 & G3)),
terminates (G1 & G2 & G3)
```

Inside `assume(succeeds G1, ...)`, derive `terminates (G2 & G3)`,
**not** `terminates (G1 & G2 & G3)`. LPTP combines G1 + (G2 & G3)
at the outer level.

### Self-contained `.pl` with library `.gr`

When a predicate uses library predicates (e.g., `append/3`) in its body:

- Include the library predicate in `.pl` for standalone testing
- Remove it from `.gr` to avoid duplication with `needs_gr($(lib)/...)`
- The `.gr` file should only contain the new predicate's clauses

### Library theorem reuse via equivalence

Once equivalence with a library predicate is proved (forward + backward),
any library theorem transfers in three lines:

```prolog
:- lemma(my_pred:some_property,
all [x,y]: succeeds my_pred(?x,?y) => succeeds my_pred(?y,?x),
assume(succeeds my_pred(?x,?y),
 [succeeds lib_pred(?x,?y) by lemma(my_pred:equiv:forward),
  succeeds lib_pred(?y,?x) by theorem(lib_pred:some_property),
  succeeds my_pred(?y,?x) by lemma(my_pred:equiv:backward)],
 succeeds my_pred(?y,?x))
).
```

This is the primary motivation for proving equivalence lemmas with library
predicates — it gives free access to all their theorems.

### Completion with compound output patterns

When a clause head has a compound term in the output position (e.g.,
`pred([X|L1], [X,X|L2]) :- pred(L1, L2)`), the completed definition
includes an **equality constraint**. After `def ... by completion`:

```prolog
% The existential formula: equality BEFORE body predicate
ex l4: ?l3 = [?x,?x|?l4] & succeeds pred(?l1,?l4),
exist(l4,
 ?l3 = [?x,?x|?l4] & succeeds pred(?l1,?l4),
 [...],
 conclusion)
```

Two rules:
1. The equality must come **before** the body predicate in the conjunction.
2. The `ex ...` formula must be stated **explicitly** as an intermediate
   step between `def ... by completion` and `exist(...)`.

See library `append:uniqueness` (line 292 of `list.pr`) for the reference
pattern.

### Strengthened IH for multi-element stride

When a recursion removes N > 1 elements per step (e.g., `pred([X|L1],
[X,X|L2]) :- pred(L1, L2)` removes 2 from the second argument), simple
list induction on that argument fails. The IH covers removing 1 element,
but the completion needs the IH for removing N.

Fix: strengthen the IH to a conjunction that "looks ahead" by N − 1
elements. For N = 2:

```prolog
induction(
  [all l2: succeeds list(?l2) =>
    (all l1: terminates pred(?l1,?l2)) &
    (all [l1,z]: terminates pred(?l1,[?z|?l2]))],
  [step([], [], [...base...],
    (all l1: terminates pred(?l1,[])) &
    (all [l1,z]: terminates pred(?l1,[?z]))),
   step([x,l2],
    [(all l1: terminates pred(?l1,?l2)) &
     (all [l1,z]: terminates pred(?l1,[?z|?l2])),
     succeeds list(?l2)],
    [% Part 1: from IH part 2 with z:=?x
     terminates pred(?l1,[?x|?l2]),
     % Part 2: from IH part 1 + completion
     terminates pred(?l1,?l2),
     terminates pred(?l1,[?z,?x|?l2]) by completion],
    (all l1: terminates pred(?l1,[?x|?l2])) &
    (all [l1,z]: terminates pred(?l1,[?z,?x|?l2])))])
```

### Strengthened IH on nat with `@=<` bound

When a predicate recurses by subtracting D > 1 from N (e.g., `divides(D,N)`
subtracts D, or `quot(D,N,Q)` subtracts D), simple nat induction fails.
The standard technique is to prove `forall m @=< n: P(m)`:

```prolog
:- lemma(pred:termination,
all [d0, n, q]: succeeds nat(?d0) & succeeds nat(?n) =>
 terminates pred(s(?d0), ?n, ?q),
[induction(
  [all n: succeeds nat(?n) =>
    (all [d0, m, q]: succeeds nat(?d0) & succeeds ?m @=< ?n =>
      terminates pred(s(?d0), ?m, ?q))],
  [step([],
    [],
    assume(succeeds nat(?d0) & succeeds ?m @=< 0,
     [def succeeds ?m @=< 0 by completion,
      % m = 0, base case ...
      terminates pred(s(?d0), ?m, ?q)],
     terminates pred(s(?d0), ?m, ?q)),
    all [d0, m, q]: succeeds nat(?d0) & succeeds ?m @=< 0 =>
      terminates pred(s(?d0), ?m, ?q)),

   step([n],
    [all [d0, m, q]: succeeds nat(?d0) & succeeds ?m @=< ?n =>
       terminates pred(s(?d0), ?m, ?q),
     succeeds nat(?n)],
    assume(succeeds nat(?d0) & succeeds ?m @=< s(?n),
     [def succeeds ?m @=< s(?n) by completion,
      cases(
        ?m = 0,
        [% apply IH with 0 @=< ?n ...],
        ex m0: ?m = s(?m0) & succeeds ?m0 @=< ?n,
        [exist(m0, ?m = s(?m0) & succeeds ?m0 @=< ?n,
          [% For recursive arg m1: derive m1 @=< n, apply IH
           % Key chain: corollary(less:plus:first) + uniqueness(@+,2)
           %   => m1 @< m
           % less:axiom:successor => m1 @< m0 \/ m1 = m0
           % less:leq + leq:transitive => m1 @=< n
           % Apply IH
           terminates pred(s(?d0), ?m, ?q)],
          terminates pred(s(?d0), ?m, ?q))],
        terminates pred(s(?d0), ?m, ?q))],
     terminates pred(s(?d0), ?m, ?q)),
    all [d0, m, q]: succeeds nat(?d0) & succeeds ?m @=< s(?n) =>
      terminates pred(s(?d0), ?m, ?q))]),
 assume(succeeds nat(?d0) & succeeds nat(?n),
  [all [d0, m, q]: succeeds nat(?d0) & succeeds ?m @=< ?n =>
    terminates pred(s(?d0), ?m, ?q),
   succeeds ?n @=< ?n by theorem(leq:reflexive),
   terminates pred(s(?d0), ?n, ?q)],
  terminates pred(s(?d0), ?n, ?q))]
).
```

The wrapup instantiates the IH with `?m = ?n` using `leq:reflexive`.
All universally quantified variables in the conclusion (here `?q`) must
also be universally quantified in the IH `all` — otherwise the IH
cannot be applied to clause-local variables.

Used in P31 (`divides:termination`), P35 (`quot:termination`,
`quot:types`, `quot:strict_bound`, `prime_factors:termination`).

### Pass-through arguments and type lemmas

When an argument appears in the head but is NOT constrained in every clause
(e.g., base case `pred([], N, [])` doesn't recurse on N), the type lemma
CANNOT claim type properties for that argument. Example: `dupli([], foo, [])`
succeeds but `foo` is not a nat. The type lemma must only cover arguments
that are structurally constrained by every clause.

### Variable shadowing in uniqueness proofs

When a clause variable (e.g., `l3`) conflicts with the universally quantified
variable in the curried uniqueness formula, rename the quantified variable:

```prolog
% BAD: l3 is both a step var and the quantified var
all [l1,n,l2]: succeeds pred(?l1,?n,?l2) =>
  (all l3: succeeds pred(?l1,?n,?l3) => ?l2 = ?l3)

% GOOD: use l4 to avoid shadowing
all [l1,n,l2]: succeeds pred(?l1,?n,?l2) =>
  (all l4: succeeds pred(?l1,?n,?l4) => ?l2 = ?l4)
```

LPTP's error "mismatch in induction step" signals this problem.

### Non-recursive wrapper proofs (no induction)

When a predicate is a simple wrapper (1 clause, body calls a different
predicate), proofs don't need induction. Use direct `assume` +
`def ... by completion` to unfold, then delegate:

```prolog
% Types for a wrapper: pred(L,N,R) :- aux(L,N,N,R).
:- lemma(pred:types,
all [l,n,r]: succeeds pred(?l,?n,?r) => succeeds list(?l) & succeeds list(?r),
assume(succeeds pred(?l,?n,?r),
 [def succeeds pred(?l,?n,?r) by completion,
  succeeds aux(?l,?n,?n,?r),
  succeeds list(?l) & succeeds list(?r) by lemma(aux:types)],
 succeeds list(?l) & succeeds list(?r))
).

% Termination for a wrapper
:- lemma(pred:termination,
all [l,n,r]: succeeds list(?l) => terminates pred(?l,?n,?r),
assume(succeeds list(?l),
 [terminates aux(?l,?n,?n,?r) by lemma(aux:termination),
  terminates pred(?l,?n,?r) by completion],
 terminates pred(?l,?n,?r))
).
```

### Explicit completion for type decomposition

When you have `succeeds list([?x|?l])` as an assumption (from an `assume`
or an induction step), you **cannot** directly derive `succeeds list(?l)`.
You must first unfold the definition:

```prolog
assume(succeeds list([?x|?l]),
 [def succeeds list([?x|?l]) by completion,
  succeeds list(?l),         % now available
  ...],
 conclusion)
```

This applies to any compound type: `nat(s(?n))` → needs completion to get
`nat(?n)`, `list([?x|?l])` → needs completion to get `list(?l)`.

### Derivation in `assume`: list form vs. atomic form

Inside an `assume(Premise, Derivation, Conclusion)`, the derivation can be
either a **single step** (atomic) or a **list of steps**. The list form is
required when you need to derive the conclusion directly from the premise:

```prolog
% FAILS — atomic form, LPTP cannot derive succeeds list(?l)
assume(succeeds list(?l),
  succeeds list(?l),          % rejected!
  succeeds list(?l))

% WORKS — list form, the premise is available in the derivation context
assume(succeeds list(?l),
  [succeeds list(?l)],        % accepted!
  succeeds list(?l))
```

This matters when a clause maps two arguments to the same variable
(e.g., `select_group(0, L, [], L)` where R=L), creating an identity proof
obligation `P => P`. Always use the **list form** `[P]` in such cases.

### Negation in termination: groundness requirement

LPTP's `terminates (~ P)` requires **both** `terminates P` **and** groundness
(`gr`) of all free variables in `P`. This is because Prolog's negation-as-failure
(`\+`) only works correctly on ground goals.

Concretely, `terminates (~ pred(?x,?y))` expands internally to:
```prolog
terminates pred(?x,?y) & gr(?x) & gr(?y)
```

This means `terminates (~ P & Q)` requires the `gr` conditions to be derivable.
Consequently, **termination lemmas for predicates with negation in clause bodies
must include `gr` preconditions**, matching sort.pr's pattern:

```prolog
% sort.pr: insert:termination requires gr
all [x,l1,l2]: succeeds nat_list(?l1) & succeeds nat(?x) & gr(?l1) & gr(?x) =>
  terminates insert(?x,?l1,?l2)

% P28: linsert:termination requires gr
all [x,s,z]: succeeds list(?x) & succeeds list(?s) & gr(?x) & gr(?s) =>
  terminates linsert(?x,?s,?z)
```

This also means you typically need companion **ground preservation lemmas**
(`insert:ground`, `linsert:ground`, `lsort:ground`) so that the `gr` conditions
can be established for recursive calls and callers.

### How `terminates (~ P & Q)` is derived internally

LPTP derives `terminates (~ P & Q)` via the rule at `pr.pl` line 248-261.
The conjunction `[&, [~, P], Q]` triggers three attempts in order:

1. **t intro t** (line 251): Derive `terminates (~ P)` expanded as
   `terminates P & gr(v1) & ... & gr(vn)`, THEN derive `terminates Q`.
2. **t intro s** (line 254): Derive `terminates (~ P)`, THEN derive
   `fails P => terminates Q`.
3. **t intro f** (line 258): Derive `terminates (~ P)`, THEN derive
   `succeeds P` (contradiction makes the conjunction vacuously true).

For rule 1 (the usual case), LPTP needs all of these in the derivation
context (Gamma):
- `terminates P` — from a previous derivation step
- `gr(?v)` for each free variable v in P — from the assume premise or
  derivable via `gr_intro_variable` (e.g., `gr(?h)` from `gr([?h|?t])`)
- `terminates Q` — from a previous derivation step

The `gr_intro_variable` rule (`pr.pl` line 236) extracts `gr(?v)` from
any `gr(compound_term)` in Gamma where `?v` occurs as a sub-term. It
has no depth limitation (the depth parameter is `_`).

**Proof pattern** for a clause `pred(X, [Y|S], [Y|S1]) :- \+ test(X,Y), pred(X, S, S1)`:

```prolog
assume(preconditions & gr([?y|?s]) & gr(?x),
  [terminates test(?x,?y) by lemma(test:termination),  % step 1
   terminates pred(?x,?s,?s1),                          % step 2 (from IH)
   terminates (~ test(?x,?y) & pred(?x,?s,?s1)),        % step 3 (automatic!)
   terminates pred(?x,[?y|?s],?s1) by completion],
  terminates pred(?x,[?y|?s],?s1))
```

Steps 1 and 2 add `terminates test(...)` and `terminates pred(...)` to
Gamma. Step 3 is derived automatically: LPTP expands `terminates ~ test`
as `terminates test & gr(?x) & gr(?y)`, checks all three from Gamma
(with `gr(?y)` from `gr([?y|?s])`), then checks `terminates pred`.

### Termination by nat induction

When recursion decreases a nat argument (N → N') rather than a list,
induct on `succeeds nat(?n)` with curried form over other arguments:

```prolog
:- lemma(pred:termination,
all [l,n,l1,l2]: succeeds nat(?n) => terminates pred(?l,?n,?l1,?l2),
[induction(
  [all n: succeeds nat(?n) =>
    (all [l,l1,l2]: terminates pred(?l,?n,?l1,?l2))],
  [step([],
    [],
    terminates pred(?l,0,?l1,?l2) by completion,
    all [l,l1,l2]: terminates pred(?l,0,?l1,?l2)),
   step([n],
    [all [l,l1,l2]: terminates pred(?l,?n,?l1,?l2),
     succeeds nat(?n)],
    [terminates pred(?l,?n,?l1,?l2),
     terminates pred(?l,s(?n),?l1,?l2) by completion],
    all [l,l1,l2]: terminates pred(?l,s(?n),?l1,?l2))]),
 assume(succeeds nat(?n),
  [all [l,l1,l2]: terminates pred(?l,?n,?l1,?l2),
   terminates pred(?l,?n,?l1,?l2)],
  terminates pred(?l,?n,?l1,?l2))]
).
```

### Two-output uniqueness

When a predicate has two output arguments (e.g., `pred(L,N,L1,L2)`),
the uniqueness lemma proves a conjunction of equalities:

```prolog
all [l,n,l1,l2,l3,l4]: succeeds pred(?l,?n,?l1,?l2) &
  succeeds pred(?l,?n,?l3,?l4) => ?l1 = ?l3 & ?l2 = ?l4
```

In each step, completion may produce existentials for compound outputs.
Use `exist(...)` to eliminate them and reconstruct both equalities.

### Two-level head patterns require strengthened IH

When a clause head contains `s(s(K))` (two levels of `s`) for a nat
argument, naive nat induction fails because LPTP's `by completion`
cannot resolve that the body's argument equals the induction variable.
Example:

```prolog
% Head: s(s(K)), Body: s(K)
% Induction step proves for s(?k): s(s(K')) = s(?k) → K'=..., s(K')=?k
% But LPTP cannot simplify s(K') to ?k in completion
pred([X|L], s(s(K)), ...) :- pred(L, s(K), ...).
```

**Workaround 1**: Use list induction instead (L decreases by exactly one
cons cell, matching the induction structure).

**Workaround 2**: Strengthen the IH to cover both `?k` and `s(?k)`:

```prolog
induction(
  [all k: succeeds nat(?k) =>
    (all [x,l,r]: terminates pred(?x,?l,?k,?r)) &
    (all [x,l,r]: terminates pred(?x,?l,s(?k),?r))],
  [step([],
    [],
    [terminates pred(?x,?l,0,?r) by completion,
     terminates pred(?x,?l,s(0),?r) by completion],
    (all [x,l,r]: terminates pred(?x,?l,0,?r)) &
    (all [x,l,r]: terminates pred(?x,?l,s(0),?r))),
   step([k],
    [(all [x,l,r]: terminates pred(?x,?l,?k,?r)) &
     (all [x,l,r]: terminates pred(?x,?l,s(?k),?r)),
     succeeds nat(?k)],
    [terminates pred(?x,?l,s(?k),?r),        % from IH part 2
     terminates pred(?x,?l,s(s(?k)),?r) by completion],  % body s(?k) = IH part 2
    (all [x,l,r]: terminates pred(?x,?l,s(?k),?r)) &
    (all [x,l,r]: terminates pred(?x,?l,s(s(?k)),?r)))])
```

In the step, `s(s(?k))` matches the head `s(s(K'))` directly with K'=?k,
and the body `s(K')` = `s(?k)` matches IH part 2. This is the same
strengthened IH technique used for multi-element stride in P14.

### Structural induction rejected for complex heads

LPTP's structural induction on `succeeds P(complex_term, ...)` fails
with `[all ...] cannot be used for induction` when the first argument of
the predicate head has nested constructors. For example:

```prolog
% FAILS: LPTP rejects this
induction(
  [all [d1, n, q]: succeeds quot(s(s(?d1)), ?n, ?q) => ...],
  ...)
```

The error occurs because `s(s(?d1))` is a complex term. **Workaround**:
use strengthened induction on `nat(?n)` instead:

```prolog
induction(
  [all n: succeeds nat(?n) =>
    (all [d1, q, m]: succeeds nat(?d1) & succeeds ?m @=< ?n &
      succeeds quot(s(s(?d1)), ?m, ?q) => ...)],
  ...)
```

### Completion format: call-argument variable on the LEFT

After `def succeeds P(args) by completion`, LPTP generates equalities
with the **call-argument variable** on the left side:

```prolog
% Correct: ?m = s(?d0)  (call variable ?m on the left)
% Wrong:   s(?d0) = ?m  (causes "underivable formula")
```

This is critical when writing `cases(...)` branches after completion.
The disjunction formula must exactly match LPTP's internal format.

### No existential when all clause variables determined

In `def succeeds P(args) by completion`, existential quantifiers are
only needed for clause variables that are NOT determined by head matching.
When all clause variables appear in the head and are fully determined by
unification with the call pattern, the completion has no `ex`:

```prolog
% smallest_factor(N, D, s(K), F) :- \+ divides(D,N), smallest_factor(N,s(D),K,F).
% Call: smallest_factor(?n, s(?d0), s(?k), ?f)
% Head unification determines all clause vars: N=?n, D=s(?d0), K=?k, F=?f
% Completion (NO existential):
fails divides(s(?d0), ?n) &
 succeeds smallest_factor(?n, s(s(?d0)), ?k, ?f)
```

Compare with `quot` where clause 2 introduces body-only variables `?m1`
and `?q0`, which DO require `ex [q0, m1]: ...`.

### Substitution not automatic inside `exist` blocks

Inside `exist(v, ?x = expr, [...])`, LPTP does **not** automatically
substitute `?x` with `expr` in intermediate steps. You must use `expr`
directly:

```prolog
% Have: ?f = s(s(?f1))   from smallest_factor:lower_bound2
% WRONG: LPTP won't substitute ?f → s(s(?f1)) in derived formulas
exist(f1, ?f = s(s(?f1)),
 [terminates quot(?f, ?n, ?q),       % FAILS: ?f not substituted
  ...],
 ...)

% CORRECT: use s(s(?f1)) explicitly in intermediate steps
exist(f1, ?f = s(s(?f1)),
 [terminates quot(s(s(?f1)), ?n, ?q),   % OK: concrete term
  assume(succeeds quot(s(s(?f1)), ?n, ?q),
   [...],
   ...),
  terminates (quot(s(s(?f1)), ?n, ?q) & ...)],
 terminates (quot(?f, ?n, ?q) & ...))   % substitution at boundary OK
```

LPTP handles the substitution only at the `exist` conclusion boundary.

### IH list for success induction must include ALL body goals

When doing structural induction on `succeeds P(args)`, the step's
hypothesis list must include **all body goals** of the matching clause,
not just the inductive hypothesis:

```prolog
% Clause: prime_factors(s(s(X)), [F|L]) :-
%   smallest_factor(s(s(X)), s(s(0)), X, F),
%   quot(F, s(s(X)), Q),
%   prime_factors(Q, L).

step([x, f, l, q],
 [succeeds nat(?q) => succeeds list(?l),      % IH (for recursive call)
  succeeds smallest_factor(...),               % body goal 1
  succeeds quot(?f, s(s(?x)), ?q),             % body goal 2
  succeeds prime_factors(?q, ?l)],             % body goal 3
 ...)
```

Missing body goals causes "mismatch in induction step" warnings.
The body goals are needed in the context to extract type information
(e.g., `nat(?f)` from `smallest_factor:types`).

### IH in success induction reflects the recursive call

In a success induction, the IH comes from applying the lemma to the
**recursive call**, not the current clause's destructured head. Example:

```prolog
% Clause: pred([X|L], s(0), s(s(K)), [X|S]) :- pred(L, s(0), s(K), S).
% Lemma: succeeds pred(...) => nat(?i) & nat(?k) & list(?s)
%
% IH for this step (from recursive call pred(L, s(0), s(K), S)):
%   nat(s(0)) & nat(s(?k)) & list(?s)    ← CORRECT (s(?k), not ?k)
%   nat(s(0)) & nat(?k) & list(?s)       ← WRONG
```

The IH is only the **inner part** of the induction formula, i.e. what
follows `succeeds P(recursive call) =>`; the `succeeds P(...)` fact
itself is listed as a normal body goal hypothesis.  Writing the full
induction formula (with the `succeeds P` antecedent) as IH gives
`LPTP-Warning: mismatch in induction step` even though the two formulas
look identical when printed.

### Applying a lemma: premises, `all` and conjunction

`by lemma(T)` adds `T` to the context and derives the goal in one
matching step: it strips `T` down to its conclusion and collects the
premises.  Each collected premise must then be found in the context in
that exact shape.  Consequences:

- A premise that is a **conjunction** is split, and each conjunct is
  looked up in the context separately: the easiest form to satisfy.
- A premise that is an **`all` formula** is stripped when matching the
  lemma, so its variable becomes a bound-variable reference; the
  context's copy still has its `all` wrapper.  Put the `all` *inside*
  the premise conjunction, `... => (all z: A & B => C)`, so that the
  conjunct `all z: A` matches the context formula `all z: A`.
- **Curried premises** (`P => Q => R`) are possible, but the goal must
  then be the final conclusion `R` with `P` and `Q` in the context (for
  example inside nested `assume`s); stating the goal `P => Q => R` does
  not put `P` into the context.

### Explicit substitution after equality derivation

After deriving equalities like `?l1 = ?l3` and `?l2 = ?l4`, LPTP does
**not** automatically substitute these into other formulas. To apply a
lemma that expects matching arguments, you must explicitly re-state the
formula with substituted variables:

```prolog
% After: ?l1 = ?l3, ?l2 = ?l4
% Have: succeeds append(?l4, ?l3, ?r2)
% Need: succeeds append(?l2, ?l1, ?r2)  ← add this explicitly
succeeds append(?l2, ?l1, ?r2),
?r1 = ?r2 by lemma(append:uniqueness)   % now works
```

### Conjunction encoding in ground representation

A conjunction body `G1, G2` is encoded as `[&, [G1_args], [G2_args]]`
where each goal is wrapped in a sub-list:

```prolog
clause([n(pred,3),$(l),$(n),$(r)],
 [&,[n(goal1,4),$(l),$(n),$(l1),$(l2)],[n(goal2,3),$(l2),$(l1),$(r)]],
 [l,n,r,l1,l2]/0)
```

Body-only variables (like `l1`, `l2` above) appear in the variable list
but not in the head, and become existential in the completion.

### Cross-module theorem reuse

To reference another problem's theorems, use:
```prolog
:- needs_gr($(tmp)/p17).    % for split/4 definition
:- needs_thm($(tmp)/p17).   % for split's lemmas
```

All lemmas from the referenced module become available via
`by lemma(split:types:1)`, etc.

### Termination: state the clause side condition before `by completion`

When the induction is on one argument but a clause head destructures
*another* argument, state the completion's side condition explicitly
(as the library's `length:termination` does), then close with
`by completion`:

```prolog
% element_at(X,[Y|L],s(K)) :- element_at(X,L,K).
% list induction (IH: all [x,k]: terminates element_at(?x,?l,?k)):
all k0: ?k = s(?k0) => terminates element_at(?x,?l,?k0),
terminates element_at(?x,[?y|?l],?k) by completion
% nat induction (IH: all [x,l]: terminates element_at(?x,?l,?k)):
all [y,l1]: ?l = [?y|?l1] => terminates element_at(?x,?l1,?k),
terminates element_at(?x,?l,s(?k)) by completion
```

### Compound arguments: move them into the conclusion

To prove something about `succeeds p(?x, s(?n))` by success induction,
state it for a plain `?k` and put the shape in the conclusion:
`succeeds p(?x,?k) => ex n: ?k = s(?n) & ...`. The induction formula then
contains only variables in `p`, so LPTP can generate the schema (P03
`element_at:append`).

Prefer recursion heads that peel one constructor (`s(K)` → `K`) over
`s(s(K))` → `s(K)`: an overlap with the base clause usually costs a
single `def ... by completion` + `ff`, whereas the two-level head needs
a strengthened IH.

### Applying a `<=>` theorem

`by theorem(T)` where `T` is a biconditional does **not** derive one side
from the other directly ("incorrect derivation step"). First state the
instantiated iff, then the side you need (as the library's
`reverse:failure` does):

```prolog
succeeds my_reverse(?l1,?l2) <=> succeeds reverse(?l1,?l2)
  by theorem(my_reverse:reverse),
succeeds reverse(?l1,?l2)
```

Cleaner: prove one-line corollaries `T:1` / `T:2`, one per direction, and
cite those (P05).

### Equality chains to rewrite under a function symbol

From `lh(?a) @+ lh(?b) = lh(?c)`, `lh(?a) = ?n` and `lh(?b) = ?m`, LPTP does not
jump to `lh(?c) = ?n @+ ?m`. Write the chain; each link must be justified
by a fact already in context:

```prolog
lh(?c) = lh(?a) @+ lh(?b) = ?n @+ ?m,
lh(?c) = ?n @+ ?m
```

### Predicate arguments are opaque: design specs around it

A derived equality rewrites terms, not predicate arguments: from
`succeeds plus(?d2,?xl,?x)` and `?x = ?xl @+ ?d2` you cannot get
`succeeds plus(?xl,?d2,?x)` for the IH. Two consequences:

- Choose the argument order of every helper goal in a spec so that the
  terms the IH needs appear **syntactically**. `existence(@+,2)` yields
  `?x @+ ?y` in argument order (`@+` of first and second), never the
  commuted form; if a later step needs `?y @+ ?x`, restructure the spec
  (or prove the commuted predicate as its own lemma) instead of relying
  on rewriting.
- Equality goals (`X = Y` encoded as `[n(=,2),...]`) inside `.gr` clause
  bodies are not supported in practice: a probe with a body
  `[&,[n(=,2),$(x),[n(@+,2),...]]]` fails in both directions, and no
  `.gr` in the LPTP library uses `=`. Keep arithmetic in the `@+`/`@*`
  function world in `.pr` formulas, and in pure predicate form in `.gr`.

When a "right child" case resists, try applying an already proven
"left child" lemma at a shifted variable (e.g. `j2 := s(j2)`), so that
the double slot of the right child becomes the double slot of a left
child one level up. This only removes the arithmetic if the predicate
goals of the lemma can be matched syntactically (see above).

### Exact shape of the termination completion

`terminates P by completion` needs, **for each clause**,
`all ClauseVars: HeadEquations => terminates Body` (`src/cmp.pl`,
`cmp__op_clause(terminates,…)`). Facts give `tt`, `terminates (X = Y)` is
`tt`, and `terminates ~G` is `terminates G & gr(vars of G)`. Usually it is
enough to put `terminates` of the recursive calls and the `gr` facts in
context. But when a clause must be **refuted** (its head cannot match
because of a negated hypothesis), give its conjunct explicitly, proved by
contradiction (P07):

```prolog
assume(?x = [?x0|?xs],
 [succeeds nil_or_cons([?x0|?xs]), succeeds nil_or_cons(?x), ff],
 terminates (my_flatten(?x0,?ys1) & my_flatten(?xs,?ys2) & append(?ys1,?ys2,?z))),
all [x0,xs,ys1,ys2]: ?x = [?x0|?xs] =>
  terminates (my_flatten(?x0,?ys1) & my_flatten(?xs,?ys2) & append(?ys1,?ys2,?z)),
terminates my_flatten(?x,?z) by completion
```

Stating only `all [x0,xs]: ?x = [?x0|?xs] => ff` is **not** enough.

### Negation in success induction and completion

For a clause `H :- \+ G, B`, the success-induction step hypotheses are
`fails G` (or `?x <> ?y` when `G` is `X = Y`), followed by `succeeds B`. In
completions, the negated goal also appears as `fails G` / `?x <> ?y`. An
equation between identical terms (`?x = ?x`) is **dropped** from a
completion, but `?x <> ?x` is **kept** (close it with `?x = ?x, ff`).
`?x = ?y \/ ?x <> ?y` is always derivable, which is the case split needed
for existence proofs over `\+ X = Y` (P08, P09).

### n-way case analysis

The 5-argument `cases(F1,D1,F2,D2,C)` covers two branches only. For three
or more clauses, use the list form (see `examples/alpha`):

```prolog
cases([case(F1,[...]), case(F2,[...]), case(F3,[...])], Conclusion)
```

### Probe files to find a completion's exact shape

Guessing the disjunction after `def … by completion` (equation order,
which merged variable survives, `?x = ?y` vs `?y = ?x`) is error-prone.
Put several candidate lemmas in a scratch `LPTP/tmp/probe.pr`, each of the
form

```prolog
:- lemma(a1, all [...]: succeeds P(...) => CANDIDATE,
   assume(succeeds P(...), [def succeeds P(...) by completion], CANDIDATE)).
```

Run it once: the candidate without `underivable formula` is the right one
(P08, P09). Example finding: for `compress([?x,?y|?ys],?w)` against the head
`[X,X|Xs]`, the branch is `?x = ?y & succeeds compress([?x|?ys],?w)`.

### Explicit witness equation before `ex`

`ex z1: [?x] = [?x|?z1]` as a single step can fail. State the witness
instance first:

```prolog
[[?x] = [?x|[]],
 ex z1: [?x] = [?x|?z1]]
```

### Recursion on a suffix: induction on a length bound

When the recursive call is on a *suffix* of the tail (P09 `pack`, which
recurses on what `transfer` leaves over), use the `@=<` strengthened nat
induction on a bound for `lh`:

```prolog
all n: succeeds nat(?n) =>
  (all l: succeeds list(?l) & succeeds lh(?l) @=< ?n => P(?l))
```

In the step, `lh([?x|?xs]) = s(lh(?xs))` (`lh:cons`), and unfolding
`succeeds s(lh(?xs)) @=< s(?n)` by completion gives `lh(?xs) @=< ?n`. The
suffix bound comes from `append:lh:leq:second` + `leq:transitive`. Wrap it up
with `?n := lh(?l)` (`lh:types`, `leq:reflexive`).

### Specification predicates

When correctness needs a notion the program does not define (no adjacent
duplicates, concatenation of a list of lists, constant runs, decoding),
add a small pure **specification predicate** to `.pl` and `.gr`, and state the
theorem with it: `compressed/1` (P08), `concat/2` and `run/1` (P09),
`replicate/3` and `decode/2` (P10), `nested/1` as an induction measure (P07).
Preconditions on *elements* of a list are written as bounded universals,
`all q: succeeds member(?q,?l) => succeeds list(?q)`.

### Completion unfolds equations between compound terms

`def succeeds member([?k,?e],[[?n,?x]|?zs]) by completion` gives
`?k = ?n & ?e = ?x \/ succeeds member([?k,?e],?zs)`, **not**
`[?k,?e] = [?n,?x] \/ …`. Use the componentwise form in `cases` (P12).

### Termination when the recursion consumes two elements

For a clause like `dupli([X|Xs],[X,X|Ys]) :- dupli(Xs,Ys)` in mode `(-,+)`,
induct on `list(r)` with a **pair** of statements:
`(all l: terminates p(?l,?r)) & (all [y,l]: terminates p(?l,[?y|?r]))`.
In the step for `[?z|?r]`, the first half is the IH's second half, and the
second half follows `by completion` from the IH's first half (P14).

### `lh([]) = 0` needs `corollary(lh:nil)`

Like `lh:cons`, the base equation of `lh` is not automatic.

### Order of hypotheses in an induction step

For a clause `H :- B1, ..., Bk`, the step hypothesis list is
**[IH of every recursive call, then B1, ..., Bk]**. For example,
`dupli([X|Xs],N,Ys) :- copies(N,X,Zs,Ys), dupli(Xs,N,Zs)` needs
`[IH(dupli(xs,n,zs)), succeeds copies(...), succeeds dupli(...)]`.
Another order gives "mismatch in induction step" (P15).

### Order of step variables follows the `.gr` clause variable list

The variable list in `step(Vars, ...)` is matched **positionally** against
the clause's variable list recorded at the end of the clause in the `.gr`
file (the `[x,y,z]/0` argument). A different order silently permutes the
variables and produces `LPTP-Warning: mismatch in induction step`, even
when LPTP prints an expected and a given hypothesis list that look
identical (it prints them after renaming, so a permutation is invisible).
Copy the `.gr` variable list order verbatim. Example (P65 `layout2`):
`.gr` lists `[w,l,r,x,y,d,pl,pr,d2,xl,xr]`, so the step must use
`step([w,l,r,x,y,d,pl,pr,d2,xl,xr], ...)`.

Also note that `step(Vars, ...)` may omit clause variables entirely: in
P64/P68 only the tree variables are listed, and the output variables are
left free and handled by the inner `all` of the step conclusion. Omitting
them is what lets you generalize over them later (`all [q0,q1,q2]: ...`),
which is impossible for variables bound by the step.

### `assume` yields an implication

`assume(P,Derivation,C)` proves `P => C`. Inside a termination proof, the
termination rule for a conjunction `G1 & G2 & ...` consumes
`terminates G1` together with `succeeds G1 => terminates (G2 & ...)`: so
each nested assume must conclude with terminates of the *remaining*
goals, and the conjunction step must be stated after it. The final
`terminates P by completion` has to be inside the outermost `assume`
whose premise supplies P's preconditions, otherwise they are not in
context.

### Moving between `plus/3` and `@+`

`?x @+ ?y = ?z by uniqueness(@+,2)` (needs `succeeds nat(?x)` and
`succeeds plus(?x,?y,?z)` in context), and
`succeeds plus(?x,?y,?x @+ ?y) by existence(@+,2)` (needs `succeeds nat(?x)`).
In a probe file these need `:- needs_thm($(lib)/nat/nat).` (P18).

### `ex` over a conjunction built from an equality chain

If `ex [..]: C1 & ... & Cn` is rejected even though every `Ci` was derived,
state the conjunction `C1 & ... & Cn` as its own step first (P18).

### Substitute step by step, inside atoms too (P19, P23, P24)

LPTP's equality reasoning is one step at a time. From `?l = []`,
`lh([]) = 0` and `succeeds s(?n) @=< lh(?l)`, it does **not** derive
`succeeds s(?n) @=< 0` directly. State the intermediate atom:

```prolog
lh([]) = 0 by corollary(lh:nil),
succeeds s(?n) @=< lh([]),      % substitute ?l = []
succeeds s(?n) @=< 0,           % substitute lh([]) = 0
def succeeds s(?n) @=< 0 by completion, ff
```

In the same way, after an equality chain `a = b = c = d`, state `a = d`
explicitly before using it (e.g. for constructor injectivity
`s(lh(?r)) = s(?m)` ⇒ `lh(?r) = ?m`). From two equations on the same term
(`lh(?g) = ?m`, `lh(?g) = ?n`), state `?m = ?n` before rewriting an atom.
To build `ex r: succeeds p(?l,..,?r)` from `succeeds p([],..,[])` and
`?l = []`, first state `succeeds p(?l,..,[])`.

### Termination when the clause conjunct needs a substitution (P20)

For `remove_at(X,[Y|Xs],s(s(K)),[Y|Ys]) :- remove_at(X,Xs,s(K),Ys)` and
induction on `nat(?k)`, the completion conjunct for the goal
`remove_at(?x,?l,s(?k),?r)` is about `?k = s(?k0)`. Give it explicitly
(a stronger form without the other head equations is accepted):

```prolog
assume(?k = s(?k0),
 [terminates remove_at(?x,?xs,?k,?ys), terminates remove_at(?x,?xs,s(?k0),?ys)],
 terminates remove_at(?x,?xs,s(?k0),?ys)),
all [k0,xs,ys]: ?k = s(?k0) => terminates remove_at(?x,?xs,s(?k0),?ys),
terminates remove_at(?x,?l,s(?k),?r) by completion
```

For a clause whose head has a cons pattern on a variable argument
(`rnd_select([Y|Ys],...)`), give
`all [y,ys,...]: ?l = [?y|?ys] => terminates (body)` (P19, P23).

### Proving `fails G`: the success/failure dichotomy (P24)

`\+ G` in a clause body needs `fails G`. From `terminates G` LPTP gives
`succeeds G \/ fails G`. Libraries often export this as a corollary, e.g.
`member:termination` (corollary form): `list(l) ⇒ succeeds member(x,l) \/ fails member(x,l)`.
Then refute the success branch:

```prolog
succeeds member(?y,?ys) \/ fails member(?y,?ys) by corollary(member:termination),
cases(succeeds member(?y,?ys), [..., ff], fails member(?y,?ys), [], fails member(?y,?ys))
```

With a known disequality, `fails member(?x,[?y|?ys])` follows `by completion`
from `?x <> ?y` and `fails member(?x,?ys)`. Get `?x <> ?y` from
`contra(?x = ?y, [..., ff])`.

### Avoid variable capture when instantiating an induction result (P27)

If the induction proves `all [ns,s]: p(ns,s) => (all l: q(l) & lh(l) = s => …)`,
instantiating `s := lh(?l)` would be captured by the inner `all l`, and LPTP
rejects the step. Name the inner bound variable differently (`all l1: …`).

### Trivially true premises need explicit modus ponens (P28)

From `all [y1,ys1]: [?y|?ys] = [?y1|?ys1] => P(?ys1)`, LPTP does not derive
`P(?ys)` in one step. Write the instance, the trivial equation and then the
conclusion:

```prolog
[?y|?ys] = [?y|?ys] => P(?ys),
[?y|?ys] = [?y|?ys],
P(?ys)
```

### Library `permutation/2` and `delete/3` (P23, P25, P27, P28)

`permutation(L1,[X|L3]) :- delete(X,L1,L2), permutation(L2,L3).` To prove
that a "select and recurse" program yields a permutation, prove that the
selection step is a `delete`:

- `remove_at(X,L,K,R) ⇒ delete(X,L,R)` (P23);
- `insert(X,L,S) ⇒ delete(X,S,L)` (P28).

Then build `permutation(S,[X|L])` with the clause, and flip it with
`permutation:symmetric`. Useful library facts:

- `permutation:reflexive` (needs `list`), `permutation:transitive`;
- `permutation:app` (on `**`);
- `permutation:length`, `permutation:types`, `permutation:ground`, `permutation:member`.

Convert between `append` and `**` with `?p ** ?r = ?q by uniqueness(**,2)`
(given `list(?p)` and `succeeds append(?p,?r,?q)`) and
`succeeds append(?p,?r,?p ** ?r) by existence(**,2)`.

### Modelling randomness (P23–P25)

`random/2` is not ISO. Make the random numbers an explicit input list
`Cs` of naturals, reduce each one modulo the current length (`nmod/3`
from P19), and prove every property for **all** choice lists. Termination
then uses induction on `nat_list(Cs)`, which also supplies `nat(C)`.

### Generators: characterise the set of answers (P26, P27)

A predicate with many answers has no uniqueness lemma. State soundness
(`combination(K,L,C) ⇒ subseq(C,L)`) and completeness
(`subseq(C,L) ⇒ combination(lh(C),L,C)`, by induction on the *spec*
predicate). Prove termination for the generating mode, so the whole
search space is finite. Counting answers (binomial or multinomial
coefficients) cannot be stated in LPTP, so check it in the test file
with `aggregate_all(count, …)`.

### Templating near-identical proofs (P28)

Plain Prolog has no `call/N`, so two sorts with different keys are
separate predicates with near-identical proofs. Write one proof template
with placeholders (predicate names, an optional extra argument, the key
atom, key lemma names) and instantiate it with a script. Beware of empty
placeholders: `step([a,],…)` is a syntax error, and `all []: …` is invalid,
so write those few lemmas per variant.

### Proof file must end with `:- bye(modulename).`

Omitting this causes LPTP to not finalize the module, and the `.thm` file may not be generated.

## 11. Standard Proof Patterns

### Termination proof (induction on `list`)

```prolog
:- lemma(pred:termination,
all [x,l]: succeeds list(?l) => terminates pred(?x,?l),
[induction(
  [all l: succeeds list(?l) =>
    (all x: terminates pred(?x,?l))],
  [step([],
    [],
    terminates pred(?x,[]) by completion,
    all x: terminates pred(?x,[])),
   step([y,l],
    [all x: terminates pred(?x,?l),
     succeeds list(?l)],
    terminates pred(?x,[?y|?l]) by completion,
    all x: terminates pred(?x,[?y|?l]))]),
 assume(succeeds list(?l),
  [all x: terminates pred(?x,?l),
   terminates pred(?x,?l)],
  terminates pred(?x,?l))]
).
```

### Type preservation proof (induction on success)

```prolog
:- lemma(pred:types,
all [x,l]: succeeds pred(?x,?l) => succeeds list(?l),
induction(
 [all [x,l]: succeeds pred(?x,?l) => succeeds list(?l)],
 [step([...], [], [...build list...], succeeds list(...)),
  step([...],
   [succeeds list(?l), succeeds pred(?x,?l)],
   [],
   succeeds list([?y|?l]))])
).
```

### Membership proof (induction on success)

```prolog
:- lemma(pred:member,
all [x,l]: succeeds pred(?x,?l) => succeeds member(?x,?l),
induction(
 [all [x,l]: succeeds pred(?x,?l) => succeeds member(?x,?l)],
 [step([...], [], succeeds member(?x,[?x,...]), ...),
  step([...],
   [succeeds member(?x,?l), succeeds pred(?x,?l)],
   [],
   succeeds member(?x,[?y|?l]))])
).
```

### Existential witness proof

```prolog
exist(var,
 witness_formula,
 [derive_from_witness,
  existential_conclusion],
 existential_conclusion)
```

**Limitation**: `exist(Var, Body, Steps, Conclusion)` does not support
quantifier `ex` in Body. In other words, you cannot directly eliminate
a nested multi-variable existential `ex p: (ex s: F(p,s))` via
`exist(p, ex s: F(p,s), ...)` — LPTP produces the error
`quantifier 'ex' not allowed in term`.

**Workaround**: reformulate the lemma as a universal statement. Instead
of proving `succeeds P(...) => ex [p,s]: G(p,s)`, prove the equivalent
version without existentials in the conclusion:

```prolog
all [...,p,s]: succeeds P(...) & succeeds Q(?p,...) & succeeds R(?s,...) =>
  succeeds G(?p,?s,...)
```

See P20 `remove_at:append` for a concrete example.

### Induction on `length` for cross-predicate properties

When the relationship between two predicates involves the length of a
prefix, induction on `succeeds length(?p,?n)` is a natural choice. It
provides:

- The prefix structure: `[]` (base) vs `[?z|?p]` (step)
- The counter decrement: `0` (base) vs `s(?n)` (step)

In each step, use `def ... by completion` on `append` and the target
predicate to obtain single-variable existentials (each eliminable by
`exist`).

```prolog
% Exemple : P20 remove_at:append:converse
% append(P,[X|S],L) & append(P,S,R) & length(P,N) => remove_at(X,L,s(N),R)
induction(
  [all [p,n]: succeeds length(?p,?n) =>
    (all [x,l,s,r]: succeeds append(?p,[?x|?s],?l) &
      succeeds append(?p,?s,?r) =>
      succeeds remove_at(?x,?l,s(?n),?r))],
  [step([],  % P=[], N=0
    [],
    assume(...,
     [def succeeds append([],[?x|?s],?l) by completion,
      ?l = [?x|?s],
      def succeeds append([],?s,?r) by completion,
      ?r = ?s,
      succeeds remove_at(?x,[?x|?s],s(0),?s)],  % clause 1
     ...),
    ...),
   step([z,p,n],  % P=[Z|P'], N=s(N')
    [IH, succeeds length(?p,?n)],
    assume(...,
     [def succeeds append([?z|?p],...,?l) by completion,
      ex l1: ?l = [?z|?l1] & ...,         % single-var exist: OK
      exist(l1, ...,
       [def succeeds append([?z|?p],...,?r) by completion,
        ex r1: ?r = [?z|?r1] & ...,       % single-var exist: OK
        exist(r1, ...,
         [IH => remove_at(X,L1,s(N'),R1),
          succeeds remove_at(?x,[?z|?l1],s(s(?n)),[?z|?r1])],  % clause 2
         ...)],
       ...)],
     ...),
    ...)])
```

### Completion unfolding in an assumption

```prolog
assume(succeeds pred(?x, [?y|?l]),
 [def succeeds pred(?x, [?y|?l]) by completion,
  ... use the unfolded definition ...],
 conclusion)
```

### Overlapping clauses and completion disjunction

When two clause heads can unify with the same goal (e.g., `range(N,N,[N])`
and `range(N,K,[N|L]) :- N @< K, ...` both match `range(?n,?n,?l2)`),
`def succeeds P by completion` produces a **disjunction**. You must handle
both branches with `cases`:

```prolog
def succeeds range(?n,?k,?l2) by completion,
(?k = ?n & ?l2 = [?n]) \/
  (ex l3: ?l2 = [?n|?l3] & succeeds ?n @< ?k & succeeds range(s(?n),?k,?l3)),
cases(?k = ?n & ?l2 = [?n],
  [... dismiss via contradiction ...],
  ex l3: ?l2 = [?n|?l3] & succeeds ?n @< ?k & succeeds range(s(?n),?k,?l3),
  exist(l3,
    ?l2 = [?n|?l3] & succeeds ?n @< ?k & succeeds range(s(?n),?k,?l3),
    [... use IH ...],
    conclusion),
  conclusion)
```

The disjunction formula must be stated **explicitly** as an intermediate
step between `def ... by completion` and `cases(...)`.

### Deriving `ff` from `succeeds P` and `fails P`

LPTP can derive `ff` (falsity) when both `succeeds P` and `fails P` are
in the context for the **exact same term** P. This is checked by
`pr__inconsistent` in `src/pr.pl` (line 375), which performs **purely
syntactic** matching — no equality substitution.

**Critical pitfall**: if the context contains `succeeds ?n @< ?k` and
`?k = ?n`, you might expect `fails ?n @< ?n` to produce `ff`. It does
**not**, because the `succeeds` term has `?k` while the `fails` term has
`?n`. You must first derive `succeeds ?n @< ?n` explicitly (LPTP's CET
unification handles the equality `?k = ?n`), then `fails ?n @< ?n`, then
`ff`:

```prolog
% Inside cases(?k = ?n & ..., [...], ...)
cases(?k = ?n & ?l2 = [?n],
  [succeeds ?n @< ?n,                       % CET derives from ?k=?n + succeeds ?n @< ?k
   fails ?n @< ?n by lemma(less:failure),   % by lemma
   ff],                                     % NOW works: same term on both sides
  ...)
```

This pattern applies whenever dismissing a contradictory branch from
overlapping clause completion.

### Algebraic uniqueness proofs (avoiding induction)

When a predicate computes a value that can be characterized algebraically,
uniqueness can be proven without induction. Pattern:

1. Prove a "functional equation": e.g., `quot(s(d0), n, q) => s(d0) @* q = n`
2. For uniqueness: from two calls, derive `s(d0) @* q1 = s(d0) @* q2`
3. Use `leq:times:inverse` (or `plus:injective:second` etc.) to get
   `q1 @=< q2` and `q2 @=< q1`
4. Apply `leq:antisymmetric` to conclude `q1 = q2`

This avoids complex case analyses on the completion (mixed clause cases,
vacuous failure on zero, etc.).

Key nat library lemmas for this pattern:
- `leq:times:inverse`: `nat(x) & nat(y) & nat(z) & s(x) @* y @=< s(x) @* z => y @=< z`
- `plus:injective:second`: `nat(x) & x @+ y = x @+ z => y = z`
- `leq:antisymmetric`: `x @=< y & y @=< x => x = y`

### Ensure prerequisites before `def succeeds ... by completion`

`def succeeds nat(s(?f0)) by completion` requires that `succeeds nat(s(?f0))`
is in context (or derivable from it). Inside `exist(f0, ?f = s(?f0), ...)`,
this works only if `succeeds nat(?f)` was established **before** entering
the exist block. Always derive type facts (`nat`, `list`, etc.) as early
as possible, before entering exist blocks that specialize them.

### Difference induction for increasing arguments

When the recursive argument **increases** (N → s(N)) toward a fixed bound K,
standard nat induction on K fails because K doesn't change. Introduce a
"difference" variable D = K − N with `K = N @+ D`, and induct on `nat(D)`:

```prolog
:- lemma(pred:termination,
all [d,n,k,l]: succeeds nat(?d) & succeeds nat(?n) & ?k = ?n @+ ?d =>
  terminates pred(?n,?k,?l),
[induction(
  [all d: succeeds nat(?d) =>
    (all [n,k,l]: succeeds nat(?n) & ?k = ?n @+ ?d =>
      terminates pred(?n,?k,?l))],
  [step([],       % D=0: K = N+0 = N
    [],
    assume(succeeds nat(?n) & ?k = ?n @+ 0,
      [succeeds nat(?n),
       ?n @+ 0 = ?n by lemma(plus:zero),
       ?k = ?n,
       ... base case ...],
      terminates pred(?n,?k,?l)),
    ...),
   step([d],      % D=s(D'): K = N+s(D') = s(N)+D'
    [all [n,k,l]: succeeds nat(?n) & ?k = ?n @+ ?d =>
      terminates pred(?n,?k,?l),
     succeeds nat(?d)],
    assume(succeeds nat(?n) & ?k = ?n @+ s(?d),
      [succeeds nat(?n),
       ?n @+ s(?d) = s(?n) @+ ?d by lemma(plus:successor),
       ?k = s(?n) @+ ?d,
       succeeds nat(s(?n)),
       succeeds nat(s(?n)) & ?k = s(?n) @+ ?d,
       terminates pred(s(?n),?k,?l),        % IH with n:=s(N), d:=D'
       ...],
      terminates pred(?n,?k,?l)),
    ...)]),
 ... unwrap ...]
).
```

Key library lemmas: `plus:zero` (N+0 = N), `plus:successor` (N+s(D) = s(N)+D).

### Fact clauses in termination completion

When a predicate has a fact clause (no body), `terminates P by completion` still
requires a contribution for that clause. The contribution is just the head
unification constraints, wrapped in `terminates(...)`.

Example: `totient_phi(s(0), s(0)).` is a fact (body = `true`). In the termination
proof for `totient_phi(?m, ?phi)`:

```prolog
  /* Clause 1 (fact): just unification constraints */
  terminates (?m = s(0) & ?phi = s(0)),
  /* Clause 2 (recursive): show body terminates */
  all x: ?m = s(s(?x)) =>
   terminates totient_count(s(s(?x)), s(0), s(?x), ?phi),
  /* Combine */
  terminates (?m = s(0) & ?phi = s(0)) &
  (all x: ?m = s(s(?x)) =>
    terminates totient_count(s(s(?x)), s(0), s(?x), ?phi)),
  terminates totient_phi(?m, ?phi) by completion
```

This differs from recursive clauses where the main work is showing body
termination. For facts, `terminates (head-unification)` is trivially true but
must be stated explicitly.

### `cases` syntax: list of `case`

LPTP's `cases` step takes a **list** of `case(Formula, ProofSteps)` and a
conclusion formula, not alternating condition/branch arguments:

```prolog
cases(
 [case(?b = ?a,
   [step1, step2]),
  case(?b = s(?a),
   [step3]),
  case(?a = s(?b),
   [step4, step5])],
 Conclusion)
```

### Bracket every `step(...)` proof-steps argument

In `induction(FormL, [step(Vars, Hyps, Steps, Concl), ...])`, the third
argument `Steps` must always be a list `[...]`. When the step body is a
single `assume(...)`, write `[assume(...)]`, not bare `assume(...)`.
Omitting the bracket produces a syntax error near the end of the whole
block (not at the missing bracket), so check bracket balance when the
parser complains after a valid-looking line.

### Strong induction/quantified induction on a predicate with a parameter

To prove `all t: P(t) => (all n: Q(t,n) => R(t,n))` by induction on a
recursive predicate `P`, state the induction formula as the whole
assertion (with inner `all n`), give induction hypotheses of the form
`all n: Q(child,n) => R(child,n)`, and instantiate an IH as a full
formula step `succeeds Q(child,?n) => succeeds R(child,?n)` before using
modus ponens. In the step, derive the existential witness sizes from
completed recursive calls and identify them with known sizes via
uniqueness lemmas before invoking IH conclusions.

### Chaining termination of helper calls with output guards

When proving termination of a clause whose body calls helper `A` and then
recursive predicate `P` on `A`'s output, completion of
`terminates P(...)` yields obligations for `terminates A(...)` and an
implication `succeeds A(...) => terminates P(...)`. Discharge the second
obligation inside an `assume(succeeds A(...), [...], ...)` block, so type
or invariant facts about the output (via a helper lemma) can establish the
induction-hypothesis guard:

```prolog
assume(succeeds bst(?a),
 [succeeds bst(?a),
  succeeds btree(?a) by lemma(bst:btree),
  terminates add(?x,?a,?a1) by lemma(add:termination),
  assume(succeeds add(?x,?a,?a1),
   [succeeds add(?x,?a,?a1),
    succeeds bst(?a1) by lemma(add:bst),
    terminates construct_acc(?xs,?a1,?t)],
   terminates construct_acc(?xs,?a1,?t)),
  terminates construct_acc([?x|?xs],?a,?t) by completion],
 terminates construct_acc([?x|?xs],?a,?t))
```

Also, bind every output variable in a termination lemma's quantifier:
write `all [l,t]: succeeds all_nat(?l) => terminates construct(?l,?t)`,
not `all l: ... terminates construct(?l,?t)` (which warns about a free
variable `t`).

## 12. Workflow Summary

1. Write the Prolog program (`foo.pl`).
2. Create the ground representation file (`foo.gr`) encoding the clauses as variable-free terms.
3. Create the proof file (`foo.pr`) with the standard header.
4. Copy `.gr` and `.pr` to `/home/TRyan/Documents/HEI/ALT/LPTP/tmp/`.
5. Run: `cd /home/TRyan/Documents/HEI/ALT/LPTP && printf "io__exec_file('tmp/foo.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf 2>&1`
6. Check for the "o.k." message **and** the absence of `LPTP-Error` / `ERROR:` lines; fix any errors and re-run.
7. Copy generated `.thm` and `.tex` back to the project directory if desired.

## 13. More P58 Tips (list generation, bounded induction, `.gr` facts)

### Keep `.gr` list constants exact

A singleton list `[nil]` in `.pl` must be encoded as a cons cell:

```prolog
[n('.',2),[n(nil,0)],[n([],0)]]
```

not as `[n(nil,0)]` (which is the bare constant `nil`). If `.gr` uses the
wrong term, `def succeeds P(...) by completion` derives `?x = nil` while
the `.pr` proof tries `?x = [nil]`, and LPTP reports the equality as
underivable. Check fact clauses that return list literals first.

### Completion of `nat/1` includes the recursive body

After `def succeeds nat(?n) by completion`, the cases are

```prolog
cases(
 ?n = 0,
 [...],
 ex j: ?n = s(?j) & succeeds nat(?j),
 [exist(j, ?n = s(?j) & succeeds nat(?j), [...], ...)],
 ...
)
```

The `succeeds nat(?j)` conjunct is required; with only `ex j: ?n = s(?j)`
the disjunction itself is reported underivable.

### Bounded induction for `all n <= bound`

Prove properties of recursive generators by induction on a natural bound:

```prolog
:- lemma(P:sound:bound,
all bound: succeeds nat(?bound) =>
  (all [n,ts,t]:
    succeeds nat(?n) & succeeds ?n @=< ?bound &
    succeeds P(?n,?ts) & succeeds member(?t,?ts) =>
    succeeds Q(?n,?t)),
induction(
 [all bound: succeeds nat(?bound) => (... ?bound ...)],
 [step([], [], assume(... ?n @=< 0 ..., [...], ...), all ... @=< 0 ...),
  step([bound],
   [all ... ?n @=< ?bound ..., succeeds nat(?bound)],
   assume(... ?n @=< s(?bound) ...,
    [..., def succeeds nat(?n) by completion,
     cases(?n = 0, [...], ex j: ?n = s(?j) & succeeds nat(?j),
      [exist(j, ..., [..., def succeeds s(?j) @=< s(?bound) by completion,
                       succeeds ?j @=< ?bound, ...], ...)], ...)],
    ...),
   all ... ?n @=< s(?bound) ...)])
).
```

Use the unbounded theorem later by instantiating `bound := ?n`:
`theorem(leq:reflexive)` gives `?n @=< ?n`, then state the specialized
`all ...` instance from the bounded lemma.

### Curry nested induction hypotheses

When an IH has the form
`all [n,ts,t]: A(n,ts) & member(t,ts) => Q(n,t)` but a helper lemma needs
`all [m,ls]: A(m,ls) => (all t0: member(t0,ls) => Q(m,t0))`, prove a small
currying lemma:

```prolog
:- lemma(curry_sound,
all bound:
  (all [n,ts,t]: succeeds nat(?n) & succeeds ?n @=< ?bound &
     succeeds P(?n,?ts) & succeeds member(?t,?ts) =>
     succeeds Q(?n,?t)) =>
  (all [m,ls]: succeeds nat(?m) & succeeds ?m @=< ?bound &
     succeeds P(?m,?ls) =>
     (all t0: succeeds member(?t0,?ls) => succeeds Q(?m,?t0))),
assume((all [n,ts,t]: ...),
 [assume(succeeds nat(?m) & succeeds ?m @=< ?bound & succeeds P(?m,?ls),
   [..., assume(succeeds member(?t0,?ls),
     [..., succeeds Q(?m,?t0)], succeeds Q(?m,?t0)),
    all t0: succeeds member(?t0,?ls) => succeeds Q(?m,?t0)],
   all t0: succeeds member(?t0,?ls) => succeeds Q(?m,?t0))],
 all [m,ls]: ...)
).
```

Then in the induction step `by lemma(curry_sound)` derives the helper
shape directly from the IH.

### Flattened bounded universals for helper specs

Instead of nesting `all bound: all n: ...`, flatten the helper statement:

```prolog
all [ps,ts]: succeeds helper(?ps,?ts) =>
  (all [bound,n,t]:
    (H_children(bound) & PairInvariant(ps,n) &
     succeeds nat(?n) & succeeds ?n @=< ?bound & succeeds member(?t,?ts)) =>
    succeeds Q(s(?n),?t))
```

(`H_children` itself is `all [m,ls]: nat(m) & m<=bound & P(m,ls) =>
all t0: member(t0,ls) => Q(m,t0)`.) This avoids variable-goal issues and
lets the induction step instantiate both child calls using
`plus:leq:children` + `leq:transitive`.

### `by lemma` in bounded helper applications

Before invoking a lemma with a flattened universal antecedent, restate
the predicate witness and the specialized universal hypotheses in the
branch, form the exact conjunction antecedent as a proof step, then apply
`by lemma(helper:sound)`. This is more robust than relying on automatic
search through nested existentials.

## 14. P59 Tips (two-step induction, theorem/corollary keywords, syntax)

### Two-step induction on naturals

When a recursion consumes two successors at once
(`hbal_tree(s(s(H)), T)` calls `hbal_tree(s(H), _)` and
`hbal_tree(H, _)`), simple nat induction is too weak. Prove

```prolog
all h: succeeds nat(?h) => (P(?h) & P(s(?h)))
```

with two steps:

```prolog
induction(
 [all h: succeeds nat(?h) => (P(?h) & P(s(?h)))],
 [step([], [], [...P(0)..., ...P(s(0))...], P(0) & P(s(0))),
  step([h],
   [P(?h) & P(s(?h)), succeeds nat(?h)],
   [...derive P(s(?h)) from part 2..., ...derive P(s(s(?h)))...],
   P(s(?h)) & P(s(s(?h))))])
```

Inside the step, split `P(?h) & P(s(?h))` by stating the half you need
(`P(?h)` or `P(s(?h))`); LPTP performs the conjunction elimination
implicitly. The second argument of `step` lists the IH conjunction and
the induction variable's type.

### `by lemma` / `by theorem` / `by corollary`

The declaration kind matters:

- `:- lemma(...)` is applied with `by lemma(Name)`,
- `:- theorem(...)` with `by theorem(Name)`,
- `:- corollary(...)` with `by corollary(Name)`.

Using `by lemma` on a theorem gives `LPTP-Error: incorrect derivation
step`. A corollary is a convenient wrapper when a theorem concludes a
conjunction but later proofs need one half: prove the theorem, then
derive the single direction in a corollary by splitting the conjunction.

### Exact instantiation before a lemma application

`by lemma(L)` matches the *exact* instantiated conclusion of `L`; it
does not combine a restatement with the lemma. For a universal lemma
`all t: A(?t) => B(?t)` used at a compound term, write the instance

```prolog
t(?node,?l,?r) = nil \/
(ex [l0,r0,hl,hr]: ...) by lemma(hbal:shape),
```

as the first step of the branch (the `all t` variable is instantiated by
matching). Do not first restate the formula with intermediate steps and
then attach `by lemma` to a different formula.

### `&`-conclusion lemmas

A lemma concluding `A & B` only yields the conjunction; to get `A`,
state `A & B` then write `A` as the next step. To use
`A(...) by lemma(node:sound)` where `node:sound` concludes
`A & B & C`, first form the full conjunction:

```prolog
succeeds nat(?h) & succeeds btree(?l) & ... & ?t = t(x,?l,?r),
succeeds btree(?t) & succeeds tree_height(?t,s(?h)) & succeeds hbal(?t)
  by lemma(hbal_tree:node:sound),
```

### Comments and `:-`

`:-% ====` is a syntax error (`Operator priority clash`): the comment
starts right after the directive operator, which then has no argument.
Write the comment on its own line (or after the directive's argument).

### Universally quantified lemma instance

To use `all [a,b]: Cond(?a,?b) => C(?a,?b)` at specific terms, restate
the instance as a proof step and then the antecedent, then derive `C`.
LPTP matches the quantifier by unification and leaves the implication:

```prolog
all [a,b]: Cond(?a,?b) => C(?a,?b) by lemma(max_nat:balanced_cases),
Cond(?hl,?hr) => C(?hl,?hr),
Cond(?hl,?hr),
C(?hl,?hr),
```

### Constructor clash in `cases`

In a `cases` branch whose condition is `t(...) = nil`, the single step
`ff` closes the branch. `cases` with alternating `Cond, [steps], Cond2,
[steps2], Conclusion` is fine for two cases; use the list-of-`case` form
for three or more.

## 15. P60 Tips (step structure, success-induction hypotheses, equalities)

### `step` takes four arguments

`step(Vars, Hypotheses, Body, Conclusion)`. The body is a single proof
term or a list of proof steps; the conclusion comes after it:

```prolog
step([node,l,r,nl,nr,n],
 [IH_L, IH_R, body_goal_1, body_goal_2],
 assume(P(?node,?l,?r),
  [...proof of the instance...],
  Q(s(?n),t(?node,?l,?r))),
 Q(t(?node,?l,?r)) => Q(s(?n),t(?node,?l,?r)))
```

Writing `step(..., [assume(...), all n: ...])` (conclusion inside the
body list) gives
`LPTP-Syntax: ... is not a list of induction steps`.

### Success-induction hypothesis list

For a schema `all [t,n]: P(?t,?n) => Q(?t) => R(?n,?t)` inducted over
`P`'s clauses, the step hypothesis list must be exactly:

1. the IH conclusions for the recursive calls, in call order, each with
   the recursive call's own arguments (e.g. `Q(?l) => R(?nl,?l)` when
   the schema's guard is `Q` and the recursive call is `P(?l,?nl)`);
2. all body goals of the clause, in clause order (including the
   recursive calls themselves, e.g. `succeeds P(?l,?nl)`).

Missing entries produce `LPTP-Warning: mismatch in induction step`,
which prints the expected list next to the given one.

### Step conclusion for a nested schema

For `all [t,n]: P(t,n) => Q(t) => R(n,t)` the step conclusion is the
schema instance with the inducer's own antecedent consumed:

```prolog
Q(t(?node,?l,?r)) => R(s(?n),t(?node,?l,?r))
```

not `all n: P(t(...),n) => ...`. The inner `n` is the step variable from
the clause head (`P(t(...), s(n))`).

### `cases` to digest a shape lemma with existentials

When a completion yields a disjunction with existentials, use the shape
lemma and `cases`:

```prolog
t(?node,?l,?r) = nil \/
 (ex [l0,r0,hl0,hr0]:
   t(?node,?l,?r) = t(x,?l0,?r0) &
   succeeds hbal(?l0) & succeeds hbal(?r0) &
   succeeds tree_height(?l0,?hl0) &
   succeeds tree_height(?r0,?hr0) &
   succeeds almost_equal(?hl0,?hr0)) by lemma(hbal:shape),
cases(
 t(?node,?l,?r) = nil,
 [ff],
 ex [l0,r0,hl0,hr0]: ...,
 [exist([l0,r0,hl0,hr0], ...,
   [?node = x, ?l = ?l0, ?r = ?r0, ...],
   ...)],
 succeeds ...)
```

### `by lemma` on the universal form, then instantiate

To use an IH universal `all n: P(?n,?l) => C(?n,?l)` inside an `exist`,
write the instance implication and then its consequent:

```prolog
succeeds P(?ml,?l) => succeeds C(?ml,?l),
succeeds P(?ml,?l),
succeeds C(?ml,?l),
```

The bare consequent is not derived automatically from the universal.

### Equality substitution is not automatic

From `?m = s(?m0)` and `succeeds nat(s(?m0))`, LPTP does not derive
`succeeds nat(?m)`, even inside an `exist` whose formula contains
`?m = s(?m0)`. Predicate arguments are not rewritten. State the needed
formula before introducing the equality, or design the clause so the
head has the final value directly.

## 16. P63 Tips (termination with a queue, queue invariant)

### Termination of a predicate that rebuilds an accumulator

For `build_q([X|Xs],[t(X,L,R)|Hs]) :- append(Hs,[L,R],Q1), build_q(Xs,Q1)`
the recursion is on the node list, not on the queue (the queue grows).
State the induction on the consumed list with the queue as an inner
universal, and keep `list(Q)` as an invariant because the base clause
calls another predicate (`nils(Q)`) that needs it:

```prolog
all [l,q]: succeeds list(?l) & succeeds list(?q) => terminates build_q(?l,?q),
[induction(
  [all l0: succeeds list(?l0) =>
    (all q: succeeds list(?q) => terminates build_q(?l0,?q))],
  [...])]
```

Use `l0` for the schema variable so it does not shadow the inducer's
clause variables (`x,l` for the cons clause of `list/1`). The step's
hypotheses are the IH and `succeeds list(?l)`. Inside the proof,
`?q = [t(?x,?ll,?r)|?hs]` is assumed, `succeeds list([t(...)|?hs])` is
stated from the guard, and `list(?q1)` comes from `append:types:2` with
`list([?ll,?r])` (`list:2`); then `append:termination:1` terminates the
append and the IH terminates the recursive call. Generalize the clause
variables with an explicit `all` before the final `by completion`:

```prolog
all [ll1,r1,hs1,q2]: ?q = [t(?x,?ll1,?r1)|?hs1] =>
  terminates (append(?hs1,[?ll1,?r1],?q2) & build_q(?l,?q2)),
terminates build_q([?x|?l],?q) by completion
```

### Queue invariant after a successful call

To show that a queue transformer fills every hole with a well-formed term,
prove by success induction on its own clauses:

```prolog
all [l,q]: succeeds build_q(?l,?q) & succeeds list(?l) & succeeds list(?q) =>
  (all h: succeeds member(?h,?q) => succeeds btree(?h))
```

The induction hypothesis is the same statement for the recursive call's
queue `Q1`. To reach `Q1`: `append:member:2` for the appended `[L,R]` and
`append:member:1` for the old `Hs`. The base clause (which calls `nils/1`)
closes with the corresponding lemma (`nils:btree`). The final wrapper
(`complete_binary_tree:types`) is completion plus the invariant at
`Q = [T]` and `member(?t,[?t]) by completion`.

## 16. P64 Tips (quantified induction over a threaded counter)

### Rename the schema's inner binder if it is a clause variable

When the induction schema has an inner quantifier, e.g.

```prolog
all [t,x0,y,pt,x2]: succeeds layout(?t,?x0,?y,?pt,?x2) =>
  (all q: succeeds inorder_positions(?pt,?q) => succeeds count(?x0,?q,?x2))
```

the inner variable must be renamed (`all q` here) if the same name is a
variable of the clause stepped through: in the `t/3` clause `l` is the left
subtree, and with `all l` the final universal-generalization step of the
step is rejected as `underivable formula` even though every intermediate
formula is accepted. Rename it in the schema, the IH restatements and the
step conclusion all at once.

### Never reuse a free step variable as the `ex`/`exist` variable

`ex l3: ?l3 = [?x0|?l4] & succeeds append(?l,?l2,?l4)` inside a step that
already has a free `?l3` is rejected (`incorrect derivation step`). Use a
fresh name for the existentially bound variable, and a different one again
in the `exist(l4, ...)` block (P64 `count:append`).

### The `exist` conclusion boundary substitutes

Intermediate steps inside `exist(v, ?x = expr, [...], C)` do not see `?x`
rewritten (see *Substitution not automatic inside `exist` blocks*), but
the boundary does: proving `C` with `expr` in place of `?x` suffices to
conclude `C` for `?x`. This is what makes
`count(?x0, [?x0|?l4], ?x2)` followed by `exist(l4, ?l3 = [?x0|?l4] & ...)`
conclude `count(?x0, ?l3, ?x2)`.

### Quantified induction: use the schema instance of the recursive call

For a schema `P(t,...) => (all q: Q(pt,q) => R(t,y,q))`, the IH in a step is
the schema instantiated at the recursive call's arguments, e.g.
`all q: succeeds inorder_positions(?pl,?q) => succeeds count(?x0,?q,?x1)`
for `layout(?l,?x0,s(?y),?pl,?x1)`. Restate it, state the instance
implication, the antecedent, and only then the consequent.

## 16. P66 Tips (prover limits: depth, eigenvariables, `.thm` reuse)

### Depth of thinking is 6 per derivation step

`pr__derivable_once` calls the search with `s^6(0)` (`pr.pl`,
`DEPTH OF THINKING = 6`). Every rule layer consumes one level: each
`all`-intro, each `=>`-intro, each sequencing level of the termination rule
for a conjunction. A completion formula for a four-goal body with
data-dependent termination (e.g. `layout`, `plus`, `pred`, `layout`) cannot
be closed in one step, however the context is prepared. Nested conjunction
grouping in the `.gr` body changes how the levels are spent, but does not
create new ones.

### `all`-introduced variables are rigid

An `all` in a goal is introduced without any way to instantiate its
variable with an existing one: `all q: succeeds nat(?q)` is *not* derivable
from `succeeds nat(?a)` (identity matches literally; modus-ponens matching
only constrains the theorem's own variables). So a completion formula that
needs a fact about an `all`-introduced variable (a counter output, say) can
only get it if the fact is universal in that variable, never from a fact
about a specific context variable.

### Lemmas are not in the context of `by completion`'s search

`by lemma(...)` adds the lemma's formula only for the duration of that
explicit step. The automatic search that discharges a `by completion`
formula sees only the induction hypotheses, the assumptions in scope, and
the program clauses. A `terminates plus(...)` inside such a formula
therefore needs an IH that provides it, not `plus:termination:1`.

### Self-reference inside a proof depends on the `.thm`

`by lemma(L)` on the lemma `L` currently being proved only works when a
previous run left `L` in the `.thm` file. Prefer using the induction
hypothesis directly; otherwise a from-scratch run fails.

### The rank counter invariant

For a counter-threading layout, `C2 = C0 @+ N` (`N` the node count) is
provable by success induction with `tree_size` as a specification
predicate: completion gives `N = s(N0)`, `N0 = NL @+ NR`, the IHs give
`C1 = C0 @+ NL` and `C2 = s(C1) @+ NR`, and `plus:successor`,
`plus:associative` and `plus:uniqueness` finish the chain. Long arithmetic
chains are accepted as one equality formula once every link is in context
(nat.pr's style); as separate steps LPTP does not always chain them, so
state the final chain explicitly.

## 17. P90-P99 tips (search, negation, accumulators)

### Library `delete/3` must stay unguarded in output-selection mode

The LPTP/list library defines:

```prolog
delete(X, [X|L], L).
delete(X, [Y|L], [Y|L1]) :- delete(X, L, L1).
```

Do **not** add `\+ X = Y` to the recursive clause when `X` is an output
(as in `permutation/2`, queens, graph subset selection, or crossword site
selection).  With `X` unbound, `\+ X = Y` fails after the head clause, so
only the first list element can ever be selected.  The guard is only
appropriate for a mode where the deleted element is already ground.

### Do not state `terminates (~ P)` as a standalone step

Even with `terminates P` and all required `gr(...)` facts in context, an
explicit proof step `terminates (~ P)` can be rejected as an incorrect
derivation.  State the groundness facts and `terminates P`, then state
the whole conjunction, e.g.

```prolog
terminates P(...),
terminates (~ P(...) & Q(...))
```

LPTP expands the negation internally while applying the conjunction
termination rule.

### Put the recursively consumed list first

For a helper such as `no_attack(Q,D,Rs)`, reorder it to
`no_attack(Rs,Q,D)` so the inducted list is the first argument.  The
`step(Vars,...)` variable list is matched positionally against the `.gr`
clause variable list; leading accumulator/input variables can make a
short `[r,rs]` step bind the wrong clause variables.

### Induction with an extra outer type guard needs a wrap-up

If the induction schema is `list(L) => (Type(L) => P(L))` but the lemma
formula is `Type(L) => P(L)`, use the two-part proof:

```prolog
[induction([...], [step(...), ...]),
 assume(Type(?l),
   [succeeds list(?l) by lemma(...),
    ...induction conclusion...,
    P(?l)],
   P(?l))]
```

A bare `induction(...)` proves the outer `list` form, not the lemma's
curried type form.

### Custom list-element invariants

`list(Cols)` only types the outer list.  When every element must itself
be a list (columns, rows, edge lists), add a small specification
predicate such as:

```prolog
cols_type([]).
cols_type([C|Cs]) :- list(C), cols_type(Cs).
```

Induct on the outer list and unfold `cols_type([C|Cs])` to obtain
`list(C)` and `cols_type(Cs)`.

### Accumulator output must not be built twice

If a recursive predicate carries an accumulator `Acc`, the base clause
unifies the final output with `Acc`; the recursive clause should pass the
output variable through unchanged and pass the extended accumulator in
the recursive call.  Prepending again in the recursive head duplicates
every accumulated item.

### Regenerating `.gr` files

When the standalone `.pl` repeats library predicates at the bottom,
extract only the user predicates to a scratch file before running
`compile_gr/1`:

```bash
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "compile_gr('tmp/pXXcore').\nhalt.\n" |
  swipl --traditional bin/lptp.qlf
```

Then copy `tmp/pXXcore.gr` to `Problems/PXX/pXX.gr`.  This avoids
duplicate `assert_clauses` for `nat`, `list`, `append`, `delete`, or
`permutation`.
