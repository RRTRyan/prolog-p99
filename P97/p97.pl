% P97: Sudoku.
%
% A board is a list of 9 rows, each a list of 9 Peano digits:
%   0 = blank, s(0) = 1, ..., s(s(s(s(s(s(s(s(s(0))))))))) = 9.
%
% sudoku(Puzzle, Solution) fills the blanks of Puzzle with digits 1..9 so
% that every row, every column and every 3x3 box contains each of 1..9
% exactly once, and the given clues are preserved.
%
% Library predicates used here (repeated only for standalone testing;
% they are omitted from p97.gr and imported with :- needs_gr / :- needs_thm):
%   member/2, delete/3, permutation/2, append/3.

sudoku(Puzzle, Solution) :-
    digits(D),
    solve_rows(0, Puzzle, [], D, Solution),
    valid_board(D, Solution).

% digits(D): D is the list of the nine nonblank Peano digits 1..9.
digits([s(0), s(s(0)), s(s(s(0))), s(s(s(s(0)))),
        s(s(s(s(s(0))))), s(s(s(s(s(s(0)))))),
        s(s(s(s(s(s(s(0))))))), s(s(s(s(s(s(s(s(0)))))))),
        s(s(s(s(s(s(s(s(s(0)))))))))]).

% digit(D): D is a legal cell content (0..9).
digit(0).
digit(s(0)).
digit(s(s(0))).
digit(s(s(s(0)))).
digit(s(s(s(s(0))))).
digit(s(s(s(s(s(0)))))).
digit(s(s(s(s(s(s(0))))))).
digit(s(s(s(s(s(s(s(0)))))))).
digit(s(s(s(s(s(s(s(s(0))))))))).
digit(s(s(s(s(s(s(s(s(s(0)))))))))).

% row9(R): R is a row of nine legal digits.
row9([A,B,C,D,E,F,G,H,I]) :-
    digit(A), digit(B), digit(C), digit(D), digit(E),
    digit(F), digit(G), digit(H), digit(I).

% board9(B): B is a board of nine rows of nine legal digits.
board9([R1,R2,R3,R4,R5,R6,R7,R8,R9]) :-
    row9(R1), row9(R2), row9(R3), row9(R4), row9(R5),
    row9(R6), row9(R7), row9(R8), row9(R9).

% next_band(Band, Next): Band is the number of already placed rows in the
% current 3-row band (0, 1, 2); Next is the number for the next row.
next_band(0, s(0)).
next_band(s(0), s(s(0))).
next_band(s(s(0)), 0).

% solve_rows(Band, ClueRows, Above, D, Solution):
% Above holds the already solved rows in reverse order (newest first).
solve_rows(_Band, [], _Above, _D, []).
solve_rows(Band, [Row|Rows], Above, D, [SRow|SRows]) :-
    fill_row(Band, 0, Row, Above, D, SRow),
    next_band(Band, Band1),
    solve_rows(Band1, Rows, [SRow|Above], D, SRows).

% fill_row(Band, J, Clues, Above, Avail, Row):
% Avail holds the digits of D not yet used in this row.
fill_row(_Band, _J, [], _Above, _Avail, []).
fill_row(Band, J, [C|Cs], Above, Avail, [X|Xs]) :-
    choose_cell(Band, J, C, Above, Avail, X, Avail1),
    fill_row(Band, s(J), Cs, Above, Avail1, Xs).

% choose_cell(Band, J, Clue, Above, Avail, Cell, Rest):
% a blank takes any unused digit; a clue keeps its digit; both must avoid
% column and 3x3-box conflicts with the rows already placed above.
choose_cell(Band, J, 0, Above, Avail, X, Rest) :-
    delete(X, Avail, Rest),
    \+ conflicts(Band, J, X, Above).
choose_cell(Band, J, s(K), Above, Avail, s(K), Rest) :-
    delete(s(K), Avail, Rest),
    \+ conflicts(Band, J, s(K), Above).

conflicts(Band, J, Dig, Above) :- col_conflict(J, Dig, Above).
conflicts(Band, J, Dig, Above) :- box_conflict(Band, J, Dig, Above).

% col_conflict(J, Dig, Above): some row above has Dig in column J.
col_conflict(J, Dig, [Row|Rows]) :-
    cell_at(J, Row, Dig).
col_conflict(J, Dig, [Row|Rows]) :-
    col_conflict(J, Dig, Rows).

% box_conflict(Band, J, Dig, Above): some row above in the same 3-row band
% has Dig in one of the three columns of J's 3x3 box.
box_conflict(Band, J, Dig, Above) :-
    band_rows(Band, Above, BandRows),
    box_cols(J, C1, C2, C3),
    box_row_conflict(C1, C2, C3, Dig, BandRows).

box_row_conflict(C1, C2, C3, Dig, [Row|Rows]) :-
    cell_at(C1, Row, Dig).
