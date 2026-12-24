:- set_prolog_flag(occurs_check,true).
:- ['../P19/p19'].
:- [p61].

to_peano(0,0).
to_peano(N,s(P)) :- N > 0, M is N-1, to_peano(M,P).
from_peano(0,0).
from_peano(s(P),N) :- from_peano(P,M), N is M+1.

check(Name, Goal) :-
    ( call(Goal) -> format("~w  OK~n",[Name]) ; format("~w  FAIL~n",[Name]) ).

leaf_count(T,C) :- leaves(T,L), from_peano(L,C).

:- check('nil', leaf_count(nil,0)).
:- check('leaf', leaf_count(t(a,nil,nil),1)).
:- check('two leaves', leaf_count(t(a,t(b,nil,nil),t(c,nil,nil)),2)).
:- check('example', leaf_count(t(a,t(b,nil,nil),t(c,nil,t(d,nil,nil))),2)).
:- check('right deep', leaf_count(t(a,nil,t(b,nil,t(c,nil,nil))),1)).
:- halt.
