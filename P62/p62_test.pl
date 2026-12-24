:- set_prolog_flag(occurs_check,true).
:- [p62].

check(Name, Goal) :-
    ( call(Goal) -> format("~w  OK~n",[Name]) ; format("~w  FAIL~n",[Name]) ).

:- check('nil', internals(nil, [])).
:- check('leaf', internals(t(a,nil,nil), [])).
:- check('left only', internals(t(a,t(b,nil,nil),nil), [a])).
:- check('right only', internals(t(a,nil,t(b,nil,nil)), [a])).
:- check('two leaves', internals(t(a,t(b,nil,nil),t(c,nil,nil)), [a])).
:- check('chain left', internals(t(a,t(b,t(c,nil,nil),nil),nil), [a,b])).
:- check('mixed', internals(t(a,t(b,nil,nil),t(c,nil,t(d,nil,nil))), [a,c])).
:- check('uniqueness',
    ( internals(t(a,t(b,nil,nil),t(c,nil,t(d,nil,nil))), S1),
      internals(t(a,t(b,nil,nil),t(c,nil,t(d,nil,nil))), S2),
      S1 = S2 )).
:- check('non-tree fails', \+ internals(foo, _)).
:- halt.
