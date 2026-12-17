:- set_prolog_flag(occurs_check,true).
% The library predicates repeated in the loaded files: silence redefinitions.
:- multifile user:message_hook/3.
user:message_hook(redefined_procedure(static, _), warning, _).
:- ['../P04/p04'].   % my_length/2
:- ['../P17/p17'].   % split/4 (needed by p19)
:- ['../P19/p19'].   % nmod/3 (+ nat/1, plus/3, append/3)
:- ['../P03/p03'].
:- ['../P20/p20'].   % remove_at/4
:- ['../P23/p23'].   % rnd_select/4
:- [p25].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

test_permu(L, Cs, Expected) :-
    maplist(to_peano, Cs, PCs),
    (   rnd_permu(L, PCs, P), P == Expected
    ->  format("rnd_permu(~w,~w) = ~w  OK~n", [L, Cs, Expected])
    ;   format("rnd_permu(~w,~w) = ~w  FAIL~n", [L, Cs, Expected])
    ).

:- test_permu([a,b,c,d,e,f], [1,0,1,0,0,0], [b,a,d,c,e,f]).
:- test_permu([a,b,c], [0,0,0], [a,b,c]).
:- test_permu([a,b,c], [2,1,0], [c,b,a]).
:- test_permu([], [], []).

test_fail(L, Cs) :-
    maplist(to_peano, Cs, PCs),
    (   \+ rnd_permu(L, PCs, _)
    ->  format("rnd_permu(~w,~w) fails  OK~n", [L, Cs])
    ;   format("rnd_permu(~w,~w) should fail  FAIL~n", [L, Cs])
    ).

:- test_fail([a,b,c], [0,0]).   % not enough random numbers

test_unique(L, Cs) :-
    maplist(to_peano, Cs, PCs),
    findall(P, rnd_permu(L, PCs, P), Ps),
    (   length(Ps, 1)
    ->  format("unique(~w,~w)  OK~n", [L, Cs])
    ;   format("unique(~w,~w)  FAIL~n", [L, Cs])
    ).

:- test_unique([a,b,c,d], [3,5,8,1]).

% rnd_permu:permutation / types / ground on random choices
% (SWI's random_between only generates test data)
test_spec(L, Trials) :-
    length(L, N),
    forall(between(1, Trials, _),
           (   length(Cs, N), maplist([C]>>random_between(0, 100, C), Cs),
               maplist(to_peano, Cs, PCs),
               rnd_permu(L, PCs, P), ground(P), length(P, N),
               msort(L, S), msort(P, S)
           )),
    format("spec rnd_permu(~w) x~w  OK~n", [L, Trials]), !.
test_spec(L, _) :- format("spec rnd_permu(~w)  FAIL~n", [L]).

:- test_spec([a,b,c,d,e,f], 50).
:- test_spec([x,x,y], 30).

% All 6 permutations of [a,b,c] are reachable
test_all :-
    findall(P, ( member(C1,[0,1,2]), member(C2,[0,1]),
                 maplist(to_peano, [C1,C2,0], PCs), rnd_permu([a,b,c], PCs, P) ), Ps),
    sort(Ps, S),
    (   length(S, 6)
    ->  writeln('all 6 permutations of [a,b,c] reachable  OK')
    ;   writeln('all 6 permutations of [a,b,c] reachable  FAIL')
    ).

:- test_all.

:- halt.
