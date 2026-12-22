:- set_prolog_flag(occurs_check,true).
:- [p46].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

:- check('truth true', truth(true)).
:- check('truth fail', truth(fail)).

:- check('expr true', expr(true,true)).
:- check('expr fail', expr(fail,fail)).
:- check('expr var', expr(var(true),true)).
:- check('expr and tt', expr(and(true,true),true)).
:- check('expr and tf', expr(and(true,fail),fail)).
:- check('expr or ft', expr(or(fail,true),true)).
:- check('expr or ff', expr(or(fail,fail),fail)).
:- check('expr nand tt', expr(nand(true,true),fail)).
:- check('expr nand tf', expr(nand(true,fail),true)).
:- check('expr nor ff', expr(nor(fail,fail),true)).
:- check('expr xor tf', expr(xor(true,fail),true)).
:- check('expr xor tt', expr(xor(true,true),fail)).
:- check('expr impl tf', expr(impl(true,fail),fail)).
:- check('expr impl ft', expr(impl(fail,true),true)).
:- check('expr equ tt', expr(equ(true,true),true)).
:- check('expr equ tf', expr(equ(true,fail),fail)).
:- check('expr not t', expr(not(true),fail)).
:- check('expr not f', expr(not(fail),true)).
:- check('expr nested', expr(and(or(true,fail),nand(true,fail)),true)).

:- check('and true', and(var(true),var(true))).
:- check('and fails', \+ and(var(true),var(fail))).
:- check('or true', or(var(fail),var(true))).
:- check('or fails', \+ or(var(fail),var(fail))).
:- check('nand true', nand(var(true),var(fail))).
:- check('nand fails', \+ nand(var(true),var(true))).
:- check('nor true', nor(var(fail),var(fail))).
:- check('xor true', xor(var(true),var(fail))).
:- check('impl true', impl(var(fail),var(fail))).
:- check('equ true', equ(var(fail),var(fail))).

:- check('table has 4 rows',
         (findall([A,B,T], table(A,B,and(var(A),or(var(A),var(B))),T), Rows),
          length(Rows, 4))).
:- check('table row tt',
         table(true,true,and(var(true),or(var(true),var(true))),true)).
:- check('table row tf',
         table(true,fail,and(var(true),or(var(true),var(fail))),true)).
:- check('table row ft',
         table(fail,true,and(var(fail),or(var(fail),var(true))),fail)).
:- check('table row ff',
         table(fail,fail,and(var(fail),or(var(fail),var(fail))),fail)).
:- check('table rows and expression',
         (findall([A,B,T], table(A,B,and(var(A),or(var(A),var(B))),T), Rows),
          Rows == [[true,true,true],[true,fail,true],
                   [fail,true,fail],[fail,fail,fail]])).

:- halt.
