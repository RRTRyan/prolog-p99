% P99: Crossword puzzle (no file I/O; grid and words are arguments).
%
% Framework Grid: a list of rows of equal length, each row a list of
% atoms: '.' = empty character place, any other atom except '#' = a
% prefilled letter, '#' = blocked square (no character place).
% Words: a list of words (lists of letter atoms, each of length >= 2).
% A site is a maximal contiguous run of at least two place cells in a
% row (horizontal) or in a column (vertical);
%   site(Positions, Template)
% where Positions are pos(RowIdx,ColIdx) with Peano indices and
% Template is the list of framework cells at those positions ('.' blank).
%
% solve(Words, Grid, solution(FinalGrid, Placements)):
%   FinalGrid is Grid with all site cells filled by distinct words from
%   Words, and Placements is the list of placed(Word, Site), one per
%   site.  Words are consumed in the given order; sites are chosen from
%   the framework sites.  Some puzzles have no solution.

% ------------------------------------------------------------
% Cell classification
% ------------------------------------------------------------

wall('#').
blank('.').

letter(C) :- \+ blank(C), \+ wall(C).

letters([]).
letters([C|Cs]) :- letter(C), letters(Cs).

long_word([X,Y|Z]).

word(W) :- long_word(W), letters(W).

% ------------------------------------------------------------
% Indexed cells and maximal runs of at least two place cells
% ------------------------------------------------------------

index_cells([], I, []).
index_cells([C|Cs], I, [ic(I,C)|IC]) :- index_cells(Cs, s(I), IC).

scan(Dir, Fixed, Cells, Sites) :-
    index_cells(Cells, 0, IC),
    scan_acc(Dir, Fixed, IC, [], Sites).

scan_acc(Dir, Fixed, [], Rev, Sites) :-
    emit_run(Dir, Fixed, Rev, [], Sites).
scan_acc(Dir, Fixed, [ic(I,C)|IC], Rev, Sites) :-
    wall(C),
    scan_acc(Dir, Fixed, IC, [], Sites0),
    emit_run(Dir, Fixed, Rev, Sites0, Sites).
scan_acc(Dir, Fixed, [ic(I,C)|IC], Rev, Sites) :-
    \+ wall(C),
    scan_acc(Dir, Fixed, IC, [ic(I,C)|Rev], Sites).

emit_run(Dir, Fixed, [], Sites, Sites).
emit_run(Dir, Fixed, [X], Sites, Sites).
emit_run(Dir, Fixed, [ic(I1,C1),ic(I2,C2)|Rest], Sites0, [Site|Sites0]) :-
    make_site(Dir, Fixed, [ic(I1,C1),ic(I2,C2)|Rest], [], [], Site).

make_site(h, R, [], Pos, Tmpl, site(Pos, Tmpl)).
make_site(h, R, [ic(I,C)|Rest], Pos, Tmpl, Site) :-
    make_site(h, R, Rest, [pos(R,I)|Pos], [C|Tmpl], Site).
make_site(v, Col, [], Pos, Tmpl, site(Pos, Tmpl)).
make_site(v, Col, [ic(I,Ch)|Rest], Pos, Tmpl, Site) :-
    make_site(v, Col, Rest, [pos(I,Col)|Pos], [Ch|Tmpl], Site).

% ------------------------------------------------------------
% Columns of a rectangular grid
% ------------------------------------------------------------

my_length([], 0).
my_length([X|L], s(N)) :- my_length(L, N).

columns([], []).
columns([Row|Rows], Cols) :-
    my_length(Row, N),
    columns_of(N, [Row|Rows], Cols).

columns_of(0, Rows, []).
columns_of(s(N), Rows, [Col|Cols]) :-
    column_heads(Rows, Col, Tails),
    columns_of(N, Tails, Cols).

column_heads([], [], []).
column_heads([[C|Cs]|Rows], [C|Hs], [Cs|Ts]) :-
    column_heads(Rows, Hs, Ts).

rows_width(N, []).
rows_width(N, [Row|Rows]) :- my_length(Row, N), rows_width(N, Rows).

