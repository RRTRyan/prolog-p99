% P34: Euler's totient function phi(M): the number of R with 1 =< R =< M
% that are coprime to M.  Uses coprime/2 (P33), gcd/3 (P32).
totient_phi(M, Phi) :- count_coprime(M, M, Phi).

% count_coprime(K, M, C): C is the number of R in 1..K with coprime(R, M).
count_coprime(0, _M, 0).
count_coprime(s(K), M, C) :-
    count_coprime(K, M, C0),
    (   coprime(s(K), M) ->
        C = s(C0)
    ;   C = C0
    ).
