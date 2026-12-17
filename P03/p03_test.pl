:- set_prolog_flag(occurs_check,true).
:- [p03].
% my_last/2 from P01, for the element_at:my_last link
% (singleton check silenced: p01.pl names an unused variable Y).
:- style_check(-singleton), ['../P01/p01'], style_check(+singleton).

% --- Peano helpers ---
to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

peano_length([], 0).
peano_length([_|L], s(N)) :- peano_length(L, N).

peano_less(0, s(_)).
peano_less(s(X), s(Y)) :- peano_less(X, Y).

peano_leq(0, _).
peano_leq(s(X), s(Y)) :- peano_leq(X, Y).

% --- Test element_at: basic functionality ---
test_at(L, K, Expected) :-
    to_peano(K, P),
    (   element_at(X, L, P), X == Expected
    ->  format("element_at(~w,~w) = ~w  OK~n", [L, K, Expected])
    ;   format("element_at(~w,~w) = ~w  FAIL~n", [L, K, Expected])
    ).

test_at_fail(L, K) :-
    to_peano(K, P),
    (   \+ element_at(_, L, P)
    ->  format("element_at(~w,~w) fails  OK~n", [L, K])
    ;   format("element_at(~w,~w) should fail  FAIL~n", [L, K])
    ).

:- test_at([a,b,c,d,e], 3, c).
:- test_at([a,b,c,d,e], 1, a).
:- test_at([a,b,c,d,e], 5, e).
:- test_at([a], 1, a).
:- test_at([x,x,y], 2, x).
:- test_at_fail([a,b,c], 0).
:- test_at_fail([a,b,c], 4).
:- test_at_fail([], 1).

% --- Test enumeration mode: element_at(X, L, K) with K unbound ---
test_enum(L) :-
    findall(X-K, (element_at(X, L, P), from_peano(P, K)), Pairs),
    findall(X-K, nth1(K, L, X), Expected),
    (   Pairs == Expected
    ->  format("enum(~w) = ~w  OK~n", [L, Pairs])
    ;   format("enum(~w) = ~w  FAIL (expected ~w)~n", [L, Pairs, Expected])
    ).

:- test_enum([a,b,c]).
:- test_enum([]).

% --- Test types: element_at(X,L,K) => nat(K) ---
test_types(L) :-
    (   forall(element_at(_, L, P), peano_length(_, P))
    ->  format("types(~w)  OK~n", [L])
    ;   format("types(~w)  FAIL~n", [L])
    ).

:- test_types([a,b,c]).
:- test_types([1,2,3,4,5]).

% --- Test ground: ground L => ground X ---
test_ground(L, K) :-
    to_peano(K, P),
    (   element_at(X, L, P), ground(X)
    ->  format("ground(~w,~w)  OK~n", [L, K])
    ;   format("ground(~w,~w)  FAIL~n", [L, K])
    ).

:- test_ground([a,b,c], 2).
:- test_ground([1,2,3], 3).

% --- Test member: element_at(X,L,K) => member(X,L) ---
test_member(L) :-
    (   forall(element_at(X, L, _), member(X, L))
    ->  format("member(~w)  OK~n", [L])
    ;   format("member(~w)  FAIL~n", [L])
    ).

:- test_member([a,b,c]).
:- test_member([1,2,3,4]).

% --- Test uniqueness: exactly one answer for fixed L, K ---
test_unique(L, K) :-
    to_peano(K, P),
    findall(X, element_at(X, L, P), Xs),
    (   length(Xs, 1)
    ->  format("unique(~w,~w)  OK~n", [L, K])
    ;   format("unique(~w,~w)  FAIL (got ~w)~n", [L, K, Xs])
    ).

:- test_unique([a,b,c], 1).
:- test_unique([a,b,c], 3).
:- test_unique([a,a,a], 2).

% --- Test bound: element_at(X,L,K) & length(L,N) => K =< N ---
test_bound(L) :-
    peano_length(L, N),
    (   forall(element_at(_, L, P), peano_leq(P, N))
    ->  format("bound(~w)  OK~n", [L])
    ;   format("bound(~w)  FAIL~n", [L])
    ).

:- test_bound([a,b,c]).
:- test_bound([a]).

% --- Test append: element_at(X,L,s(N)) => L = L1++[X|L2], length(L1,N) ---
test_append(L, K) :-
    to_peano(K, s(N)),
    (   element_at(X, L, s(N)), append(L1, [X|_], L), peano_length(L1, N)
    ->  format("append(~w,~w)  OK~n", [L, K])
    ;   format("append(~w,~w)  FAIL~n", [L, K])
    ).

:- test_append([a,b,c,d], 1).
:- test_append([a,b,c,d], 4).

% --- Test append converse ---
test_append_converse(L1, X, L2) :-
    append(L1, [X|L2], L), peano_length(L1, N),
    (   element_at(X, L, s(N))
    ->  format("append_converse(~w,~w,~w)  OK~n", [L1, X, L2])
    ;   format("append_converse(~w,~w,~w)  FAIL~n", [L1, X, L2])
    ).

:- test_append_converse([], a, [b,c]).
:- test_append_converse([p,q], a, []).

% --- Test existence: K < length(L) => element_at(_, L, s(K)) ---
test_existence(L) :-
    peano_length(L, N),
    (   forall(peano_less(K, N), element_at(_, L, s(K)))
    ->  format("existence(~w)  OK~n", [L])
    ;   format("existence(~w)  FAIL~n", [L])
    ).

:- test_existence([a]).
:- test_existence([a,b,c,d]).

% --- Test link with P01: my_last(X,L) & length(L,N) => element_at(X,L,N) ---
test_my_last(L) :-
    peano_length(L, N),
    (   my_last(X, L), element_at(Y, L, N), X == Y
    ->  format("my_last_link(~w)  OK~n", [L])
    ;   format("my_last_link(~w)  FAIL~n", [L])
    ).

:- test_my_last([a]).
:- test_my_last([a,b,c]).

:- halt.
