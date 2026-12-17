:- set_prolog_flag(occurs_check,true).
:- multifile user:message_hook/3.
user:message_hook(redefined_procedure(static, _), warning, _).
:- ['../P04/p04'].   % my_length/2
:- ['../P09/p09'].   % pack/2
:- ['../P10/p10'].   % encode/2
:- ['../P19/p19'].   % nmod/3
:- ['../P31/p31'].   % is_prime/1
:- ['../P32/p32'].   % gcd/3
:- ['../P33/p33'].   % coprime/2
:- ['../P34/p34'].   % totient_phi/2
:- ['../P35/p35'].   % prime_factors/2
:- ['../P36/p36'].   % prime_factors_mult/2
:- ['../P37/p37'].   % totient_phi_2/2
:- [p38].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).
from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

check(Name, Goal) :-
    (   call(Goal) -> format("~w  OK~n", [Name]) ; format("~w  FAIL~n", [Name]) ).

inferences(Goal, I) :-
    statistics(inferences, I0), call(Goal), statistics(inferences, I1), I is I1 - I0.

% The comparison asked for by P38, on 1090 (10090 is too slow in Peano arithmetic).
compare(N) :-
    to_peano(N, P),
    inferences(totient_phi(P, A), I1),
    inferences(totient_phi_2(P, B), I2),
    from_peano(A, PhiA), from_peano(B, PhiB),
    format("  n = ~w: P34 phi = ~w (~w inferences), P37 phi = ~w (~w inferences)~n",
           [N, PhiA, I1, PhiB, I2]),
    PhiA =:= PhiB, I2 < I1.

:- check('P37 agrees with P34 and needs fewer inferences on 1090', compare(1090)).

% phi_agree:prime
prime_ok :- \+ ( between(2, 40, M), to_peano(M, PM), is_prime(PM),
                 \+ ( phi_agree(PM, Phi), from_peano(Phi, F), F =:= M - 1 ) ).
:- check('phi_agree(p, p-1) for primes up to 40', prime_ok).

% agreement for all n in 1..60 (not proved in general: needs multiplicativity)
all_ok :- \+ ( between(1, 60, M), to_peano(M, PM), \+ phi_agree(PM, _) ).
:- check('phi_agree(n,_) succeeds for all n in 1..60', all_ok).

:- check('phi_agree(0,_) fails (P37 undefined on 0)', \+ phi_agree(0, _)).

:- halt.
