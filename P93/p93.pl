% P93: An arithmetic puzzle.
%
% Given a list of integers, find a way of inserting +, -, *, / and
% parentheses such that the result is a correct equation: the last
% number of the list is the right-hand side, and an expression built
% from the preceding numbers in their given order is the left-hand side.
%
% Signed integers are represented as i(P, N) with Peano naturals P and N,
% denoting the value P - N.  A non-negative number K is i(K, 0), and a
% negative number -K is i(0, K).  Arithmetic works directly on the two
% natural components (cross sums decide equality); division normalises
% the components first and then uses truncated natural division.
%
% Operators are the atoms add_op, sub_op, mul_op, div_op; expressions
% are n(I) (a leaf) or op(Left, Operator, Right).  An equation term is
% eq(Expression, LastNumber).
%
% Library predicates (nat/1, plus/3, times/3, append/3) are repeated at
% the bottom for standalone testing; they are not in p93.gr.

% sint(I): I is a signed integer i(P,N) with natural components.
sint(i(P, N)) :-
    nat(P),
    nat(N).

% sint_list(L): L is a list of signed integers.
sint_list([]).
sint_list([I|Is]) :-
    sint(I),
    sint_list(Is).

% ieq(A, B): the signed integers A and B denote the same value,
% i.e. P1 + N2 = P2 + N1.
ieq(i(P1, N1), i(P2, N2)) :-
    plus(P1, N2, S),
    plus(P2, N1, S).

% iadd(A, B, C): C = A + B.
iadd(i(P1, N1), i(P2, N2), i(P, N)) :-
    plus(P1, P2, P),
    plus(N1, N2, N).

% ineg(A, B): B = -A.
ineg(i(P, N), i(N, P)).

% isub(A, B, C): C = A - B.
isub(A, B, C) :-
    ineg(B, NB),
    iadd(A, NB, C).

% imul(A, B, C): C = A * B.
imul(i(P1, N1), i(P2, N2), i(P, N)) :-
    times(P1, P2, A),
    times(N1, N2, B),
    plus(A, B, P),
    times(P1, N2, C),
    times(N1, P2, D),
    plus(C, D, N).

% norm(A, B): B is the canonical form i(P,0) or i(0,N) of A.
norm(i(0, N), i(0, N)).
norm(i(s(P), 0), i(s(P), 0)).
norm(i(s(P), s(N)), B) :-
    norm(i(P, N), B).

% bump(R, D, R1, Q1): increment the remainder counter R for division
% by the positive divisor D; when R + 1 reaches D the remainder resets
% to 0 and the quotient is increased by one.
bump(0, s(0), 0, s(0)).
bump(0, s(s(D)), s(0), 0).
bump(s(R), s(s(R)), 0, s(0)).
bump(s(R), s(s(s(D))), s(s(R)), 0).

% qdiv(X, D, Q): truncated quotient of X by the positive divisor D.
qdiv(X, D, Q) :-
    qdiv_loop(X, D, 0, 0, Q).

% qdiv_loop(X, D, R, Q, QF): scan X down to 0 with remainder R and
% quotient Q; D is of the form s(D0).
qdiv_loop(0, s(D), R, Q, Q).
qdiv_loop(s(X), s(D), R, Q, QF) :-
    bump(R, s(D), R1, Q1),
    plus(Q, Q1, Q2),
    qdiv_loop(X, s(D), R1, Q2, QF).

% div_canon(PA, NA, PB, NB, Q): quotient of the canonical numerator
% i(PA,NA) by the nonzero canonical denominator i(PB,NB).
div_canon(0, 0, s(D), 0, i(0, 0)).
div_canon(0, 0, 0, s(D), i(0, 0)).
div_canon(s(X), 0, s(D), 0, i(Q, 0)) :-
    qdiv(s(X), s(D), Q).
div_canon(0, s(X), 0, s(D), i(Q, 0)) :-
    qdiv(s(X), s(D), Q).
div_canon(0, s(X), s(D), 0, i(0, Q)) :-
    qdiv(s(X), s(D), Q).
