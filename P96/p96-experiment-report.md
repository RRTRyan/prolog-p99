# Formal Verification of P96 with LPTP: Experiment Report

## 1. Problem Statement

P96 (99 Prolog Problems): *Syntax checker*.
The syntax diagram for Ada identifiers is to be transformed into a purely
recursive system of syntax diagrams, and a predicate `identifier/1` is to
check whether a given string is a legal identifier.

The diagram says that an identifier starts with a letter and continues
with a sequence of letters or digits, where an underscore may separate
consecutive alphanumeric characters.  In this development a string is a
list of character atoms:

- `identifier(Str)` -- `Str` is a legal identifier (for example
  `[a,'_',b,'1']` succeeds, while `[]`, `['_',a]`, `[a,'_']`,
  `[a,'_','_',b]` and `[a,'-',b]` fail).

The auxiliary predicates are `ident_tail/2`, `letter/1` and `digit/1`.
The identifier checker is represented directly on lists of character
atoms, which keeps the program pure ISO Prolog and suitable for LPTP.

## 2. Prolog Code

```prolog
identifier([L|Ls]) :-
    letter(L),
    ident_tail(ok, Ls).

ident_tail(State, []) :-
    State = ok.
ident_tail(State, [C|Cs]) :-
    State = ok, letter(C), ident_tail(ok, Cs).
ident_tail(State, [C|Cs]) :-
    State = ok, digit(C), ident_tail(ok, Cs).
ident_tail(State, ['_'|Cs]) :-
    State = ok, ident_tail(need, Cs).
ident_tail(State, [C|Cs]) :-
    State = need, letter(C), ident_tail(ok, Cs).
ident_tail(State, [C|Cs]) :-
    State = need, digit(C), ident_tail(ok, Cs).

% letter/1: 52 facts (a-z and A-Z)
% digit/1: 10 facts ('0'..'9')
```

- `ident_tail/2` uses a two-state continuation: `ok` means that the last
  character was not an underscore, so the continuation may be empty or may
  be a letter, digit or underscore; `need` means that an underscore has
  just been read, so the next character must be a letter or digit.
- This rejects empty tails in state `ok`, leading underscores (handled by
  `identifier/1`), trailing underscores and consecutive underscores.
- The state guards are explicit equality goals (`State = ok` / `State =
  need`), so the named clauses correspond directly to the LPTP ground
  clauses.
- `letter/1` contains the 52 English letters and `digit/1` the 10 decimal
  digits as character atoms.
- The program is pure ISO Prolog: no cut and no non-ISO built-ins.

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `letter:ground` | `letter(C) => gr(C)` | completion over the 52 letter facts |
| `digit:ground` | `digit(C) => gr(C)` | completion over the 10 digit facts |
| `letter:termination` | `letter(C) => terminates letter(C)` | completion over the 52 facts |
| `digit:termination` | `digit(C) => terminates digit(C)` | completion over the 10 facts |
| `ident_tail:types` | `ident_tail(St,S) => list(S)` | induction on the continuation list, one step for each state-guarded clause |
| `identifier:types` | `identifier(S) => list(S)` | completion of the single clause and `ident_tail:types` |
| `ident_tail:ground` | `ident_tail(St,S) => gr(S)` | induction on the continuation list using `letter:ground` and `digit:ground` |
| `ident_tail:termination` | `list(S) => terminates ident_tail(ok,S) & terminates ident_tail(need,S)` | induction on the list with the two state termination goals kept together |
| `identifier:termination` | `list(S) => terminates identifier(S)` | induction on the list and `ident_tail:termination` |
| `identifier:ground` | `identifier(S) => gr(S)` | induction on the list using `letter:ground` and `ident_tail:ground` |
| `identifier:first_letter` | `identifier([C|Cs]) => letter(C)` | unfolding the single clause by completion |

The central correctness facts are `identifier:types`, which shows that
every accepted identifier is a proper list, and `identifier:ground`,
which shows that accepted identifiers are ground terms.  Termination of
both states of `ident_tail/2` is proved together in one strengthened list
induction.  All eleven lemmas are verified; none is left to `by gap`.

## 4. Statistics

| File | Lines |
|------|-------|
| `p96.pl` | 102 |
| `p96.gr` | 218 |
| `p96.pr` | 697 |
| `p96_test.pl` | 71 |

- Lemmas: 11.
- Tests: 42, all passing (`OK=42`, no errors or warnings).
- Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 2.2.

Verification:

```
cd /home/TRyan/Documents/HEI/ALT/LPTP
printf "io__exec_file('tmp/p96.pr').\nhalt.\n" | swipl --traditional bin/lptp.qlf
-> ! LPTP-Message: p96 o.k.   (no LPTP-Error, no LPTP-Warning, no gap)
```

## 5. Difficulties and Lessons Learned

- **Ground lists must use the Prolog cons spine.**  A clause head such as
  `ident_tail(State, [C|Cs])` must be represented in `.gr` as
  `[n('.',2),$(c),$(cs)]`, not as the two-element list
  `[n('.',2),$(c),[n('.',2),$(cs),[n([],0)]]]`.  The latter represents
  `[C,Cs]`, which made LPTP's generated induction conclusions mismatch the
  user proof goals; the symptoms were `LPTP-Warning: mismatch in induction
  step` and malformed-looking printed terms.
- **Predicate argument lists in `.gr` are flat.**  An atom
  `ident_tail(ok,Cs)` is `[n(ident_tail,2),[n(ok,0)],$(cs)]`, not a single
  nested list of arguments.  Keeping this shape consistent made the
  ground representation line up with the generated induction formulas.
- **Two termination goals can share one list induction.**  Proving
  `terminates ident_tail(ok,S)` and `terminates ident_tail(need,S)`
  together as a conjunction avoids trying to generalise concrete states
  inside one induction step.  LPTP expects the combined conjunction as the
  single induction hypothesis in the recursive step.
- **State guards are explicit equalities.**  Writing `State = ok` and
  `State = need` as body goals (rather than relying on head unification)
  lets the `.gr` clauses carry the same guards, so types, groundness and
  termination proofs can follow completion directly.
- **The grammar has no leading, trailing or doubled underscores.**  The
  `ok`/`need` state machine encodes the no-loop syntax diagram without
  difference lists, and the tests cover all of those rejection cases.