box_row_conflict(C1, C2, C3, Dig, [Row|Rows]) :-
    cell_at(C2, Row, Dig).
box_row_conflict(C1, C2, C3, Dig, [Row|Rows]) :-
    cell_at(C3, Row, Dig).
box_row_conflict(C1, C2, C3, Dig, [Row|Rows]) :-
    box_row_conflict(C1, C2, C3, Dig, Rows).

% cell_at(J, Row, Dig): the cell at index J of Row is Dig.
cell_at(0, [Dig|_], Dig).
cell_at(s(J), [_|Row], Dig) :- cell_at(J, Row, Dig).

% band_rows(Band, Above, BandRows): the first Band rows of Above.
band_rows(0, _Above, []).
band_rows(s(0), [R|_], [R]).
band_rows(s(s(0)), [R1,R2|_], [R1,R2]).

% box_cols(J, C1, C2, C3): the three columns of the 3x3 box containing J.
box_cols(0, 0, s(0), s(s(0))).
box_cols(s(0), 0, s(0), s(s(0))).
box_cols(s(s(0)), 0, s(0), s(s(0))).
box_cols(s(s(s(0))), s(s(s(0))), s(s(s(s(0)))), s(s(s(s(s(0)))))).
box_cols(s(s(s(s(0)))), s(s(s(0))), s(s(s(s(0)))), s(s(s(s(s(0)))))).
box_cols(s(s(s(s(s(0))))), s(s(s(0))), s(s(s(s(0)))), s(s(s(s(s(0)))))).
box_cols(s(s(s(s(s(s(0)))))), s(s(s(s(s(s(0)))))),
         s(s(s(s(s(s(s(0))))))), s(s(s(s(s(s(s(s(0))))))))).
box_cols(s(s(s(s(s(s(s(0))))))), s(s(s(s(s(s(0)))))),
         s(s(s(s(s(s(s(0))))))), s(s(s(s(s(s(s(s(0))))))))).
box_cols(s(s(s(s(s(s(s(s(0)))))))), s(s(s(s(s(s(0)))))),
         s(s(s(s(s(s(s(0))))))), s(s(s(s(s(s(s(s(0))))))))).

% valid_board(D, Board): every row, column and 3x3 box is a permutation of D.
valid_board(D, Board) :-
    perms_ok(D, Board),
    transpose(Board, Cols),
    perms_ok(D, Cols),
    boxes(Board, Boxes),
    perms_ok(D, Boxes).

perms_ok(_D, []).
perms_ok(D, [L|Ls]) :- permutation(L, D), perms_ok(D, Ls).

% transpose(Rows, Cols): Cols are the columns of the rectangular board Rows.
transpose([], []).
transpose([[]|_], []).
transpose(Rows, [Col|Cols]) :-
    heads(Rows, Col, Tails),
    transpose(Tails, Cols).

heads([], [], []).
heads([[X|R]|Rows], [X|Xs], [R|Rs]) :- heads(Rows, Xs, Rs).

% boxes(Board, Boxes): the nine 3x3 boxes of Board, each as a 9-cell list.
boxes([], []).
boxes([_A], []).
boxes([_A,_B], []).
boxes([A,B,C|Rs], Boxes) :-
    chunks3(A, As), chunks3(B, Bs), chunks3(C, Cs),
    merge_boxes(As, Bs, Cs, Boxes1),
    boxes(Rs, Boxes2),
    append(Boxes1, Boxes2, Boxes).

chunks3([], []).
chunks3([_A], []).
chunks3([_A,_B], []).
chunks3([A,B,C|Rs], [[A,B,C]|Cs]) :- chunks3(Rs, Cs).

merge_boxes([], [], [], []).
merge_boxes([[A1,A2,A3]|As], [[B1,B2,B3]|Bs], [[C1,C2,C3]|Cs],
            [[A1,A2,A3,B1,B2,B3,C1,C2,C3]|Boxes]) :-
    merge_boxes(As, Bs, Cs, Boxes).

% agrees(Puzzle, Solution): every nonblank clue of Puzzle is kept in Solution.
agrees([], []).
agrees([R|Rs], [S|Ss]) :- agrees_row(R, S), agrees(Rs, Ss).

agrees_row([], []).
agrees_row([0|Cs], [_X|Ss]) :- agrees_row(Cs, Ss).
agrees_row([s(K)|Cs], [s(K)|Ss]) :- agrees_row(Cs, Ss).

% ------------------------------------------------------------------
% LPTP library predicates, repeated here for standalone testing only.
% ------------------------------------------------------------------

member(X, [X|_]).
member(X, [_|L]) :- member(X, L).

delete(X, [X|L], L).
delete(X, [Y|L], [Y|L1]) :- delete(X, L, L1).

append([], L, L).
append([X|L1], L2, [X|L3]) :- append(L1, L2, L3).

permutation([], []).
permutation(L, [X|L1]) :- delete(X, L, L2), permutation(L2, L1).
