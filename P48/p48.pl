% P48: Truth tables for logical expressions (3).
% Generalization of P47 to any number of variables.
% Reuses the evaluator from P46 and the operators from P47.

% assign(Vs): bind every variable in Vs to a truth value.
assign([]).
assign([V|Vs]) :-
    truth(V),
    assign(Vs).

% table(Vars, Expr, T): T is the truth value of Expr for an assignment
% of truth values to the variables in Vars. Backtracking enumerates all
% rows. Printing is replaced by the result argument T (project convention).
table(Vars, Expr, T) :-
    assign(Vars),
    expr(Expr, T).
