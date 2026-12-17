:- set_prolog_flag(occurs_check,true).
:- multifile user:message_hook/3.
user:message_hook(redefined_procedure(static, _), warning, _).
:- ['../P04/p04'].   % my_length/2 (used by sizes/2)
:- ['../P26/p26'].   % combination/3 (for the comb:combination check)
:- [p27].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

people([aldo,beat,carla,david,evi,flip,gary,hugo,ida]).

test_group3_first :-
    people(L),
    (   group3(L, G1, G2, G3), G1 == [aldo,beat], G2 == [carla,david,evi],
        G3 == [flip,gary,hugo,ida]
    ->  writeln('group3 first solution  OK')
    ;   writeln('group3 first solution  FAIL')
    ).

:- test_group3_first.

% Number of solutions = multinomial coefficient
test_count3 :-
    people(L),
    aggregate_all(count, group3(L, _, _, _), C),
    (   C =:= 1260
    ->  writeln('|group3| = 9!/(2!3!4!) = 1260  OK')
    ;   format("|group3| = 1260  FAIL (got ~w)~n", [C])
    ).

:- test_count3.

test_group_first :-
    people(L), maplist(to_peano, [2,2,5], Ns),
    (   group(L, Ns, Gs), Gs == [[aldo,beat],[carla,david],[evi,flip,gary,hugo,ida]]
    ->  writeln('group(...,[2,2,5]) first solution  OK')
    ;   writeln('group(...,[2,2,5]) first solution  FAIL')
    ).

:- test_group_first.

test_count(Sizes, Expected) :-
    people(L), maplist(to_peano, Sizes, Ns),
    aggregate_all(count, group(L, Ns, _), C),
    (   C =:= Expected
    ->  format("|group(~w)| = ~w  OK~n", [Sizes, Expected])
    ;   format("|group(~w)| = ~w  FAIL (got ~w)~n", [Sizes, Expected, C])
    ).

:- test_count([2,2,5], 756).
:- test_count([9], 1).

test_fail(Sizes) :-
    people(L), maplist(to_peano, Sizes, Ns),
    (   \+ group(L, Ns, _)
    ->  format("group(~w) fails (sizes do not sum to 9)  OK~n", [Sizes])
    ;   format("group(~w) should fail  FAIL~n", [Sizes])
    ).

:- test_fail([2,2,2]).
:- test_fail([5,5]).

% group:permutation, group:sizes, group:ground, group:combination on all
% solutions of a small instance
test_spec :-
    L = [a,b,c,d,e], maplist(to_peano, [2,1,2], Ns),
    forall(group(L, Ns, Gs),
           (   append(Gs, F), msort(F, S), msort(L, S), ground(Gs),
               sizes(Gs, Ns),
               Gs = [G1|_], Ns = [N1|_], combination(N1, L, G1)
           )),
    writeln('spec group([a,b,c,d,e],[2,1,2]) on all solutions  OK'), !.
test_spec :- writeln('spec group  FAIL').

:- test_spec.

% comb/4
test_comb :-
    findall(C-R, comb(s(0), [a,b,c], C, R), Rs),
    (   Rs == [[a]-[b,c], [b]-[a,c], [c]-[a,b]]
    ->  writeln('comb(1,[a,b,c],C,R)  OK')
    ;   writeln('comb(1,[a,b,c],C,R)  FAIL')
    ).

:- test_comb.

% nsum/2
test_nsum :-
    maplist(to_peano, [2,3,4], Ns), to_peano(9, Nine),
    (   nsum(Ns, S), S == Nine
    ->  writeln('nsum([2,3,4]) = 9  OK')
    ;   writeln('nsum([2,3,4]) = 9  FAIL')
    ).

:- test_nsum.

:- halt.
