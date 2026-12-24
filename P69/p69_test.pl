:- set_prolog_flag(occurs_check,true).
:- [p69].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

% ---- tree -> dotstring (encoding) ----
:- check('encode nil', (tree_dotstring(nil, DS), DS == ['.'])).
:- check('encode leaf',
         (tree_dotstring(t(a, nil, nil), DS), DS == [a, '.', '.'])).
:- check('encode left child',
         (tree_dotstring(t(a, t(b, nil, nil), nil), DS),
          DS == [a, b, '.', '.', '.'])).
:- check('encode P67 example',
         (tree_dotstring(t(a, t(b, t(d, nil, nil), t(e, nil, nil)),
                             t(c, nil, t(f, t(g, nil, nil), nil))), DS),
          DS == [a, b, d, '.', '.', e, '.', '.', c, '.', f, g, '.', '.', '.'])).
:- check('encode unbalanced',
         (tree_dotstring(t(x, nil, t(y, nil, nil)), DS),
          DS == [x, '.', y, '.', '.'])).

% ---- dotstring -> tree (decoding) ----
:- check('decode nil', (tree_dotstring(T, ['.']), T == nil)).
:- check('decode leaf',
         (tree_dotstring(T, [a, '.', '.']), T == t(a, nil, nil))).
:- check('decode left child',
         (tree_dotstring(T, [a, b, '.', '.', '.']),
          T == t(a, t(b, nil, nil), nil))).
:- check('decode P67 example',
         (tree_dotstring(T, [a, b, d, '.', '.', e, '.', '.', c, '.', f, g, '.', '.', '.']),
          T == t(a, t(b, t(d, nil, nil), t(e, nil, nil)),
                    t(c, nil, t(f, t(g, nil, nil), nil))))).
:- check('decode unbalanced',
         (tree_dotstring(T, [x, '.', y, '.', '.']),
          T == t(x, nil, t(y, nil, nil)))).

% ---- roundtrips ----
:- check('roundtrip encode/decode',
         (T0 = t(a, t(b, nil, t(c, nil, nil)), t(d, nil, nil)),
          tree_dotstring(T0, DS), tree_dotstring(T1, DS), T1 == T0)).
:- check('roundtrip decode/encode',
         (DS0 = [p, q, '.', '.', r, '.', '.'],
          tree_dotstring(T, DS0), tree_dotstring(T, DS1), DS1 == DS0)).

% ---- malformed dotstrings are rejected ----
:- check('reject two dots', \+ tree_dotstring(_T, ['.', '.'])).
:- check('reject node without children', \+ tree_dotstring(_T, [a, '.'])).
:- check('reject trailing node', \+ tree_dotstring(_T, ['.', a])).
:- check('reject empty dotstring', \+ tree_dotstring(_T, [])).

% ---- btree specification predicate ----
:- check('btree nil', btree(nil)).
:- check('btree node', btree(t(a, t(b, nil, nil), nil))).
:- check('not btree arity 2', \+ btree(t(a, nil))).

% ---- proper specification predicate ----
:- check('proper nil', proper(nil)).
:- check('proper node', proper(t(a, nil, nil))).
:- check('proper nested', proper(t(a, t(b, nil, nil), t(c, nil, nil)))).
:- check('not proper dot label', \+ proper(t('.', nil, nil))).
:- check('not proper dot deep', \+ proper(t(a, nil, t('.', nil, nil)))).

% ---- labels may be dots: the grammar is ambiguous without proper/1 ----
:- check('ambiguity without proper',
         (T1 = t('.', nil, t('.', nil, nil)),
          T2 = t('.', t('.', nil, nil), nil),
          tree_dotstring(T1, DS1), tree_dotstring(T2, DS2),
          DS1 == DS2, T1 \== T2)).
:- check('ambiguous parses are not proper',
         (tree_dotstring(T, ['.', '.', '.', '.', '.']), \+ proper(T))).
:- check('unambiguous with proper',
         (DS = [a, b, '.', '.', '.'],
          tree_dotstring(T1, DS), proper(T1),
          tree_dotstring(T2, DS), proper(T2),
          T1 == T2)).

:- halt.
