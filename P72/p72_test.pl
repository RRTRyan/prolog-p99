:- set_prolog_flag(occurs_check,true).
:- [p72].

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

% The example tree of P70 and its bottom-up sequence.
example_tree(T) :-
    T = t(a,[t(f,[t(g,[])]),t(c,[]),t(b,[t(d,[]),t(e,[])])]).
example_seq(S) :- S = [g,f,c,d,e,b,a].

% ---------------------------------------------------------------------
% mtree/1 and mforest/1 (specification predicates)
% ---------------------------------------------------------------------
:- check('mtree(t(a,[]))', mtree(t(a,[]))).
:- check('mtree(example)', (example_tree(T), mtree(T))).
:- check('mtree nested', mtree(t(a,[t(b,[t(c,[])]),t(d,[])]))).
:- check_fail('not mtree(foo)', mtree(foo)).
:- check_fail('not mtree(t(a,b))', mtree(t(a,b))).
:- check_fail('not mtree(t(a,[b]))', mtree(t(a,[b]))).
:- check('mforest([])', mforest([])).
:- check('mforest of two trees', mforest([t(a,[]),t(b,[t(c,[])])])).
:- check_fail('not mforest([a])', mforest([a])).
:- check_fail('not mforest(t(a,[]))', mforest(t(a,[]))).

% ---------------------------------------------------------------------
% bottom_up/2
% ---------------------------------------------------------------------
:- check('bottom_up(t(a,[])) = [a]', (bottom_up(t(a,[]), S), S == [a])).
:- check('bottom_up leaf chain = [c,b,a]',
         (bottom_up(t(a,[t(b,[t(c,[])])]), S), S == [c,b,a])).
:- check('bottom_up two children = [b,c,a]',
         (bottom_up(t(a,[t(b,[]),t(c,[])]), S), S == [b,c,a])).
:- check('bottom_up example = [g,f,c,d,e,b,a]',
         (example_tree(T), bottom_up(T, S), example_seq(S0), S == S0)).
:- check('bottom_up deep = [d,c,b,e,a]',
         (bottom_up(t(a,[t(b,[t(c,[t(d,[])])]),t(e,[])]), S),
          S == [d,c,b,e,a])).

% ---------------------------------------------------------------------
% bu_forest/2
% ---------------------------------------------------------------------
:- check('bu_forest([]) = []', (bu_forest([], S), S == [])).
:- check('bu_forest([t(a,[]),t(b,[t(c,[])])]) = [a,c,b]',
         (bu_forest([t(a,[]),t(b,[t(c,[])])], S), S == [a,c,b])).
:- check('bu_forest of example children',
         (example_tree(t(_X, F)), bu_forest(F, S),
          S == [g,f,c,d,e,b])).

% ---------------------------------------------------------------------
% append/3 (library predicate included in p72.pl)
% ---------------------------------------------------------------------
:- check('append([a],[b,c]) = [a,b,c]',
         (append([a],[b,c], S), S == [a,b,c])).
:- check('append splits', (append(A, B, [a,b,c]), A == [a], B == [b,c])).

% ---------------------------------------------------------------------
% proved properties, checked at runtime
% ---------------------------------------------------------------------
% bu:types -- the sequence is a list
:- check('bu:types bottom_up', (example_tree(T), bottom_up(T, S), is_list(S))).
:- check('bu:types bu_forest',
         (example_tree(t(_X, F)), bu_forest(F, S), is_list(S))).

% bu:termination -- ground well-formed trees terminate
:- check('bu:termination', (example_tree(T), mtree(T), bottom_up(T, _S))).

% bu:existence -- every well-formed tree has a sequence
:- check('bu:existence', (example_tree(T), mtree(T), bottom_up(T, _S))).

% bu:uniqueness -- the sequence is unique for a given tree
:- check('bu:uniqueness',
         (example_tree(T), findall(S, bottom_up(T, S), L),
          L = [S], example_seq(S0), S == S0)).
:- check('bu:uniqueness bu_forest',
         (example_tree(t(_X, F)), findall(S, bu_forest(F, S), L),
          L = [_S])).

% ---------------------------------------------------------------------
% backward direction: the inverse is not unique, and the search does
% not terminate (bu_forest generates forests of unbounded length before
% append constrains the sequence).  A depth limit shows one inverse.
% ---------------------------------------------------------------------
:- check('inverse not unique',
         (bottom_up(t(c,[t(a,[]),t(b,[])]), S1),
          bottom_up(t(c,[t(b,[t(a,[])])]), S2),
          S1 == [a,b,c], S2 == [a,b,c],
          t(c,[t(a,[]),t(b,[])]) \== t(c,[t(b,[t(a,[])])]))).
:- check('backward first solution (depth limited)',
         (call_with_depth_limit(bottom_up(T, [a]), 60, R),
          R \== depth_limit_exceeded, T == t(a,[]))).

:- halt.
