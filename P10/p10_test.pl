:- set_prolog_flag(occurs_check,true).
:- ['../P04/p04'].   % my_length/2
:- ['../P09/p09'].   % pack/2, transfer/4, concat/2, run/1, append/3
:- [p10].

% --- Peano helpers ---
to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

% Convert [[PeanoN,X],...] to [[IntN,X],...] for readable comparisons.
code_to_int([], []).
code_to_int([[P,X]|R], [[N,X]|R1]) :- from_peano(P, N), code_to_int(R, R1).

% --- Test encode: basic functionality ---
test_enc(L, Expected) :-
    (   encode(L, R), code_to_int(R, R1), R1 == Expected
    ->  format("encode(~w) = ~w  OK~n", [L, Expected])
    ;   format("encode(~w) = ~w  FAIL~n", [L, Expected])
    ).

:- test_enc([a,a,a,a,b,c,c,a,a,d,e,e,e,e], [[4,a],[1,b],[2,c],[2,a],[1,d],[4,e]]).
:- test_enc([], []).
:- test_enc([x], [[1,x]]).
:- test_enc([x,x,x], [[3,x]]).
:- test_enc([a,b,a], [[1,a],[1,b],[1,a]]).

test_enc_fail(L, R) :-
    (   \+ encode(L, R)
    ->  format("encode(~w,~w) fails  OK~n", [L, R])
    ;   format("encode(~w,~w) should fail  FAIL~n", [L, R])
    ).

:- test_enc_fail([a,a], [[s(0),a],[s(0),a]]).

% --- Test types and ground ---
test_types(L) :-
    (   encode(L, R), is_list(R), ground(R)
    ->  format("types_ground(~w)  OK~n", [L])
    ;   format("types_ground(~w)  FAIL~n", [L])
    ).

:- test_types([a,a,b]).

% --- Test uniqueness ---
test_unique(L) :-
    findall(R, encode(L, R), Rs),
    (   length(Rs, 1)
    ->  format("unique(~w)  OK~n", [L])
    ;   format("unique(~w)  FAIL (got ~w)~n", [L, Rs])
    ).

:- test_unique([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).
:- test_unique([]).

% --- Test replicate ---
test_replicate(K, X, Expected) :-
    to_peano(K, N),
    (   replicate(N, X, L), L == Expected
    ->  format("replicate(~w,~w) = ~w  OK~n", [K, X, Expected])
    ;   format("replicate(~w,~w) = ~w  FAIL~n", [K, X, Expected])
    ).

:- test_replicate(3, a, [a,a,a]).
:- test_replicate(0, a, []).

% --- Test decode on a hand-written code ---
test_decode(Code, Expected) :-
    (   decode(Code, L), L == Expected
    ->  format("decode(~w) = ~w  OK~n", [Code, Expected])
    ;   format("decode(~w) = ~w  FAIL~n", [Code, Expected])
    ).

:- test_decode([[s(s(0)),a],[s(0),b]], [a,a,b]).
:- test_decode([], []).

% --- Test round trip: decode(encode(L)) = L ---
test_roundtrip(L) :-
    (   encode(L, R), decode(R, L2), L2 == L
    ->  format("roundtrip(~w)  OK~n", [L])
    ;   format("roundtrip(~w)  FAIL~n", [L])
    ).

:- test_roundtrip([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).
:- test_roundtrip([]).
:- test_roundtrip([1,2,2,3,3,3]).

% --- Test that every count matches the pack length ---
test_counts(L) :-
    pack(L, P), encode(L, R),
    (   maplist([Run,[N,X]]>>(Run = [X|_], my_length(Run, N)), P, R)
    ->  format("counts(~w)  OK~n", [L])
    ;   format("counts(~w)  FAIL~n", [L])
    ).

:- test_counts([a,a,b,c,c,c]).

:- halt.
