% P41: A list of Goldbach compositions.  Printing is not allowed (pure ISO
% subset), so the compositions are returned as a list of [N,P,Q] with
% N = P + Q, for every even N >= 4 in the range A..B.
% Uses range/3 (P22) and goldbach/2 (P40).
goldbach_list(A, B, L) :- range(A, B, R), gb_evens(R, L).

% Only the compositions whose smaller prime P is greater than Limit.
goldbach_list(A, B, Limit, L) :- goldbach_list(A, B, L0), above(L0, Limit, L).

gb_evens([], []).
gb_evens([N|Ns], L) :-
    (   big_even(N) ->
        goldbach(N, G),
        L = [[N|G]|L1]
    ;   L = L1
    ),
    gb_evens(Ns, L1).

% big_even(N): N is even and N >= 4.
big_even(N) :- s(s(s(s(0)))) @=< N, even(N).

even(0).
even(s(s(N))) :- even(N).

above([], _Limit, []).
above([[N,P,Q]|Es], Limit, L) :-
    (   Limit @< P ->
        L = [[N,P,Q]|L1]
    ;   L = L1
    ),
    above(Es, Limit, L1).
