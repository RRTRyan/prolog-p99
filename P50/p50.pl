% P50: Huffman code. Frequencies are Peano naturals.
% Nodes: fr(S,F) leaves, nd(F,L,R) internal nodes.
% Code words are lists of bits zero/one.
% Depends on P19 plus/3, append/3 (tests).

huffman(Fs, Hs) :-
    huffman_tree(Fs, T),
    codes(T, [], Hs).

huffman_tree([T], T).
huffman_tree(Fs, T) :-
    pick_two(Fs, A, B, Rest),
    weight(A, WA),
    weight(B, WB),
    plus(WA, WB, W),
    insert(nd(W, A, B), Rest, Fs1),
    huffman_tree(Fs1, T).

weight(fr(_, F), F).
weight(nd(F, _, _), F).

pick_two(Fs, A, B, Rest) :-
    remove_min(Fs, A, Fs1),
    remove_min(Fs1, B, Rest).

remove_min([X], X, []).
remove_min([X|Xs], X, [Min0|Rest0]) :-
    remove_min(Xs, Min0, Rest0),
    weight(X, WX),
    weight(Min0, WM),
    WX @=< WM.
remove_min([X|Xs], Min0, [X|Rest0]) :-
    remove_min(Xs, Min0, Rest0),
    weight(X, WX),
    weight(Min0, WM),
    \+ WX @=< WM.

insert(X, [], [X]).
insert(X, [Y|Ys], [X,Y|Ys]) :-
    weight(X, WX),
    weight(Y, WY),
    WX @=< WY.
insert(X, [Y|Ys], [Y|Zs]) :-
    weight(X, WX),
    weight(Y, WY),
    \+ WX @=< WY,
    insert(X, Ys, Zs).

codes(fr(S, _), Code, [hc(S, Code)]).
codes(nd(_, L, R), Code, Hs) :-
    codes(L, [zero|Code], Hs1),
    codes(R, [one|Code], Hs2),
    append(Hs1, Hs2, Hs).
