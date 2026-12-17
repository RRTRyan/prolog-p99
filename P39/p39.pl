% P39: A list of prime numbers: the primes in the range A..B (Peano).
% Uses range/3 from P22 and is_prime/1 from P31 (load ../P22/p22.pl,
% ../P19/p19.pl and ../P31/p31.pl first).
prime_list(A, B, L) :- range(A, B, R), filter_primes(R, L).

% filter_primes(R, L): L consists of the primes in R, in the same order.
filter_primes([], []).
filter_primes([X|Xs], L) :-
    (   is_prime(X) ->
        L = [X|L1]
    ;   L = L1
    ),
    filter_primes(Xs, L1).