rectangular([]).
rectangular([Row|Rows]) :- my_length(Row, N), rows_width(N, Rows).

% ------------------------------------------------------------
% Horizontal and vertical sites of the framework
% ------------------------------------------------------------

sites(Grid, Sites) :-
    row_sites(0, Grid, HS),
    columns(Grid, Cols),
    col_sites(0, Cols, VS),
    append(HS, VS, Sites).

row_sites(R, [], []).
row_sites(R, [Row|Rows], Sites) :-
    scan(h, R, Row, S),
    row_sites(s(R), Rows, More),
    append(S, More, Sites).

col_sites(C, [], []).
col_sites(C, [Col|Cols], Sites) :-
    scan(v, C, Col, S),
    col_sites(s(C), Cols, More),
    append(S, More, Sites).

% ------------------------------------------------------------
% Matching a word to a site template, and filling cells
% ------------------------------------------------------------

match([], []).
match([Ch|Ws], ['.'|Ts]) :-
    letter(Ch),
    match(Ws, Ts).
match([Ch|Ws], [Ch|Ts]) :-
    letter(Ch),
    match(Ws, Ts).

compat('.', Ch).
compat(Ch, Ch).

cell_at(pos(R,C), Grid, Ch) :- row_at(R, Grid, Row), col_at(C, Row, Ch).

row_at(0, [Row|Rows], Row).
row_at(s(R), [Row|Rows], Ch) :- row_at(R, Rows, Ch).

col_at(0, [Ch|Cs], Ch).
col_at(s(C), [_Old|Cs], Ch) :- col_at(C, Cs, Ch).

update_cell(pos(R,C), Ch, Grid, NewGrid) :-
    update_row(R, C, Ch, Grid, NewGrid).

update_row(0, C, Ch, [Row|Rows], [NewRow|Rows]) :-
    update_col(C, Ch, Row, NewRow).
update_row(s(R), C, Ch, [Row|Rows], [Row|NewRows]) :-
    update_row(R, C, Ch, Rows, NewRows).

update_col(0, Ch, [Old|Cs], [Ch|Cs]).
update_col(s(C), Ch, [Old|Cs], [Old|NewCs]) :-
    update_col(C, Ch, Cs, NewCs).

write_word([], [], Grid, Grid).
write_word([Ch|Ws], [Pos|Ps], Grid, NewGrid) :-
    write_cell(Pos, Ch, Grid, Grid1),
    write_word(Ws, Ps, Grid1, NewGrid).

write_cell(Pos, Ch, Grid, NewGrid) :-
    letter(Ch),
    cell_at(Pos, Grid, Old),
    compat(Old, Ch),
    update_cell(Pos, Ch, Grid, NewGrid).

place(Word, site(Positions, Template), Grid, NewGrid) :-
    match(Word, Template),
    write_word(Word, Positions, Grid, NewGrid).

% ------------------------------------------------------------
% The crossword solver
% ------------------------------------------------------------

solve(Words, Grid, solution(FinalGrid, Placements)) :-
    sites(Grid, Sites),
    solve_acc(Words, Sites, Grid, [], FinalGrid, Placements).

solve_acc([], [], Grid, Acc, Grid, Acc).
solve_acc([W|Ws], Sites, Grid, Acc, FinalGrid, Placements) :-
    delete(Site, Sites, Sites1),
    place(W, Site, Grid, Grid1),
    solve_acc(Ws, Sites1, Grid1, [placed(W,Site)|Acc], FinalGrid, Placements).

% ------------------------------------------------------------
% LPTP library predicates, repeated here for standalone testing.
% p99.gr omits them and imports $(lib)/list/list instead.
% ------------------------------------------------------------

member(X, [X|L]).
member(X, [Y|L]) :- member(X, L).

append([], L, L).
append([X|L1], L2, [X|L3]) :- append(L1, L2, L3).

delete(X, [X|L], L).
delete(X, [Y|L1], [Y|L2]) :- delete(X, L1, L2).
