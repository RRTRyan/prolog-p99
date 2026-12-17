:- set_prolog_flag(occurs_check,true).
:- ['../P04/p04'].   % my_length/2
:- ['../P09/p09'].   % pack/2
:- ['../P10/p10'].   % encode/2, transform/2
:- [p11].

% --- Peano helpers ---
from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

% Convert Peano counts in [[N,X]] entries to integers, keep plain elements.
readable([], []).
readable([E|R], [E1|R1]) :-
    (   E = [P,X], P = s(_) -> from_peano(P, N), E1 = [N,X] ; E1 = E ),
    readable(R, R1).

test_enc(L, Expected) :-
    (   encode_modified(L, R), readable(R, R1), R1 == Expected
    ->  format("encode_modified(~w) = ~w  OK~n", [L, Expected])
    ;   format("encode_modified(~w) = ~w  FAIL~n", [L, Expected])
    ).

:- test_enc([a,a,a,a,b,c,c,a,a,d,e,e,e,e], [[4,a],b,[2,c],[2,a],d,[4,e]]).
:- test_enc([], []).
:- test_enc([x], [x]).
:- test_enc([x,x], [[2,x]]).
:- test_enc([a,b,c], [a,b,c]).

test_fail(L, R) :-
    (   \+ encode_modified(L, R)
    ->  format("encode_modified(~w,~w) fails  OK~n", [L, R])
    ;   format("encode_modified(~w,~w) should fail  FAIL~n", [L, R])
    ).

:- test_fail([a], [[s(0),a]]).
:- test_fail([a,a], [a,a]).

test_unique(L) :-
    findall(R, encode_modified(L, R), Rs),
    (   length(Rs, 1)
    ->  format("unique(~w)  OK~n", [L])
    ;   format("unique(~w)  FAIL (got ~w)~n", [L, Rs])
    ).

:- test_unique([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).

test_ground(L) :-
    (   encode_modified(L, R), ground(R), is_list(R)
    ->  format("types_ground(~w)  OK~n", [L])
    ;   format("types_ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,a,b]).

% code/1 holds for every P10 encoding
test_code(L) :-
    (   encode(L, R), code(R)
    ->  format("code(encode(~w))  OK~n", [L])
    ;   format("code(encode(~w))  FAIL~n", [L])
    ).

:- test_code([a,a,b,c,c,c]).

% same number of entries as P10 encode
test_length(L) :-
    (   encode(L, R), encode_modified(L, Z), length(R, K), length(Z, K)
    ->  format("length(~w)  OK~n", [L])
    ;   format("length(~w)  FAIL~n", [L])
    ).

:- test_length([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).
:- test_length([]).

:- halt.
