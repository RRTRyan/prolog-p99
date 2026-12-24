:- set_prolog_flag(occurs_check,true).
:- [p70].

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

% The example tree of P70 and its node string.
example_tree(T) :-
    T = t(a,[t(f,[t(g,[])]),t(c,[]),t(b,[t(d,[]),t(e,[])])]).
example_string(S) :-
    S = [a,f,g,^,^,c,^,b,d,^,e,^,^,^].

% ---------------------------------------------------------------------
% istree/1 (P70B)
% ---------------------------------------------------------------------
:- check('istree(t(a,[]))', istree(t(a,[]))).
:- check('istree(example)', (example_tree(T), istree(T))).
:- check_fail('not istree(t(a,b))', istree(t(a,b))).
:- check_fail('not istree(t(a,[b]))', istree(t(a,[b]))).
:- check_fail('not istree(foo)', istree(foo)).
:- check_fail('not istree([])', istree([])).
:- check('forest([])', forest([])).
:- check('forest of two trees', forest([t(a,[]),t(b,[t(c,[])])])).
:- check_fail('not forest([a])', forest([a])).

% ---------------------------------------------------------------------
% nnodes/2 (P70C)
% ---------------------------------------------------------------------
:- check('nnodes(t(a,[]), s(0))', (nnodes(t(a,[]), N), N == s(0))).
:- check('nnodes(t(a,[t(f,[])]), s(s(0)))',
         (nnodes(t(a,[t(f,[])]), N), N == s(s(0)))).
:- check('nnodes(example) = 7', (example_tree(T), nnodes(T, N),
         N == s(s(s(s(s(s(s(0))))))))).
:- check('add(2,3,5)', (add(s(s(0)), s(s(s(0))), N),
         N == s(s(s(s(s(0))))))).
:- check_fail('not nnodes(a, N)', nnodes(a, _N)).

% ---------------------------------------------------------------------
% tree/2 -- decode direction (string -> tree)
% ---------------------------------------------------------------------
:- check('decode example', (example_string(S), tree(S, T),
         T == t(a,[t(f,[t(g,[])]),t(c,[]),t(b,[t(d,[]),t(e,[])])]))).
:- check('decode a^', (tree([a,^], T), T == t(a,[]))).
:- check('decode ab^c^^', (tree([a,b,^,c,^,^], T), T == t(a,[t(b,[]),t(c,[])]))).
:- check('decode nested', (tree([a,b,^,^], T), T == t(a,[t(b,[])]))).
:- check('decode is a tree (types)', (example_string(S), tree(S, T), istree(T))).

% ---------------------------------------------------------------------
% tree/2 -- encode direction (tree -> string)
% ---------------------------------------------------------------------
:- check('encode example', (example_tree(T), tree(S, T),
         S == [a,f,g,^,^,c,^,b,d,^,e,^,^,^])).
:- check('encode t(a,[])', (tree(S, t(a,[])), S == [a,^])).
:- check('encode t(a,[t(b,[]),t(c,[])])',
         (tree(S, t(a,[t(b,[]),t(c,[])])), S == [a,b,^,c,^,^])).
:- check('encode forest is well formed',
         (example_tree(T), T = t(_N, F), forest(F),
          F == [t(f,[t(g,[])]),t(c,[]),t(b,[t(d,[]),t(e,[])])])).

% ---------------------------------------------------------------------
% tree/2 -- both directions agree (roundtrip)
% ---------------------------------------------------------------------
:- check('roundtrip example', (example_tree(T), tree(S, T), tree(S, T2),
         T == T2)).
:- check('roundtrip t(a,[t(b,[t(c,[])]),t(d,[])])',
         (T = t(a,[t(b,[t(c,[])]),t(d,[])]), tree(S, T), tree(S, T2),
          T == T2)).
:- check('roundtrip deep',
         (T = t(a,[t(b,[t(c,[t(d,[])])]),t(e,[])]), tree(S, T),
          tree(S, T2), T == T2)).
:- check('roundtrip repeated labels',
         (T = t(a,[t(a,[]),t(a,[t(a,[])])]), tree(S, T), tree(S, T2),
          T == T2)).
:- check('encode then decode',
         (T = t(x,[t(y,[]),t(z,[t(w,[])])]), tree(S, T), tree(S, T2),
          T == T2)).
:- check('decode then encode',
         (S = [a,b,c,^,^,d,^,e,^,^], tree(S, T), tree(S2, T), S == S2)).

% ---------------------------------------------------------------------
% tree/2 -- expected failures
% ---------------------------------------------------------------------
:- check_fail('not tree([], T)', tree([], _T)).
:- check_fail('not tree([a,b], T)', tree([a,b], _T)).
:- check_fail('not tree([a,^,b], T)', tree([a,^,b], _T)).

% ---------------------------------------------------------------------
% proved properties, checked at runtime
% ---------------------------------------------------------------------
:- check('forest_dl:forest', (forest_dl(F, [a,^,b,^,^], []),
         forest(F))).
:- check('forest_dl remainder', (forest_dl([t(a,[])], [a,^,^,q], R),
         R == [q])).
:- check('nnodes deep = 5',
         (T = t(a,[t(b,[t(c,[t(d,[])])]),t(e,[])]), nnodes(T, N),
          N == s(s(s(s(s(0))))))).
:- check('tree:termination on ground tree', (example_tree(T), istree(T))).

:- halt.
