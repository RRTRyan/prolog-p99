:- set_prolog_flag(occurs_check,true).
:- [p54].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

:- check('istree(nil)', istree(nil)).
:- check('istree(t(a,nil,nil))', istree(t(a,nil,nil))).
:- check('istree(t(a,t(b,nil,nil),nil))', istree(t(a,t(b,nil,nil),nil))).
:- check('not istree(t(a,t(b,nil,nil)))', \+ istree(t(a,t(b,nil,nil)))).
:- check('not istree(t(a,nil))', \+ istree(t(a,nil))).
:- check('not istree(atom)', \+ istree(atom)).
:- check('not istree([a,b])', \+ istree([a,b])).
:- check('not istree(t(a,nil,foo))', \+ istree(t(a,nil,foo))).
:- check('istree variable node is allowed', (T = t(X,nil,nil), istree(T), var(X))).
:- check('not istree(t(a,nil,nil,extra))', \+ istree(t(a,nil,nil,extra))).
:- check('istree ground constructor', istree(t(x,nil,nil))).
:- check('btree matches istree', (btree(t(a,t(b,nil,nil),nil)), \+ btree(t(a,nil)))).

:- halt.
