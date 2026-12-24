# Formal Verification of P69 with LPTP: Experiment Report

## 1. Problem Statement

P69: Dotstring representation of binary trees.

A binary tree over node labels is `nil` or `t(Label, Left, Right)`. Its
**dotstring** is the preorder sequence of the node labels in which a dot is
inserted whenever an empty subtree is encountered:

```
T  ::= nil | t(Label, T, T)
DS ::= '.' | Label DS DS
```

`tree_dotstring(T, DS)` must convert in both directions. For example the
tree

```
t(a, t(b, t(d,nil,nil), t(e,nil,nil)), t(c, nil, t(f, t(g,nil,nil), nil)))
```

has dotstring `abd..e..c.fg...` (the example of the problem statement).

## 2. Prolog Code

```prolog
btree(nil).
btree(t(_Node, L, R)) :- btree(L), btree(R).

proper(nil).
proper(t(X, L, R)) :- \+ X = '.', proper(L), proper(R).

tree_dotstring(T, DS) :- tree_dotstring_dl(T, DS, []).

tree_dotstring_dl(nil, ['.'|Rest], Rest).
tree_dotstring_dl(t(X, L, R), [X|T], T0) :-
    tree_dotstring_dl(L, T, T1),
    tree_dotstring_dl(R, T1, T0).
```

The difference-list worker `tree_dotstring_dl/3` is the whole algorithm:
the dotstring of `T` is the difference list `DS \ Rest`. Clause 1 emits a dot
and returns the tail unchanged; clause 2 emits the label and threads the
tail through the left and right subtrees. Running the same clauses with a
ground dotstring parses it back into a tree, so `tree_dotstring/2` converts
both ways. `btree/1` is the tree specification used as induction measure;
`proper/1` restricts labels to letters (non-dot), which the parse uniqueness
needs.

## 3. Properties Proved

| Name | Statement | Technique |
|------|-----------|-----------|
| `tree_dotstring_dl:termination` | `btree(T) => terminates tds(T,DS,Rest)` | structural induction on `btree/1` |
| `tree_dotstring_dl:types:list` | `btree(T) & list(Rest) & tds(T,DS,Rest) => list(DS)` | structural induction on `btree/1`, completion of the worker |
| `tree_dotstring_dl:existence` | `btree(T) => ex DS: tds(T,DS,Rest)` | structural induction on `btree/1`, two `exist` eliminations |
| `tree_dotstring_dl:uniqueness` | `btree(T) & tds(T,DS1,Rest) & tds(T,DS2,Rest) => DS1 = DS2` | structural induction on `btree/1`, nested `exist` + both IHs |
| `tree_dotstring:termination` | `btree(T) => terminates tree_dotstring(T,DS)` | wrapper completion + worker termination |
| `tree_dotstring:types:list` | `btree(T) & tree_dotstring(T,DS) => list(DS)` | wrapper completion + worker types |
| `tree_dotstring:existence` | `btree(T) => ex DS: tree_dotstring(T,DS)` | worker existence + `exist` |
| `tree_dotstring:uniqueness` | `btree(T) & tree_dotstring(T,DS1) & tree_dotstring(T,DS2) => DS1 = DS2` | worker uniqueness |
| `tree_dotstring_dl:parse:unique` | `btree(T1) & btree(T2) & proper(T1) & proper(T2) & tds(T1,DS,R1) & tds(T2,DS,R2) & list(R1) & list(R2) => T1 = T2 & R1 = R2` | structural induction on `btree(T1)`, pairing invariant |
| `tree_dotstring:parse:unique` | same for `tree_dotstring/2` with `T1 = T2` | corollary of the worker version |

Ten results (all lemmas). Existence and uniqueness together show that the
encoder is a total function on trees; `parse:unique` shows the decoder is
deterministic for trees with letter labels: one dotstring has at most one
parse (and one tail). Termination bounds the search.

## 4. Statistics

| File | Lines |
|------|-------|
| `p69.pl` | 24 |
| `p69.gr` | 32 |
| `p69.pr` | 502 |
| `p69_test.pl` | 80 |

Proof-to-code ratio (`.pr` / (`.pl` + `.gr`)): about 9.0.

Number of lemmas: 10. No `by gap` proof obligations were left.

## 5. Difficulties and Lessons Learned

- **Decode uniqueness is false for arbitrary labels.** With `.` allowed as
  a node label, `t('.',nil,t('.',nil,nil))` and `t('.',t('.',nil,nil),nil)`
  both have dotstring `"....."`. The theorem therefore needs `proper/1`
  (labels are letters). This is the problem's own assumption ("single
  lower-case letters"), made explicit for the proof.
- **Pairing invariant.** `... => T1 = T2` alone does not induct: the left
  subtree's IH is only usable if both left parses have the same tail.
  Proving `T1 = T2 & R1 = R2` together makes the left IH produce the tail
  equality (`Q = Q1`) that the right IH then consumes. This turns a
  circular-looking argument into a plain induction on `btree(T1)`.
- **Exact completion shapes.** `def succeeds tds(t(...),[?node|?p],?r2) by
  completion` yields `ex q1: ?n2 = ?node & tds(?l2,?p,?q1) &
  tds(?r2b,?q1,?r2)` - the clause variables in the body are already
  instantiated on the call, the head equation is `?n2 = ?node` (not a list
  equation), and only the middle variable remains existential. These shapes
  were found with throw-away probe lemmas, one candidate formula each: the
  candidate without `underivable formula` is the right one.
- **Refuting a call.** To use a label disequality `?n2 <> '.'` against a
  parse that forces `?n2 = '.'`: state the instantiated `succeeds tds(...)`
  first, then `fails tds(...) by completion`, then `ff`. LPTP's
  inconsistency check is purely syntactic, so the two atoms must look
  identical.
- **Bracket bookkeeping.** A missing `).` after a lemma makes the reader
  merge it with the next term and report the error hundreds of lines later
  (here at the last line of the following lemma). Checking the file with
  SWI's reader plus LPTP's operator declarations (`src/op.pl`) locates such
  structural slips in seconds.
- **Induction measure.** Inducting on `btree/1` (a plain, single-recursive-
  argument predicate) rather than on the worker avoids LPTP's restriction on
  induction schemas for predicates with compound head arguments.
