# Formal Verification of P67 with LPTP: Experiment Report

## 1. Problem Statement

P67: A string representation of binary trees.

Binary trees are terms `nil` or `t(Node,Left,Right)`. The string
representation of `nil` is empty; a leaf `t(X,nil,nil)` is the letter `X`;
a node with at least one child is `X(Left,Right)` where the children are
themselves represented this way. For example:

```
a(b(d,e),c(,f(g,)))
```

is the tree

```
t(a, t(b, t(d,nil,nil), t(e,nil,nil)),
     t(c, nil, t(f, t(g,nil,nil), nil)))
```

Part a asks for `tree_string/2` usable in both directions; part b asks
for a difference-list version. Strings are represented as lists of
one-letter atoms (see `p67.pl`); packing them into one atom would need
`atom_concat/3` or `name/2`.

## 2. Prolog Code

```prolog
btree(nil).
btree(t(_Node, L, R)) :- btree(L), btree(R).

tree_string(T, S) :- tree_dlist(T, S, []).

tree_dlist(nil, S, S).
tree_dlist(t(X, nil, nil), [X|S], S).
tree_dlist(t(X, L, R), [X, '('|S0], S) :-
    tree_dlist(L, S0, [','|S2]),
    tree_dlist(R, S2, [')'|S]).
```

- `tree_dlist/3` is the difference-list conversion (part b): it relates a
  tree and the two ends of a difference list. It works in both directions.
- `tree_string/2` is the combined predicate (part a), the instance
  `S0 = S` at `S = []`.
- `btree/1` is a specification predicate used by the proofs.

## 3. Properties Proved

All results are in `p67.pr` (LPTP reports `p67 o.k.`, no errors, no
warnings).

| Name | Statement | Technique |
|------|-----------|-----------|
| `tree_dlist:types` | `tree_dlist(T,S,R) => btree(T)` | structural induction on `tree_dlist/3` |
| `tree_dlist:tail:list` | `tree_dlist(T,S,R) & list(S) => list(R)` | induction with curried premise |
| `tree_dlist:termination` | `btree(T) => terminates tree_dlist(T,S,R)` | structural induction on `btree/1` |
| `tree_dlist:existence` | `btree(T) => (all Q: ex S: tree_dlist(T,S,Q))` | structural induction on `btree/1` with nested `exist` |
| `tree_dlist:ground:tail` | `tree_dlist(T,S,R) & gr(S) => gr(R)` | induction with groundness reasoning |
| `tree_dlist:string:list` | `tree_dlist(T,S,R) & btree(T) & list(R) => list(S)` | induction with curried premises |
| `tree_string:types` | `tree_string(T,S) => btree(T) & list(S)` | completion + `tree_dlist` lemmas |
| `tree_string:termination` | `btree(T) => (all S: terminates tree_string(T,S))` | completion + `tree_dlist:termination` |
| `tree_string:existence` | `btree(T) => ex S: tree_string(T,S)` | `exist` elimination + `tree_dlist:existence` |
| `tree_dlist:empty:parse` | `tree_dlist(T,[],[]) => T = nil` | completion |
| `tree_dlist:singleton:parse` | `tree_dlist(T,[X],[]) => T = t(X,nil,nil)` | completion |
| `tree_dlist:ground:string` | `tree_dlist(T,S,R) & btree(T) & gr(T) & gr(R) => gr(S)` | structural induction on `btree/1` |
| `tree_string:empty:parse` | `tree_string(T,[]) => T = nil` | completion + `tree_dlist:empty:parse` |
| `tree_string:singleton:parse` | `tree_string(T,[X]) => T = t(X,nil,nil)` | completion + `tree_dlist:singleton:parse` |
| `tree_string:ground` | `tree_string(T,S) & gr(T) => gr(S)` | completion + `tree_dlist:ground:string` |
| `tree_dlist:nil:parse` | `tree_dlist(T,[],R) => T = nil & R = []` | completion |
| `tree_dlist:close:parse` | `tree_dlist(T,[')'],[')']) => T = nil` | completion |
| `tree_dlist:letter:close:parse` | `tree_dlist(T,[X,')'],[')']) => T = t(X,nil,nil)` | completion |
| `tree_dlist:nil:roundtrip` | `tree_dlist(T,[],[]) <=> T = nil` | biconditional (parse + completion) |
| `tree_dlist:leaf:roundtrip` | `tree_dlist(T,[X],[]) <=> T = t(X,nil,nil)` | biconditional (parse + completion) |

Twenty results (17 lemmas, 2 theorems, 1 corollary). Together they show
the conversion is type-correct, terminating, total and ground-preserving
on binary trees, and that parsing is determined on the base strings
`[]`, `[X]` and `[X,')']` (with tail `[')']`), including the two
roundtrip equivalences.