div_canon(s(X), 0, 0, s(D), i(0, Q)) :-
    qdiv(s(X), s(D), Q).

% idiv(A, B, C): C = A / B (truncated integer division); fails if B = 0.
idiv(A, B, C) :-
    norm(A, i(PA, NA)),
    norm(B, i(PB, NB)),
    div_canon(PA, NA, PB, NB, C).

% op_choice(S): S is one of the four arithmetic operators.
op_choice(add_op).
op_choice(sub_op).
op_choice(mul_op).
op_choice(div_op).

% apply(S, A, B, C): C is the result of applying operator S to A and B.
apply(add_op, A, B, C) :- iadd(A, B, C).
apply(sub_op, A, B, C) :- isub(A, B, C).
apply(mul_op, A, B, C) :- imul(A, B, C).
apply(div_op, A, B, C) :- idiv(A, B, C).

% expr(E): E is an arithmetic expression with signed integer leaves.
expr(n(I)) :- sint(I).
expr(op(L, S, R)) :-
    expr(L),
    op_choice(S),
    expr(R).

% leaves(E, Ns): Ns are the leaves of E, in left-to-right order.
leaves(n(I), [I]).
leaves(op(L, S, R), Ns) :-
    leaves(L, Ls),
    leaves(R, Rs),
    append(Ls, Rs, Ns).

% ieval(E, V): V is the value of the expression E.
ieval(n(I), I).
ieval(op(L, S, R), V) :-
    ieval(L, VL),
    ieval(R, VR),
    apply(S, VL, VR, V).

% nonempty(L): L has at least one element.
nonempty([X|Xs]).

% split(Ns, L, R): Ns is the concatenation of the nonempty lists L and R.
split(Ns, L, R) :-
    append(L, R, Ns),
    nonempty(L),
    nonempty(R).

% exprs(Ns, E): E is an expression whose leaves are the numbers of Ns
% in their given order.  Every binary parenthesisation and every choice
% of operators is enumerated on backtracking.
exprs([I], n(I)) :-
    sint(I).
exprs(Ns, op(L, S, R)) :-
    split(Ns, NsL, NsR),
    exprs(NsL, L),
    exprs(NsR, R),
    op_choice(S).

% split_last(Ns, Prefix, Last): Last is the last element of Ns and
% Prefix is the list of all preceding elements.
split_last([X], [], X).
split_last([X|Xs], [X|Ps], Last) :-
    nonempty(Xs),
    split_last(Xs, Ps, Last).

% split_first(Ns, First, Rest): First is the first number and Rest is
% the nonempty list of remaining numbers.
split_first([First|Rest], First, Rest) :-
    nonempty(Rest).

% equation_last(Ns, Eq): Eq = eq(E, Last) where E is an expression over
% the prefix of Ns whose value equals the last element of Ns.
equation_last(Ns, eq(E, Last)) :-
    split_last(Ns, Prefix, Last),
    exprs(Prefix, E),
    ieval(E, V),
    ieq(V, Last).

% equation_first(Ns, Eq): Eq = eq(First, E) where the first number is
% the right-hand value and E is an expression over all remaining numbers.
equation_first(Ns, eq(First, E)) :-
    split_first(Ns, First, Rest),
    exprs(Rest, E),
    ieval(E, V),
    ieq(V, First).

% equation(Ns, Eq) succeeds for either orientation of the completed
% equality.
equation(Ns, Eq) :-
    equation_last(Ns, Eq).
equation(Ns, Eq) :-
    equation_first(Ns, Eq).

% ---------------------------------------------------------------------
% Library predicates (lib/nat/nat, lib/list/list), repeated here so that
% p93.pl runs standalone; they are not in p93.gr.
% ---------------------------------------------------------------------

nat(0).
nat(s(X)) :- nat(X).

plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).

times(0, Y, 0).
times(s(X), Y, Z) :- times(X, Y, A), plus(Y, A, Z).

append([], L, L).
append([X|Xs], L, [X|Zs]) :- append(Xs, L, Zs).
