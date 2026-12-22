% P47: Truth tables for logical expressions (2): operators.
% Operators as in Java: not > and > or > impl > equ.
% Reuses the connectives and the evaluator from P46.

:- op(200, fy, not).
:- op(300, xfy, and).
:- op(400, xfy, or).
:- op(500, xfy, impl).
:- op(600, xfy, equ).

% not(A) succeeds iff A evaluates to fail.
not(A) :-
    expr(A, TA),
    not_t(TA, true).
