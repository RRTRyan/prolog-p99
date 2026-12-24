# Formal Verification of P68 with LPTP: Experiment Report

## 1. Problem Statement

P68: Preorder and inorder sequences of binary trees (nodes labelled by
single lower-case letters, trees as in P67).

- a) `preorder(T,S)` and `inorder(T,S)` construct the preorder (node,
  left, right) and inorder (left, node, right) sequences of a tree `T`.
- b) Can `preorder/2` run backwards? Not unambiguously: one preorder
  sequence can come from several trees (e.g. `[a,b]` from both
  `t(a,t(b,nil,nil),nil)` and `t(a,nil,t(b,nil,nil))`), so the reverse
  direction enumerates a superset. `pre_in_tree/3` (part c) uses the
  inorder sequence to disambiguate.
- c) `pre_in_tree(Pre,In,T)`: `T` is the tree with preorder `Pre` and
  inorder `In`. With repeated labels several trees may match, as the
  problem's `pre_in_tree(aba,baa,T)` remark shows.

Sequences are represented as lists of letters: the atom `abdecfg` is
`[a,b,d,e,c,f,g]`. Building a single atom from a list needs
`atom_concat/3`/`name/2`, outside the pure ISO subset used in this project.

## 2. Prolog Code

```prolog
btree(nil).
btree(t(_Node, L, R)) :- btree(L), btree(R).

append([], L, L).
append([X|Xs], Ys, [X|Zs]) :- append(Xs, Ys, Zs).

preorder(nil, []).
preorder(t(X, L, R), [X|S]) :-
    preorder(L, SL), preorder(R, SR), append(SL, SR, S).

inorder(nil, []).
inorder(t(X, L, R), S) :-
    inorder(L, SL), inorder(R, SR), append(SL, [X|SR], S).

pre_in_tree(Pre, In, T) :- split_pre_in(Pre, In, T, []).

split_pre_in(Pre, [], nil, Pre).
split_pre_in([X|Ps], In, t(X, L, R), Rest) :-
    left_inorder(In, X, LeftIn, RightIn),
    split_pre_in(Ps, LeftIn, L, Ps1),
    split_pre_in(Ps1, RightIn, R, Rest).

left_inorder([X|Right], X, [], Right).
left_inorder([Y|In], X, [Y|Left], Right) :- left_inorder(In, X, Left, Right).
```

`btree/1` is the specification predicate. `append/3` is the LPTP list
library predicate, kept in `.pl` for standalone testing and omitted from
`.gr`. `split_pre_in/4` carries the invariant `Pre = preorder(T) ++ Rest`;
the split of the inorder list is done by `left_inorder/4`
(`In = Left ++ [X|Right]`), so no length or arithmetic is needed in the
program itself.

## 3. Properties Proved

`p68.pr`; LPTP reports `p68 o.k.` with no errors and no warnings.

| Name | Statement | Technique |
|------|-----------|-----------|
| `btree:shape` | `btree(T) => T = nil \/ ex N,L,R: T = t(N,L,R) & btree(L) & btree(R)` | completion |
| `preorder:types` | `preorder(T,S) => btree(T) & list(S)` | success induction, `append:types:2` |
| `inorder:types` | `inorder(T,S) => btree(T) & list(S)` | success induction, `append:types:2` |
| `preorder:termination` | `btree(T) => terminates preorder(T,S)` | induction on `btree`, triple-conjunction termination |
| `inorder:termination` | `btree(T) => terminates inorder(T,S)` | induction on `btree`, triple-conjunction termination |
| `left_inorder:append` | `left_inorder(In,X,L,R) => append(L,[X|R],In)` | structural induction |
| `left_inorder:types` | `list(In) & left_inorder(In,X,L,R) => list(L) & list(R)` | `left_inorder:append`, `append:types:4` |
| `left_inorder:termination` | `list(In) => terminates left_inorder(In,X,L,R)` | list induction, head-equation side condition |
| `split_pre_in:btree` | `split_pre_in(Pre,In,T,Rest) => btree(T)` | structural induction |
| `split_pre_in:rest` | `split_pre_in(Pre,In,T,Rest) => list(Pre) => list(Rest)` | structural induction |
| `split_pre_in:inorder` | `split_pre_in(Pre,In,T,Rest) => inorder(T,In)` | structural induction, `left_inorder:append` |
| `split_pre_in:preorder` | `split_pre_in(Pre,In,T,Rest) => ex Q: preorder(T,Q) & list(Q) & Pre = Q ** Rest` | structural induction, `app:associative`, equality chains |
| `split_pre_in:termination` | `nat(N) & list(Pre) & lh(Pre) @=< N & list(In) => terminates split_pre_in(Pre,In,T,Rest)` | `@=<`-bounded nat induction, `split_pre_in:preorder` for the suffix bound |
| `pre_in_tree:btree` | `pre_in_tree(Pre,In,T) => btree(T)` | wrapper |
| `pre_in_tree:inorder` | `pre_in_tree(Pre,In,T) => inorder(T,In)` | wrapper |
| `pre_in_tree:termination` | `list(Pre) & list(In) => terminates pre_in_tree(Pre,In,T)` | wrapper, `split_pre_in:termination` |

