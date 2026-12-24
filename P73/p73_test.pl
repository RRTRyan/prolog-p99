:- set_prolog_flag(occurs_check,true).
:- [p73].

% check(Name, Goal): Goal must succeed.
check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

% check_fail(Name, Goal): Goal must fail.
check_fail(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  FAIL~n", [Name])
    ;   format("~w  OK~n", [Name])
    ).

% proper_list(L): L is a proper list.
proper_list([]).
proper_list([_|T]) :- proper_list(T).

% ---------------------------------------------------------------------
% tree_ltl/2 -- encode direction (tree -> token list)
% ---------------------------------------------------------------------
:- check('encode leaf', (tree_ltl(t(a,[]), L), L == [a])).
:- check('encode example',
          (tree_ltl(t(a,[t(b,[]),t(c,[])]), L),
           L == ['(',a,'(',b,c,')',')'])).
:- check('encode single child',
          (tree_ltl(t(a,[t(b,[])]), L), L == ['(',a,'(',b,')',')'])).
:- check('encode nested',
          (tree_ltl(t(a,[t(b,[t(c,[])]),t(d,[])]), L),
           L == ['(',a,'(','(',b,'(',c,')',')',d,')',')'])).

% ---------------------------------------------------------------------
% tree_ltl/2 -- decode direction (token list -> tree)
% ---------------------------------------------------------------------
:- check('decode example',
          (tree_ltl(T, ['(',a,'(',b,c,')',')']),
           T == t(a,[t(b,[]),t(c,[])]))).
:- check('decode leaf', (tree_ltl(T, [a]), T == t(a,[]))).
:- check('decode nested',
          (tree_ltl(T, ['(',a,'(','(',b,'(',c,')',')',d,')',')']),
           T == t(a,[t(b,[t(c,[])]),t(d,[])]))).

% ---------------------------------------------------------------------
% tree_ltl/2 -- both directions agree (roundtrip)
% ---------------------------------------------------------------------
:- check('roundtrip example',
          (tree_ltl(T, ['(',a,'(',b,c,')',')']),
           tree_ltl(T, L2), L2 == ['(',a,'(',b,c,')',')'])).
:- check('roundtrip nested',
          (T = t(a,[t(b,[t(c,[])]),t(d,[])]),
           tree_ltl(T, L), tree_ltl(T2, L), T == T2)).
:- check('encode is deterministic',
          (tree_ltl(t(a,[t(b,[]),t(c,[])]), L1),
           tree_ltl(t(a,[t(b,[]),t(c,[])]), L2), L1 == L2)).

% ---------------------------------------------------------------------
% ltl/3 and forest/3 -- difference lists
% ---------------------------------------------------------------------
:- check('ltl remainder', (ltl(t(a,[]), [a,q], R), R == [q])).
:- check('ltl with remainder',
          (ltl(t(a,[t(b,[])]), L, [z]),
           L == ['(',a,'(',b,')',')',z])).
:- check('forest empty', (forest([], [p,q], R), R == [p,q])).
:- check('forest two leaves',
          (forest([t(a,[]),t(b,[])], L, []), L == [a,b])).
:- check('forest remainder',
          (forest([t(a,[])], L, [z]), L == [a,z])).

% ---------------------------------------------------------------------
% mtree/1 and mforest/1 -- specification
% ---------------------------------------------------------------------
:- check('mtree example', mtree(t(a,[t(b,[]),t(c,[])]))).
:- check('mtree leaf', mtree(t(a,[]))).
:- check_fail('not mtree(t(a,b))', mtree(t(a,b))).
:- check_fail('not mtree(a)', mtree(a)).
:- check('mforest empty', mforest([])).
:- check_fail('not mforest([a])', mforest([a])).

% ---------------------------------------------------------------------
% proved properties, checked at runtime
% ---------------------------------------------------------------------
:- check('ltl:types',
          (ltl(t(a,[t(b,[])]), L, []), proper_list(L),
           L == ['(',a,'(',b,')',')'])).
:- check('ltl:mtree',
          (ltl(T, ['(',a,'(',b,c,')',')'], []), mtree(T),
           T == t(a,[t(b,[]),t(c,[])]))).
:- check('ltl:termination on a ground tree',
          (mtree(t(a,[t(b,[t(c,[])]),t(d,[])])),
           tree_ltl(t(a,[t(b,[t(c,[])]),t(d,[])]), L),
           L == ['(',a,'(','(',b,'(',c,')',')',d,')',')'])).

% ---------------------------------------------------------------------
% expected failures
% ---------------------------------------------------------------------
:- check_fail('not tree_ltl(t(a,[]), [])', tree_ltl(t(a,[]), [])).
:- check_fail('not tree_ltl(t(a,[]), [b])', tree_ltl(t(a,[]), [b])).
:- check_fail('not tree_ltl(t(a,[t(b,[])]), [a,b])',
              tree_ltl(t(a,[t(b,[])]), [a,b])).

:- halt.
