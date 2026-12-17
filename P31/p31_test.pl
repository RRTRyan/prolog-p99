:- set_prolog_flag(occurs_check,true).
:- ['../P19/p19'].   % nmod/3
:- [p31].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

test_prime(N, Exp) :-
    to_peano(N, P),
    ( is_prime(P) -> R = true ; R = false ),
    (   R == Exp
    ->  format("is_prime(~w) = ~w  OK~n", [N, Exp])
    ;   format("is_prime(~w) = ~w  FAIL~n", [N, Exp])
    ).

:- test_prime(7, true).
:- test_prime(0, false).
:- test_prime(1, false).
:- test_prime(2, true).
:- test_prime(9, false).
:- test_prime(29, true).

% is_prime:sound/complete: agrees with the definition (no divisor in [2,N))
ref_prime(N) :- N >= 2, \+ (between(2, N, D), D < N, N mod D =:= 0).

test_range :-
    findall(N, (between(0, 40, N), to_peano(N, P), is_prime(P)), Ps),
    findall(N, (between(0, 40, N), ref_prime(N)), Rs),
    (   Ps == Rs
    ->  format("primes up to 40 = ~w  OK~n", [Ps])
    ;   format("primes up to 40  FAIL (~w vs ~w)~n", [Ps, Rs])
    ).

:- test_range.

% Deterministic: at most one success
test_det(N) :-
    to_peano(N, P), findall(x, is_prime(P), L),
    (   length(L, 1)
    ->  format("is_prime(~w) succeeds once  OK~n", [N])
    ;   format("is_prime(~w) succeeds once  FAIL~n", [N])
    ).

:- test_det(13).

% no_factor/2
test_nf :-
    to_peano(15, P15), to_peano(4, D4), to_peano(6, D6),
    (   no_factor(P15, D6), \+ no_factor(P15, D4)
    ->  writeln('no_factor(15,6) yes, no_factor(15,4) no  OK')
    ;   writeln('no_factor  FAIL')
    ).

:- test_nf.

:- halt.
