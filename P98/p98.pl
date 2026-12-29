% P98: Nonograms.
%
% A grid is a list of rows; each row is a list of cell atoms on/off.
% Clues are lists of Peano run lengths, most significant run first.
% The solver enumerates all binary rows of width N, keeps those whose
% run lengths equal the row clue, then checks the resulting columns.

nonogram(N, RowClues, ColClues, Grid) :-
    build_rows(N, RowClues, Grid),
    columns(Grid, Cols),
    match_columns(ColClues, Cols).

build_rows(_N, [], []).
build_rows(N, [Clue|Clues], [Row|Rows]) :-
    row_candidate(N, Clue, Row),
    build_rows(N, Clues, Rows).

row_candidate(N, Clue, Row) :-
    binary_row(N, Row),
    run_lengths(Row, Clue).

binary_row(0, []).
binary_row(s(N), [Cell|Cells]) :-
    cell(Cell),
    binary_row(N, Cells).

cell(on).
cell(off).

% run_lengths(Row, Clues): Clues are the lengths of maximal on-runs.
run_lengths(Row, Clues) :-
    runs(Row, 0, Clues).

runs([], 0, []).
runs([], s(N), [s(N)]).
runs([off|Row], 0, Clues) :-
    runs(Row, 0, Clues).
runs([off|Row], s(N), [s(N)|Clues]) :-
    runs(Row, 0, Clues).
runs([on|Row], N, Clues) :-
    runs(Row, s(N), Clues).

match_columns([], []).
match_columns([Clue|Clues], [Col|Cols]) :-
    run_lengths(Col, Clue),
    match_columns(Clues, Cols).

cols_type([]).
cols_type([Col|Cols]) :-
    list(Col),
    cols_type(Cols).

columns([], []).
columns([[]|_Rows], []).
columns(Rows, [Col|Cols]) :-
    heads(Rows, Col, Tails),
    columns(Tails, Cols).

heads([], [], []).
heads([[Cell|Row]|Rows], [Cell|Cells], [Row|Rows1]) :-
    heads(Rows, Cells, Rows1).

% ---------------------------------------------------------------------
% LPTP list predicate, repeated for standalone testing only; omitted
% from p98.gr and imported from the LPTP list library in proofs.
% ---------------------------------------------------------------------

list([]).
list([_X|Xs]) :- list(Xs).
