:- set_prolog_flag(occurs_check,true).
:- ['../P04/p04'].   % my_length/2
:- ['../P09/p09'].   % pack/2, concat/2
:- ['../P10/p10'].   % encode/2, replicate/3, decode/2
:- ['../P11/p11'].   % encode_modified/2, code/1, nat/1
:- [p12].

% --- Peano helpers ---
to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

% Convert integer counts [N,X] (N >= 2) to Peano, keep plain elements.
peano_code([], []).
peano_code([E|R], [E1|R1]) :-
    (   E = [N,X], integer(N) -> to_peano(N, P), E1 = [P,X] ; E1 = E ),
    peano_code(R, R1).

test_dec(Code, Expected) :-
    peano_code(Code, Z),
    (   decode_modified(Z, L), L == Expected
    ->  format("decode_modified(~w) = ~w  OK~n", [Code, Expected])
    ;   format("decode_modified(~w) = ~w  FAIL~n", [Code, Expected])
    ).

:- test_dec([[4,a],b,[2,c],[2,a],d,[4,e]], [a,a,a,a,b,c,c,a,a,d,e,e,e,e]).
:- test_dec([], []).
:- test_dec([x], [x]).
:- test_dec([[3,x]], [x,x,x]).
:- test_dec([a,b,c], [a,b,c]).

% A plain entry that has the shape of a pair is read as a pair.
:- test_dec([[2,a]], [a,a]).

test_unique(Code) :-
    peano_code(Code, Z),
    findall(L, decode_modified(Z, L), Ls),
    (   length(Ls, 1)
    ->  format("unique(~w)  OK~n", [Code])
    ;   format("unique(~w)  FAIL (got ~w)~n", [Code, Ls])
    ).

:- test_unique([[4,a],b,[2,c]]).
:- test_unique([[2,a]]).

% mcode/1: well-formed modified codes
test_mcode(Code, Expected) :-
    peano_code(Code, Z),
    (   ( mcode(Z) -> R = yes ; R = no ), R == Expected
    ->  format("mcode(~w) = ~w  OK~n", [Code, Expected])
    ;   format("mcode(~w) = ~w  FAIL~n", [Code, Expected])
    ).

:- test_mcode([[4,a],b,[2,c]], yes).
:- test_mcode([], yes).

% [s(0),a] is not a pair (count < 2), so it is an ordinary entry
:- ( mcode([[s(0),a]]) -> writeln('mcode([[s(0),a]]) = yes  OK') ; writeln('mcode([[s(0),a]])  FAIL') ).

% unmodify inverts modify (P11)
test_unmodify(L) :-
    (   encode(L, R), encode_modified(L, Z), unmodify(Z, R1), R1 == R
    ->  format("unmodify(encode_modified(~w)) = encode(~w)  OK~n", [L, L])
    ;   format("unmodify(encode_modified(~w)) = encode(~w)  FAIL~n", [L, L])
    ).

:- test_unmodify([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).

% Round trip (main theorem): elements are not pair-shaped
test_roundtrip(L) :-
    (   encode_modified(L, Z), decode_modified(Z, L2), L2 == L
    ->  format("roundtrip(~w)  OK~n", [L])
    ;   format("roundtrip(~w)  FAIL~n", [L])
    ).

:- test_roundtrip([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).
:- test_roundtrip([]).
:- test_roundtrip([1,2,2,3,3,3]).

% Why the precondition is needed: a pair-shaped element breaks the round trip
test_counterexample :-
    L = [[s(s(0)),a]],
    (   encode_modified(L, Z), decode_modified(Z, L2), L2 \== L
    ->  format("counterexample(~w) decodes to something else  OK~n", [L])
    ;   format("counterexample(~w)  FAIL~n", [L])
    ).

:- test_counterexample.

test_ground(Code) :-
    peano_code(Code, Z),
    (   decode_modified(Z, L), ground(L), is_list(L)
    ->  format("types_ground(~w)  OK~n", [Code])
    ;   format("types_ground(~w)  FAIL~n", [Code])
    ).

:- test_ground([[2,a],b]).

:- halt.
