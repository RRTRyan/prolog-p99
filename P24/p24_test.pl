:- set_prolog_flag(occurs_check,true).
% The library plus/3 is repeated in p19.pl and p22.pl: silence the redefinition warning.
:- multifile user:message_hook/3.
user:message_hook(redefined_procedure(static, _), warning, _).
:- ['../P04/p04'].   % my_length/2
:- ['../P17/p17'].   % split/4 (needed by p19)
:- ['../P19/p19'].   % nmod/3 (+ nat/1, plus/3, append/3)
:- ['../P03/p03'].
:- ['../P20/p20'].   % remove_at/4
:- ['../P22/p22'].   % range/3
:- ['../P23/p23'].   % rnd_select/4
:- [p24].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

test_lotto(N, M, Cs, Expected) :-
    to_peano(N, PN), to_peano(M, PM), maplist(to_peano, Cs, PCs),
    (   lotto(PN, PM, PCs, L), maplist(from_peano, L, NL), NL == Expected
    ->  format("lotto(~w,~w,~w) = ~w  OK~n", [N, M, Cs, Expected])
    ;   format("lotto(~w,~w,~w) = ~w  FAIL~n", [N, M, Cs, Expected])
    ).

% 1..49: choice 22 -> 23; then 1..22,24..49 (48 elems): choice 0 -> 1; ...
:- test_lotto(2, 49, [22,0], [23,1]).
:- test_lotto(3, 3, [0,0,0], [1,2,3]).
:- test_lotto(0, 5, [], []).

test_fail(N, M, Cs) :-
    to_peano(N, PN), to_peano(M, PM), maplist(to_peano, Cs, PCs),
    (   \+ lotto(PN, PM, PCs, _)
    ->  format("lotto(~w,~w,~w) fails  OK~n", [N, M, Cs])
    ;   format("lotto(~w,~w,~w) should fail  FAIL~n", [N, M, Cs])
    ).

:- test_fail(4, 3, [0,0,0,0]).   % more numbers than 1..M holds
:- test_fail(0, 0, []).          % 1..0 is empty: range fails

test_unique(N, M, Cs) :-
    to_peano(N, PN), to_peano(M, PM), maplist(to_peano, Cs, PCs),
    findall(L, lotto(PN, PM, PCs, L), Ls),
    (   length(Ls, 1)
    ->  format("unique(~w,~w,~w)  OK~n", [N, M, Cs])
    ;   format("unique(~w,~w,~w)  FAIL~n", [N, M, Cs])
    ).

:- test_unique(3, 10, [7,7,7]).

% lotto:types, lotto:range, lotto:nodup, lotto:ground on random choices
% (SWI's random_between only generates test data)
test_spec(N, M, Trials) :-
    forall(between(1, Trials, _),
           (   length(Cs, N), maplist([C]>>random_between(0, 1000, C), Cs),
               to_peano(N, PN), to_peano(M, PM), maplist(to_peano, Cs, PCs),
               lotto(PN, PM, PCs, L), ground(L), nodup(L), length(L, N),
               maplist(from_peano, L, NL),
               forall(member(X, NL), (1 =< X, X =< M)),
               sort(NL, S), length(S, N)
           )),
    format("spec lotto(~w,~w) x~w  OK~n", [N, M, Trials]), !.
test_spec(N, M, _) :- format("spec lotto(~w,~w)  FAIL~n", [N, M]).

:- test_spec(6, 49, 30).
:- test_spec(5, 5, 30).

% nodup/1
test_nodup(L, Exp) :-
    ( nodup(L) -> R = true ; R = false ),
    (   R == Exp
    ->  format("nodup(~w) = ~w  OK~n", [L, Exp])
    ;   format("nodup(~w) = ~w  FAIL~n", [L, Exp])
    ).

:- test_nodup([a,b,c], true).
:- test_nodup([a,b,a], false).
:- test_nodup([], true).

:- halt.
