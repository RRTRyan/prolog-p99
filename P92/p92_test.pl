:- set_prolog_flag(occurs_check,true).
:- [p92].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

to_peano(0, 0).
to_peano(N, s(P)) :-
    N > 0,
    N1 is N - 1,
    to_peano(N1, P).

from_peano(0, 0).
from_peano(s(P), N) :-
    from_peano(P, N1),
    N is N1 + 1.

:- check('occurs check is on', \+ (X = s(X))).

% upto/2
:- check('upto 0', upto(0, [])).
:- check('upto 3 descending',
         (to_peano(3, Three), to_peano(2, Two), to_peano(1, One),
          upto(Three, [Three, Two, One]))).
:- check('upto rejects wrong tail', \+ upto(s(0), [])).
:- check('upto rejects missing element',
         (to_peano(2, Two), to_peano(1, One), \+ upto(Two, [One]))).

% positive/1
:- check('positive 1', positive(s(0))).
:- check('positive 3',
         (to_peano(3, Three), positive(Three))).
:- check('positive rejects 0', \+ positive(0)).

% abs_diff/3
:- check('abs_diff 3-1=2',
         (to_peano(3, Three), to_peano(1, One), to_peano(2, Two),
          abs_diff(Three, One, Two))).
:- check('abs_diff 1-3=2',
         (to_peano(3, Three), to_peano(1, One), to_peano(2, Two),
          abs_diff(One, Three, Two))).
:- check('abs_diff rejects equal arguments',
         (to_peano(2, Two), \+ abs_diff(Two, Two, _))).
:- check('abs_diff rejects wrong difference',
         (to_peano(3, Three), to_peano(1, One),
          \+ abs_diff(Three, One, One))).
:- check('abs_diff rejects zero difference',
         (to_peano(2, Two), \+ abs_diff(Two, Two, 0))).

% element_at/3
:- check('element_at first',
         (to_peano(1, One), element_at(a, [a,b,c], One))).
:- check('element_at middle',
         (to_peano(2, Two), element_at(b, [a,b,c], Two))).
:- check('element_at last',
         (to_peano(3, Three), element_at(c, [a,b,c], Three))).
:- check('element_at rejects position 0',
         \+ element_at(a, [a,b,c], 0)).
:- check('element_at rejects out of range',
         (to_peano(4, Four), \+ element_at(a, [a,b,c], Four))).
:- check('element_at is unique',
         (to_peano(2, Two),
          findall(X, element_at(X, [a,b,a], Two), Xs),
          Xs == [b])).

% edge_list/1
:- check('edge_list empty', edge_list([])).
:- check('edge_list two edges',
         (to_peano(1, One), to_peano(2, Two), to_peano(3, Three),
          edge_list([e(One,Two), e(Two,Three)]))).
:- check('edge_list rejects non-edge',
         (to_peano(1, One), to_peano(2, Two),
          \+ edge_list([e(One,Two), bad]))).

% edge_diffs/3
:- check('edge_diffs empty',
         edge_diffs([], [s(0)], [])).
:- check('edge_diffs single edge',
         (to_peano(1, One), to_peano(2, Two),
          edge_diffs([e(One,Two)], [Two,One], [One]))).
:- check('edge_diffs two edges',
         (to_peano(1, One), to_peano(2, Two), to_peano(3, Three),
          edge_diffs([e(One,Two), e(Two,Three)],
                     [One,Three,Two], [Two,One]))).
:- check('edge_diffs rejects out-of-range node',
         (to_peano(1, One), to_peano(2, Two), to_peano(3, Three),
          \+ edge_diffs([e(One,Three)], [Two,One], _))).

% distinct/1
:- check('distinct empty', distinct([])).
:- check('distinct list', distinct([a,b,c])).
:- check('distinct rejects duplicate', \+ distinct([a,b,a])).
:- check('distinct peano list',
         (to_peano(3, Three), to_peano(2, Two), to_peano(1, One),
          distinct([Three, Two, One]))).

