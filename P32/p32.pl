% P32: Greatest common divisor of two natural numbers (Peano), by
% Euclid's algorithm. The solution is the LPTP library predicate gcd/3
% ($(lib)/nat/gcd.pl), Euclid's algorithm by repeated subtraction. It is
% repeated here for testing and is therefore not in p32.gr.
gcd(X, Y, D) :-
    (   X @=< Y ->
        gcd_leq(X, Y, D)
    ;   gcd_leq(Y, X, D)
    ).

gcd_leq(X, Y, D) :-
    (   X = 0 ->
        D = Y
    ;   plus(X, Z, Y),
        gcd(X, Z, D)
    ).

% --- LPTP library predicate, repeated for testing ---
plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).
