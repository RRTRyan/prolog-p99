# CLAUDE.md

## Project Overview

**P50** of the 99 Prolog Problems: Huffman code.

## Problem Specification

- `huffman(Fs, Hs)`: `Hs` is the Huffman code table for the frequency
  table `Fs`.
- `Fs` is a list of `fr(Symbol, Frequency)` terms; `Hs` is a list of
  `hc(Symbol, CodeWord)` terms, where code words are lists of the bits
  `zero`/`one`.
- Frequencies are Peano naturals.

## Design notes

- `huffman_tree(Fs,T)` repeatedly removes the two smallest nodes,
  combines them into `nd(W,L,R)` with `W = WL + WR`, and reinserts the
  node, until one node remains.
- `weight/2` reads a node's frequency; `remove_min/3` selects the
  minimum; `insert/3` keeps the list sorted.
- `codes(T,Code,Hs)` walks the tree, extending the code with `zero`
  (left) or `one` (right), and concatenates with `append/3`.

## Properties proved

`p50.pr`, LPTP `p50 o.k.`, no errors or warnings:

- `huffman:specification`: `huffman(Fs,Hs) <=> ex T:
  huffman_tree(Fs,T) & codes(T,[],Hs)`.
- `codes:list`: `codes(T,C,Hs) => list(Hs)`.
- `codes:ground`: `codes(T,C,Hs) & gr(T) & gr(C) => gr(Hs)`.
- `huffman:list`: `huffman(Fs,Hs) => list(Hs)`.

Not proved in this version: optimality of the Huffman tree, prefix
freeness, symbol/weight invariants, and termination.

## Dependencies

- P19 (`../P19/p19.pl` in tests) for `plus/3`, `append/3`.
- LPTP libraries `nat` and `list`.

## Conventions

- Prolog ISO subset; no cut.
