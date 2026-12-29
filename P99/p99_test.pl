:- set_prolog_flag(occurs_check,true).
:- [p99].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

grid([[a,'.','.'],
      ['.','#','.'],
      ['.','.','.']]).

words([[a,b,c],[f,g,h],[a,d,f],[c,e,h]]).

expected1([[a,b,c],[d,'#',e],[f,g,h]]).
expected2([[a,d,f],[b,'#',g],[c,e,h]]).

:- check('occurs check is on', \+ (X = s(X))).

% Simple predicates
:- check('wall #', wall('#')).
:- check('blank dot', blank('.')).
:- check('compat blank', compat('.', a)).
:- check('compat same letter', compat(a,a)).
:- check('compat rejects different letters', \+ compat(a,b)).
:- check('my_length zero', my_length([],0)).
:- check('my_length two', my_length([a,b],s(s(0)))).

% Indexing and updates
:- check('cell_at row/col zero',
         cell_at(pos(0,0), [[a,b],[c,d]], a)).
:- check('cell_at row zero col one',
         cell_at(pos(0,s(0)), [[a,b],[c,d]], b)).
:- check('cell_at row one col zero',
         cell_at(pos(s(0),0), [[a,b],[c,d]], c)).
:- check('cell_at row one col one (col_at regression)',
         cell_at(pos(s(0),s(0)), [[a,b],[c,d]], d)).
:- check('update_cell',
         update_cell(pos(0,s(0)), x, [[a,b],[c,d]], [[a,x],[c,d]])).

% Template matching
:- check('match blank template', match([a,b], ['.',b])).
:- check('match predefined template', match([a,b], [a,b])).
:- check('match rejects wrong letter', \+ match([a,c], [a,b])).
:- check('match rejects length mismatch', \+ match([a], [a,b])).

% Site extraction
:- check('index_cells',
         index_cells([a,'.'],0,[ic(0,a),ic(s(0),'.')])).
:- check('custom grid has four sites',
         (grid(G), sites(G,Ss), length(Ss,4))).
:- check('columns of custom grid',
         (grid(G), columns(G,Cs), length(Cs,3))).

% Placement and solving
:- check('place word into horizontal site',
         place([a,b], site([pos(0,0),pos(0,s(0))], ['.',b]),
               [[ '.',b],[c,d]], [[a,b],[c,d]])).
:- check('solve custom crossword',
         (grid(G), words(W), solve(W,G,solution(Final,Ps)),
          length(Ps,4),
          ( expected1(Final) ; expected2(Final) ))).
:- check('solved grid has no blanks at character cells',
         (grid(G), words(W), solve(W,G,solution(Final,_)),
          \+ (member(Row,Final), member('.',Row)))).
:- check('wrong word set has no solution',
         (grid(G),
          Bad = [[x,y,z],[f,g,h],[a,d,f],[c,e,h]],
          \+ solve(Bad,G,_))).

:- halt.
