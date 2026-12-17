:- set_prolog_flag(occurs_check,true).
:- ['../P04/p04'].   % my_length/2
:- ['../P17/p17'].   % split/4 (needed by p19)
:- ['../P19/p19'].   % nmod/3 (+ nat/1, plus/3, append/3)
:- ['../P03/p03'].   % element_at/3 (used by p20 tests only)
:- ['../P20/p20'].   % remove_at/4
:- [p23].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

% Choices are given as integers, converted to Peano.
test_sel(L, N, Cs, Expected) :-
    to_peano(N, PN), maplist(to_peano, Cs, PCs),
    (   rnd_select(L, PN, PCs, R), R == Expected
    ->  format("rnd_select(~w,~w,~w) = ~w  OK~n", [L, N, Cs, Expected])
    ;   format("rnd_select(~w,~w,~w) = ~w  FAIL~n", [L, N, Cs, Expected])
    ).

% choice 4 on 8 elements -> position 5 (e); 3 on 7 -> position 4 (d);
% 0 on 6 -> position 1 (a)
:- test_sel([a,b,c,d,e,f,g,h], 3, [4,3,0], [e,d,a]).
:- test_sel([a,b,c], 0, [], []).
:- test_sel([a,b,c], 3, [0,0,0], [a,b,c]).
:- test_sel([a,b,c], 3, [5,7,2], [c,b,a]).   % 5 mod 3 = 2, 7 mod 2 = 1, 2 mod 1 = 0
:- test_sel([a,b,c], 1, [4,9,9], [b]).       % extra choices are ignored

test_fail(L, N, Cs) :-
    to_peano(N, PN), maplist(to_peano, Cs, PCs),
    (   \+ rnd_select(L, PN, PCs, _)
    ->  format("rnd_select(~w,~w,~w) fails  OK~n", [L, N, Cs])
    ;   format("rnd_select(~w,~w,~w) should fail  FAIL~n", [L, N, Cs])
    ).

:- test_fail([a,b], 3, [0,0,0]).    % not enough elements
:- test_fail([a,b], 2, [0]).        % not enough choices

test_unique(L, N, Cs) :-
    to_peano(N, PN), maplist(to_peano, Cs, PCs),
    findall(R, rnd_select(L, PN, PCs, R), Rs),
    (   length(Rs, 1)
    ->  format("unique(~w,~w,~w)  OK~n", [L, N, Cs])
    ;   format("unique(~w,~w,~w)  FAIL~n", [L, N, Cs])
    ).

:- test_unique([a,b,c,d], 2, [1,1]).

% rnd_select:permutation and rnd_select:types, for random choice lists
% (SWI's random_between is used only to generate test data).
test_spec(L, N, Trials) :-
    length(L, Len),
    forall(between(1, Trials, _),
           (   length(Cs, N), maplist([C]>>random_between(0, 100, C), Cs),
               to_peano(N, PN), maplist(to_peano, Cs, PCs),
               rnd_select(L, PN, PCs, R), length(R, N), ground(R),
               msort(L, SL), msort(R, SR), subtract_once(SL, SR, Rest),
               length(Rest, RL), RL =:= Len - N
           )),
    format("spec rnd_select(~w,~w) x~w  OK~n", [L, N, Trials]), !.
test_spec(L, N, _) :- format("spec rnd_select(~w,~w)  FAIL~n", [L, N]).

subtract_once(L, [], L).
subtract_once(L, [X|Xs], R) :- select(X, L, L1), subtract_once(L1, Xs, R).

:- test_spec([a,b,c,d,e,f,g,h], 3, 50).
:- test_spec([a,a,b,b,c], 5, 50).

:- halt.
