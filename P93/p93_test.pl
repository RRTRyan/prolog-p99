:- set_prolog_flag(occurs_check,true).
:- [p93].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

peano(0, 0).
peano(N, s(P)) :-
    N > 0,
    N1 is N - 1,
    peano(N1, P).

from_peano(0, 0).
from_peano(s(P), N) :-
    from_peano(P, N1),
    N is N1 + 1.

to_sint(N, i(P, 0)) :-
    N >= 0,
    peano(N, P).
to_sint(N, i(0, P)) :-
    N < 0,
    M is -N,
    peano(M, P).

from_sint(i(P, N), V) :-
    from_peano(P, PV),
    from_peano(N, NV),
    V is PV - NV.

to_sints([], []).
to_sints([N|Ns], [I|Is]) :-
    to_sint(N, I),
    to_sints(Ns, Is).

valid_eq(eq(E, Last)) :-
    expr(E),
    ieval(E, V),
    ieq(V, Last).
valid_eq(eq(First, E)) :-
    ieval(E, V),
    ieq(V, First).

:- check('occurs check is on', \+ (X = s(X))).

% Signed integers and arithmetic
:- check('sint positive', (to_sint(3,I), sint(I))).
:- check('sint negative', (to_sint(-3,I), sint(I))).
:- check('sint_list', (to_sints([1,-2,3],Is), sint_list(Is))).
:- check('ieq cross sums',
         (to_sint(2,A), to_sint(2,B), ieq(A,B))).
:- check('iadd',
         (to_sint(2,A), to_sint(3,B), iadd(A,B,C), from_sint(C,5))).
:- check('ineg',
         (to_sint(3,A), ineg(A,B), from_sint(B,-3))).
:- check('isub',
         (to_sint(5,A), to_sint(2,B), isub(A,B,C), from_sint(C,3))).
:- check('imul',
         (to_sint(4,A), to_sint(3,B), imul(A,B,C), from_sint(C,12))).

% Normalisation and division
:- check('norm cancels equal successors',
         (peano(2,P), peano(1,N), norm(i(P,N),R), from_sint(R,1))).
:- check('bump reset at divisor 1',
         bump(0, s(0), 0, s(0))).
:- check('bump first remainder for divisor 2',
         (peano(2,D), bump(0,D,s(0),0))).
:- check('qdiv 7 / 3 = 2',
         (peano(7,X), peano(3,D), qdiv(X,D,Q), from_peano(Q,2))).
:- check('qdiv_loop 3 / 1 = 3',
         (peano(3,X), qdiv_loop(X,s(0),0,0,Q), from_peano(Q,3))).
:- check('div_canon 2 / 1 = 2',
         (peano(2,X), div_canon(X,0,s(0),0,Q), from_sint(Q,2))).
:- check('idiv positive',
         (to_sint(7,A), to_sint(3,B), idiv(A,B,C), from_sint(C,2))).
:- check('idiv negative numerator',
         (to_sint(-7,A), to_sint(3,B), idiv(A,B,C), from_sint(C,-2))).
:- check('idiv negative denominator',
         (to_sint(7,A), to_sint(-3,B), idiv(A,B,C), from_sint(C,-2))).
:- check('idiv two negatives',
         (to_sint(-7,A), to_sint(-3,B), idiv(A,B,C), from_sint(C,2))).
:- check('idiv zero denominator fails',
         (to_sint(7,A), to_sint(0,B), \+ idiv(A,B,_))).

% Operators, expressions and evaluation
:- check('op_choice add', op_choice(add_op)).
:- check('op_choice sub', op_choice(sub_op)).
:- check('op_choice mul', op_choice(mul_op)).
:- check('op_choice div', op_choice(div_op)).
:- check('apply add',
         (to_sint(2,A), to_sint(3,B), apply(add_op,A,B,C), from_sint(C,5))).
:- check('apply mul',
         (to_sint(2,A), to_sint(3,B), apply(mul_op,A,B,C), from_sint(C,6))).
:- check('expr leaf',
         (to_sint(2,I), expr(n(I)))).
:- check('expr compound',
         (to_sint(2,A), to_sint(3,B), expr(op(n(A),add_op,n(B))))).
:- check('leaves order',
         (to_sint(2,A), to_sint(3,B),
          leaves(op(n(A),add_op,n(B)), [A,B]))).
:- check('ieval addition',
         (to_sint(2,A), to_sint(3,B),
          ieval(op(n(A),add_op,n(B)), V), from_sint(V,5))).

% List splitting
:- check('nonempty cons', nonempty([a])).
:- check('nonempty empty fails', \+ nonempty([])).
:- check('split_last',
         (to_sints([1,2,3],Is), to_sints([1,2],Ps), to_sint(3,L),
          split_last(Is,Ps,L))).
:- check('split_first',
         (to_sints([1,2,3],Is), to_sint(1,F), to_sints([2,3],R),
          split_first(Is,F,R))).
:- check('split has two nonempty cuts',
         (to_sints([1,2,3],Is), findall((L,R), split(Is,L,R), Cuts),
          length(Cuts,2))).

% Expression generation and equations
:- check('exprs two leaves',
         (to_sints([2,3],[A,B]),
          exprs([A,B], op(n(A),add_op,n(B))))).
:- check('equation_last 2+3=5',
         (to_sints([2,3,5],Is), equation_last(Is,_))).
:- check('equation_first reversed example exists',
         (to_sints([2,3,5,7,11],Is), equation_first(Is,_))).
:- check('equation statement example has solutions',
         (to_sints([2,3,5,7,11],Is),
          findall(Eq, equation(Is,Eq), Eqs),
          Eqs \= [],
          forall(member(Eq,Eqs), valid_eq(Eq)))).
:- check('equation example has at least twelve derivations',
         (to_sints([2,3,5,7,11],Is),
          findall(Eq, equation(Is,Eq), Eqs),
          length(Eqs,N), N >= 12)).
:- check('equation 2-3+5+7=11 is generated',
         (to_sints([2,3,5,7,11],Is), equation_last(Is,_))).
:- check('equation impossible list fails',
         (to_sints([1,2,4],Is), \+ equation(Is,_))).

:- halt.
