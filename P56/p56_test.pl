:- set_prolog_flag(occurs_check,true).
:- [p56].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

:- check('btree(nil)', btree(nil)).
:- check('btree(t(a,t(b,nil,nil),nil))', btree(t(a,t(b,nil,nil),nil))).
:- check('not btree(t(a,nil))', \+ btree(t(a,nil))).
:- check('same_shape ignores labels',
         same_shape(t(a,t(b,nil,nil),nil), t(x,t(y,nil,nil),nil))).
:- check('not same_shape different shape',
         \+ same_shape(t(a,t(b,nil,nil),nil), t(a,nil,nil))).
:- check('mirror(nil,nil)', mirror(nil,nil)).
:- check('mirror single node ignores label',
         mirror(t(a,nil,nil), t(z,nil,nil))).
:- check('mirror swaps children',
         mirror(t(a,t(b,nil,nil),nil), t(z,nil,t(c,nil,nil)))).
:- check('mirror asymmetric fails',
         \+ mirror(t(a,t(b,nil,nil),nil), t(z,t(c,nil,nil),nil))).
:- check('symmetric(nil)', symmetric(nil)).
:- check('symmetric leaf', symmetric(t(a,nil,nil))).
:- check('symmetric ignores labels',
         symmetric(t(a,t(b,nil,nil),t(c,nil,nil)))).
:- check('symmetric P56 example yes',
         symmetric(t(a, t(b,t(d,nil,nil),nil),
                       t(c,nil,t(e,nil,nil))))).
:- check('not symmetric unequal shapes',
         \+ symmetric(t(a, t(b,t(d,nil,nil),nil), nil))).
:- check('mirror involution',
         (mirror(t(a,t(b,nil,nil),nil), M),
          mirror(M, t(a,t(b,nil,nil),nil)))).
:- check('mirror outputs have same shape',
         (mirror(t(a,t(b,nil,nil),nil), M1),
          mirror(t(a,t(b,nil,nil),nil), M2),
          same_shape(M1, M2))).
:- check('symmetric iff mirror self yes',
         (T = t(a,t(b,nil,nil),t(c,nil,nil)),
          symmetric(T), mirror(T,T))).
:- check('symmetric iff mirror self no',
         (T = t(a,t(b,nil,nil),nil),
          \+ symmetric(T), \+ mirror(T,T))).

:- halt.