### The uniqueness / roundtrip question (open)

Uniqueness of the parse is **false for the general relation**:

```prolog
?- tree_dlist(T, [a,'(',',',',',')'], []).
T = t(a,nil,t(',',nil,nil)) ;
T = t(a,t(',',nil,nil),nil).
```

The comma delimiter can also be a node label, and a node with one empty
child is indistinguishable from a leaf followed by a comma. Even
restricting to strings whose letters differ from the delimiters, a proof
of the roundtrip

```prolog
btree(T) & tree_dlist(T,S,[]) & tree_dlist(T2,S,[]) => T = T2
```

does not go through by the obvious induction: in the node clause the two
left-subtree parses of the same string have *different* tails
(`[','|S2]` versus `[','|S2']`), so the induction hypothesis, which
compares parses with the same tail, cannot be applied. Closing it would
need a delimiter-matching (balanced-prefix) invariant that LPTP does not
have in the library.

A restricted instance was attempted: `[a,'(',',',')']` parses as
`t(a,nil,nil)`. The completion of that call (computed directly with
LPTP's own `cmp__sft_formula/3`) is

```prolog
ex [l,r,s2]: (?t = t(a,l,r) &
  tree_dlist(l,[',',')'],[','|s2]) &
  tree_dlist(r,s2,[')']))
```

which is exactly the expected shape, but LPTP cannot use it: the
`exist([l,r,s2], ...)` step fails because the premise
`ex [l,r,s2]: body` is not derivable from the identical completion in
the context (the existential-introduction rule refuses an assumption
that is itself an existential, and the constrained-match fallback does
not handle this body). The restricted roundtrip therefore remains open
as well; the proved base cases below are the instances where the
completion is a plain conjunction.

Two LPTP syntax lessons from the attempt:

- The operand of `ex`/`all` must be parenthesised when it is a
  conjunction: `ex [l,r]: (A & B)`; with `ex [l,r]: A & B` the `&`
  (priority 930) is parsed outside the quantifier (priority 800), and
  the proof silently fails.
- `exist(V, Body, Steps, Conclusion)` requires that `V` does not occur
  free in the enclosing context; when eliminating nested witnesses,
  eliminate them in an order where each bound witness is not already
  free in an outer `exist` body.

## 4. Statistics

| File | Lines |
|------|-------|
| `p67.pl` | 28 |
| `p67.gr` | 29 |
| `p67.pr` | 405 |
| `p67_test.pl` | 110 |

Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 7.1.
Results: 20 (17 lemmas, 2 theorems, 1 corollary).

## 5. Difficulties and Lessons Learned

- **Induction is over the tree, not the conversion.** The first attempt
  put a step for every clause of `tree_dlist/3` in an induction over
  `btree/1`. `btree/1` has only two clauses, so the leaf case must be
  handled inside the node step (by completion), not as its own step.
- **Step variable lists are compared up to alpha-equivalence.** Omitting
  a clause variable that does not occur in the step conclusion (the `S`
  of the `tree_dlist(nil,S,S)` clause) produced
  `LPTP-Warning: mismatch in induction step`. Listing every clause
  variable fixed it.
- **Nested `exist` and variable capture.** `exist(V,F,Steps,Concl)` needs
  the bound variable to be disjoint from the free variables of the
  enclosing context. The first nesting eliminated the left subtree
  witness while the right witness was still free in the body, which
  failed. Eliminating the right witness first fixed it.
- **Inner `all` variables can capture step variables.** A schema such as
  `all [s,r]: terminates p(?t,?s,?r)` used inside a step whose clause has
  a variable `r` gets renamed by LPTP, producing a mismatch. Renaming the
  bound variables of the schema part (`s1`, `r1`) avoided the clash.
- **Completion of `tree_dlist(t(X,L,R),...)` introduces an existential**
  for the middle string `S2`. Stating the conjunction
  `tree_dlist(L,S0,['('|S2]) & tree_dlist(R,S2,...)` and then
  `ex s2: ...` explicitly before `by completion` made the step go
  through.
- **No cut means overlapping clauses.** The leaf and node clauses overlap,
  so `tree_dlist(t(a,nil,nil),S,[])` has two answers (`[a]` and
  `[a,'(',',',')']`). For proofs this is harmless (completion yields a
  disjunction), but it rules out a simple uniqueness/roundtrip theorem.
- **Append-based parsing loops.** The classic part-a solution with
  `append/3` is not fair in the parse direction: before the right split
  is reached, infinitely many left subtrees are enumerated. A test with a
  malformed string hung until killed. The difference-list version consumes
  the input from the left and terminates, so it became the core
  implementation.