% all_less/2
:- check('all_less empty', all_less(s(0), [])).
:- check('all_less 1,2 below 3',
         (to_peano(3, Three), to_peano(2, Two), to_peano(1, One),
          all_less(Three, [Two, One]))).
:- check('all_less rejects equal bound',
         (to_peano(3, Three), \+ all_less(Three, [Three]))).
:- check('all_less rejects larger value',
         (to_peano(2, Two), to_peano(3, Three),
          \+ all_less(Two, [Three]))).

% von_koch/2
:- check('von_koch single node',
         (to_peano(1, One), von_koch(tree(One, []), [One]))).
:- check('von_koch single node is unique',
         (to_peano(1, One),
          findall(P, von_koch(tree(One, []), P), Ps),
          Ps == [[One]])).
:- check('von_koch two nodes',
         (to_peano(1, One), to_peano(2, Two),
          von_koch(tree(Two, [e(One,Two)]), [One,Two]))).
:- check('von_koch two nodes reversed numbering',
         (to_peano(1, One), to_peano(2, Two),
          von_koch(tree(Two, [e(One,Two)]), [Two,One]))).
:- check('von_koch two nodes has two solutions',
         (to_peano(1, One), to_peano(2, Two),
          findall(P, von_koch(tree(Two, [e(One,Two)]), P), Ps),
          length(Ps, 2))).
:- check('von_koch three-node path',
         (to_peano(1, One), to_peano(2, Two), to_peano(3, Three),
          von_koch(tree(Three, [e(One,Two), e(Two,Three)]),
                   [One,Three,Two]))).
:- check('von_koch three-node path has four solutions',
         (to_peano(1, One), to_peano(2, Two), to_peano(3, Three),
          findall(P, von_koch(tree(Three, [e(One,Two), e(Two,Three)]), P), Ps),
          length(Ps, 4))).
:- check('von_koch three-node star',
         (to_peano(1, One), to_peano(2, Two), to_peano(3, Three),
          von_koch(tree(Three, [e(One,Two), e(One,Three)]),
                   [One,Two,Three]))).
:- check('von_koch rejects self-loop',
         (to_peano(1, One), to_peano(2, Two),
          \+ von_koch(tree(Two, [e(One,One)]), _))).
:- check('von_koch rejects out-of-range edge node',
         (to_peano(1, One), to_peano(2, Two), to_peano(3, Three),
          \+ von_koch(tree(Two, [e(One,Three)]), _))).
:- check('von_koch rejects malformed edge list',
         (to_peano(1, One), to_peano(2, Two),
          \+ von_koch(tree(Two, [e(One,Two), bad]), _))).
:- check('von_koch rejects edge list on one node',
         (to_peano(1, One),
          \+ von_koch(tree(One, [e(One,One)]), _))).

% Repeated library predicates used in proofs
:- check('nat 3',
         (to_peano(3, Three), nat(Three))).
:- check('plus 1 + 2 = 3',
         (to_peano(1, One), to_peano(2, Two), to_peano(3, Three),
          plus(One, Two, Three))).
:- check('times 2 * 3 = 6',
         (to_peano(2, Two), to_peano(3, Three), to_peano(6, Six),
          times(Two, Three, Six))).
:- check('nat_list all naturals',
         (to_peano(2, Two), to_peano(1, One),
          nat_list([Two, One]))).
:- check('nat_list rejects non-natural',
         \+ nat_list([a])).
:- check('list proper', list([a,b,c])).
:- check('list rejects improper list', \+ list([a|a])).
:- check('member present', member(b, [a,b,c])).
:- check('member absent', \+ member(d, [a,b,c])).
:- check('append 2 + 1', append([a,b], [c], [a,b,c])).
:- check('delete one occurrence', delete(b, [a,b,c,b], [a,c,b])).
:- check('permutation valid', permutation([a,b,c], [c,a,b])).
:- check('permutation rejects non-permutation',
         \+ permutation([a,b,c], [a,b,b])).

% Runtime check connecting output conversion to ordinary arithmetic
:- check('from_peano inverse of to_peano',
         (to_peano(5, P), from_peano(P, N), N =:= 5)).

:- halt.
