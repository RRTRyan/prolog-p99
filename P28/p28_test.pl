:- set_prolog_flag(occurs_check,true).
:- ['../P04/p04'].   % my_length/2
:- [p28].

% @< and @=< are the LPTP nat order; on Peano numerals SWI's standard order
% of terms coincides with it.

input([[a,b,c],[d,e],[f,g,h],[d,e],[i,j,k,l],[m,n],[o]]).

test_lsort :-
    input(L),
    (   lsort(L, S), S == [[o],[d,e],[d,e],[m,n],[a,b,c],[f,g,h],[i,j,k,l]]
    ->  writeln('lsort(example)  OK')
    ;   writeln('lsort(example)  FAIL')
    ).

:- test_lsort.

test_lfsort :-
    input(L),
    (   lfsort(L, S), S == [[i,j,k,l],[o],[a,b,c],[f,g,h],[d,e],[d,e],[m,n]]
    ->  writeln('lfsort(example)  OK')
    ;   writeln('lfsort(example)  FAIL')
    ).

:- test_lfsort.

test_edge(P, L, E) :-
    G =.. [P, L, S],
    (   call(G), S == E
    ->  format("~w(~w) = ~w  OK~n", [P, L, E])
    ;   format("~w(~w) = ~w  FAIL~n", [P, L, E])
    ).

:- test_edge(lsort, [], []).
:- test_edge(lfsort, [], []).
:- test_edge(lsort, [[a,b],[c]], [[c],[a,b]]).
:- test_edge(lsort, [[b],[a]], [[b],[a]]).          % stable

test_unique(P) :-
    input(L), G =.. [P, L, S],
    findall(S, G, Ss),
    (   length(Ss, 1)
    ->  format("~w unique  OK~n", [P])
    ;   format("~w unique  FAIL~n", [P])
    ).

:- test_unique(lsort).
:- test_unique(lfsort).

% permutation + sortedness (lsorted / fsorted) + types/ground
test_spec(P, Sorted) :-
    input(L), G =.. [P, L, S], call(G),
    (   msort(L, X), msort(S, X), ground(S), lists(S),
        ( Sorted == lsorted -> lsorted(S) ; fsorted(L, S) )
    ->  format("spec ~w (permutation, ~w)  OK~n", [P, Sorted])
    ;   format("spec ~w  FAIL~n", [P])
    ).

:- test_spec(lsort, lsorted).
:- test_spec(lfsort, fsorted).

% lfreq/3
test_lfreq :-
    input(L),
    (   lfreq([x,y], L, F), F == s(s(s(0))), lfreq([x], L, G), G == s(0)
    ->  writeln('lfreq  OK')
    ;   writeln('lfreq  FAIL')
    ).

:- test_lfreq.

:- halt.