Total: 16 lemmas. Both original gaps are closed: the preorder half
(`split_pre_in:preorder`) and termination of `pre_in_tree/3` (via
`split_pre_in:rest` and the length-bound termination of `split_pre_in/4`).

## 4. Statistics

| File | Lines |
|------|-------|
| `p68.pl` | 48 |
| `p68.gr` | 56 |
| `p68.pr` | 486 |
| `p68_test.pl` | 42 |

- Predicates in `.pl`/`.gr`: `btree/1`, `preorder/2`, `inorder/2`,
  `pre_in_tree/3`, `split_pre_in/4`, `left_inorder/4` (plus library
  `append/3` in `.pl` only).
- Lemmas: 16.
- Proof-to-code ratio: 486 / 48 ~ 10.1.

## 5. Difficulties and Lessons Learned

- **Termination completion needs the clause side condition.** For
  `terminates preorder(t(...), ?s) by completion` the head equation
  `?s = [?node|?s0]` must be given explicitly:
  `all s0: ?s = [?s0... ] => terminates (body)` followed by
  `assume(?s = [?node|?s0], [], terminates (body))`. The documented
  `assume` pattern from P20 applies even when the derivation list is empty.
- **Generalizing body variables with `all` fails in a success induction.**
  In `induction(...)` over `succeeds preorder`, the body variables
  `sl`, `sr` are step variables, and `all [q1,q2]: terminates (...)`
  was rejected. Doing the same proof by induction on `btree(?t)` leaves
  those variables free, and the `all` step is accepted.
- **Triple-conjunction termination.** The body of the recursive clause has
  three goals. Following the reference, the proof derives
  `terminates (G1 & G2 & G3)` after nesting
  `assume(succeeds G1, [... assume(succeeds G2, [...], terminates G3),
  terminates (G2 & G3)], terminates (G2 & G3))`, and then generalizes the
  whole conjunction over the clause variables under the head equations
  (`all [l,r,left,right,ps1]: ?t = t(?x,?l,?r) => terminates (...)`).
- **`by completion` cannot be attached to a conjunction.** Write
  `succeeds btree(nil) by completion, succeeds list([]) by completion`
  as two steps and then the conjunction; one step with `by completion` on
  `A & B` is rejected.
- **`append:types:2` constrains the second argument**, not the first:
  in `inorder:types` the step needs `succeeds list([?x|?sr]) by completion`
  before applying it to `append(?sl,[?x|?sr],?s)`.
- **Threading the remainder.** The natural base clause for the parser is
  `split_pre_in(Pre, [], nil, Pre)` rather than `split_pre_in([], [], nil, [])`:
  the remainder has to survive the right-most subtree, otherwise
  `pre_in_tree/3` rejects valid preorder prefixes.
- **`step` needs all four arguments.** When a step's derivation ends with
  a nested `exist(...)`, it is easy to forget the step's own conclusion
  after it: `step(Vars,Hyps,[exist(...)],Conclusion)`. Without it LPTP
  reports `... is not a list of induction steps` on the *rest* of the step
  list, which points far away from the mistake.
- **`app:associative` is about `**`, not relational `append/3`.** In
  `split_pre_in:preorder` the identity `Pre = Q ** Rest` is threaded
  through the recursive calls; associativity is used as a chain link
  (`?q1 ** ?q2 ** ?rest = ?q1 ** (?q2 ** ?rest) by theorem(app:associative)`)
  and the surrounding equality chain rewrites are written explicitly, as
  in `app:lh`. Corollaries can only be cited in their stated direction,
  so state `app:cons` in its own direction and use a chain for the reverse.
- **Suffix recursion needs a length bound.** The second recursive call of
  `split_pre_in/4` gets a *suffix* `ps1` of `ps`, so plain list induction
  fails (the IH is about `ps`, not `ps1`). The proof uses `@=<`-bounded nat
  induction and `split_pre_in:preorder` to derive `lh(ps1) @=< lh(ps)`:
  `lh(ps) = lh(q) @+ lh(ps1)` (`app:lh`), `lh(ps1) @=< lh(q) @+ lh(ps1)`
  (`leq:plus:second`), then `leq:transitive`.
- **Applying a lemma with an implicit parameter.** `by lemma(...)` does not
  invent the value of an `all n:` parameter of the bounded termination
  lemma. The instance is stated first with `n := lh(?pre)` (using
  `leq:reflexive`), then the antecedent, then the conclusion.
- **Modelling the atom output.** The problem asks for atoms; since the
  project forbids non-pure built-ins, the sequences are lists of letters
  and this choice is documented in `p68.pl` and `CLAUDE.md`.
- **Repeated labels.** `pre_in_tree([a,b,a],[b,a,a],T)` yields two trees
  (`t(a,t(b,nil,nil),t(a,nil,nil))` and `t(a,t(b,nil,t(a,nil,nil)),nil)`),
  which the test file checks; the specification is relational, not
  functional, without a distinct-labels precondition.
