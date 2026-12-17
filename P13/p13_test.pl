:- set_prolog_flag(occurs_check,true).
:- ['../P04/p04'].   % my_length/2
:- ['../P09/p09'].   % pack/2, transfer/4
:- ['../P10/p10'].   % encode/2
:- ['../P11/p11'].   % encode_modified/2
:- ['../P12/p12'].   % decode_modified/2
:- [p13].

% --- Peano helpers ---
from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

readable([], []).
readable([E|R], [E1|R1]) :-
    (   E = [P,X], P = s(_) -> from_peano(P, N), E1 = [N,X] ; E1 = E ),
    readable(R, R1).

test_enc(L, Expected) :-
    (   encode_direct(L, R), readable(R, R1), R1 == Expected
    ->  format("encode_direct(~w) = ~w  OK~n", [L, Expected])
    ;   format("encode_direct(~w) = ~w  FAIL~n", [L, Expected])
    ).

:- test_enc([a,a,a,a,b,c,c,a,a,d,e,e,e,e], [[4,a],b,[2,c],[2,a],d,[4,e]]).
:- test_enc([], []).
:- test_enc([x], [x]).
:- test_enc([x,x], [[2,x]]).
:- test_enc([a,b,c], [a,b,c]).

test_fail(L, R) :-
    (   \+ encode_direct(L, R)
    ->  format("encode_direct(~w,~w) fails  OK~n", [L, R])
    ;   format("encode_direct(~w,~w) should fail  FAIL~n", [L, R])
    ).

:- test_fail([a,a], [a,a]).

% count/4
test_count(X, Xs, EYs, EN) :-
    (   count(X, Xs, Ys, N), from_peano(N, K), Ys == EYs, K == EN
    ->  format("count(~w,~w) = ~w,~w  OK~n", [X, Xs, EYs, EN])
    ;   format("count(~w,~w) = ~w,~w  FAIL~n", [X, Xs, EYs, EN])
    ).

:- test_count(a, [a,a,b,a], [b,a], 3).
:- test_count(a, [], [], 1).
:- test_count(a, [b], [b], 1).

% Equivalence with P11 (main theorem)
test_equiv(L) :-
    (   encode_direct(L, Z1), encode_modified(L, Z2), Z1 == Z2
    ->  format("encode_direct = encode_modified on ~w  OK~n", [L])
    ;   format("encode_direct = encode_modified on ~w  FAIL~n", [L])
    ).

:- test_equiv([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).
:- test_equiv([]).
:- test_equiv([1,1,2,3,3,3,3]).

test_unique(L) :-
    findall(R, encode_direct(L, R), Rs),
    (   length(Rs, 1)
    ->  format("unique(~w)  OK~n", [L])
    ;   format("unique(~w)  FAIL (got ~w)~n", [L, Rs])
    ).

:- test_unique([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).

test_ground(L) :-
    (   encode_direct(L, R), ground(R), is_list(R)
    ->  format("types_ground(~w)  OK~n", [L])
    ;   format("types_ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,a,b]).

% Round trip with P12
test_roundtrip(L) :-
    (   encode_direct(L, Z), decode_modified(Z, L2), L2 == L
    ->  format("roundtrip(~w)  OK~n", [L])
    ;   format("roundtrip(~w)  FAIL~n", [L])
    ).

:- test_roundtrip([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).

:- halt.
