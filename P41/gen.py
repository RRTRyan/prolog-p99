def SOUNDB(R):  # body of soundness about a member e
    return ("(ex [n0,p,q]: ?e = [?n0,?p,?q] & succeeds member(?n0,%s) & succeeds big_even(?n0) &\n"
            "     succeeds plus(?p,?q,?n0) & succeeds is_prime(?p) & succeeds is_prime(?q))") % R
def SOUND(R,L):
    return "all e: succeeds member(?e,%s) =>\n    %s" % (L, SOUNDB(R))
def COMP(R,L):
    return "all [m,g0]: succeeds member(?m,%s) & succeeds big_even(?m) & succeeds goldbach(?m,?g0) =>\n    succeeds member([?m|?g0],%s)" % (R,L)
GBSOUND = ("ex [p,q]: ?g = [?p,?q] & succeeds plus(?p,?q,?n) &\n"
 "   succeeds is_prime(?p) & succeeds is_prime(?q) &\n"
 "   (all [c,d]: succeeds s(s(0)) @=< ?c & succeeds ?c @< ?p & succeeds plus(?c,?d,?n) =>\n"
 "     fails prime_pair(?c,?d))")
DISJ = ("succeeds big_even(?n) & succeeds goldbach(?n,?g) & ?l = [[?n|?g]|?l1] \\/\n"
        "     fails big_even(?n) & ?l = ?l1")
NATS = "(all x: succeeds member(?x,?r) => succeeds nat(?x))"
NATSX = lambda R: "(all x: succeeds member(?x,%s) => succeeds nat(?x))" % R
GBEX = lambda R: "(all m: succeeds member(?m,%s) & succeeds big_even(?m) => (ex g: succeeds goldbach(?m,?g)))" % R

out = []
out.append(r"""/* p41.pr — Formal proofs for P41: A list of Goldbach compositions */

:- initialize.

:- tex_file($(tmp)/p41).
:- thm_file($(tmp)/p41).

:- needs_gr($(tmp)/p41).
:- needs_gr($(tmp)/p40).           % goldbach/2
:- needs_thm($(tmp)/p40).
:- needs_gr($(tmp)/p39).           % range:nat
:- needs_thm($(tmp)/p39).
:- needs_gr($(tmp)/p22).           % range/3
:- needs_thm($(tmp)/p22).
:- needs_gr($(tmp)/p31).           % is_prime/1
:- needs_thm($(tmp)/p31).
:- needs_gr($(tmp)/p19).
:- needs_gr($(tmp)/p17).
:- needs_gr($(tmp)/p04).
:- needs_gr($(lib)/nat/nat).
:- needs_thm($(lib)/nat/nat).
:- needs_gr($(lib)/list/list).
:- needs_thm($(lib)/list/list).
:- needs_gr($(lib)/nat/gcd).
:- needs_thm($(tmp)/gcd).

% ============================================================
% Part A. even/1 and big_even/1
% ============================================================

:- lemma(even:termination,
all n: succeeds nat(?n) => terminates even(?n) & terminates even(s(?n)),
induction(
 [all n: succeeds nat(?n) => terminates even(?n) & terminates even(s(?n))],
 [step([], [],
   [terminates even(0) by completion, terminates even(s(0)) by completion],
   terminates even(0) & terminates even(s(0))),
  step([n],
   [terminates even(?n) & terminates even(s(?n)), succeeds nat(?n)],
   [terminates even(s(s(?n))) by completion],
   terminates even(s(?n)) & terminates even(s(s(?n))))])
).

:- lemma(big_even:termination,
all n: succeeds nat(?n) => terminates big_even(?n),
assume(succeeds nat(?n),
 [succeeds nat(0), succeeds nat(s(0)), succeeds nat(s(s(0))),
  succeeds nat(s(s(s(0)))), succeeds nat(s(s(s(s(0))))),
  terminates s(s(s(s(0)))) @=< ?n by lemma(leq:termination:1),
  terminates even(?n) & terminates even(s(?n)) by lemma(even:termination),
  terminates (s(s(s(s(0)))) @=< ?n & even(?n)),
  terminates big_even(?n) by completion],
 terminates big_even(?n))
).

% ============================================================
% Part B. gb_evens/2
% ============================================================
""")

# soundness
out.append(""":- lemma(gb_evens:sound,
all [r,l]: succeeds gb_evens(?r,?l) =>
  (%s),
induction(
 [all [r,l]: succeeds gb_evens(?r,?l) =>
   (%s)],
 [step([], [],
   assume(succeeds member(?e,[]),
    [def succeeds member(?e,[]) by completion, ff],
    %s),
   %s),
  step([n,ns,l,g,l1],
   [%s,
    %s,
    succeeds gb_evens(?ns,?l1)],
   assume(succeeds member(?e,?l),
    cases(
     succeeds big_even(?n) & succeeds goldbach(?n,?g) & ?l = [[?n|?g]|?l1],
     [%s by theorem(goldbach:sound),
      exist([p,q],
       ?g = [?p,?q] & succeeds plus(?p,?q,?n) &
       succeeds is_prime(?p) & succeeds is_prime(?q) &
       (all [c,d]: succeeds s(s(0)) @=< ?c & succeeds ?c @< ?p & succeeds plus(?c,?d,?n) =>
         fails prime_pair(?c,?d)),
       [succeeds member(?e,[[?n|?g]|?l1]),
        def succeeds member(?e,[[?n|?g]|?l1]) by completion,
        cases(
         ?e = [?n|?g],
         [?e = [?n,?p,?q],
          succeeds member(?n,[?n|?ns]),
          ?e = [?n,?p,?q] & succeeds member(?n,[?n|?ns]) & succeeds big_even(?n) &
          succeeds plus(?p,?q,?n) & succeeds is_prime(?p) & succeeds is_prime(?q)],
         succeeds member(?e,?l1),
         [%s,
          exist([n0,p1,q1],
           ?e = [?n0,?p1,?q1] & succeeds member(?n0,?ns) & succeeds big_even(?n0) &
           succeeds plus(?p1,?q1,?n0) & succeeds is_prime(?p1) & succeeds is_prime(?q1),
           [succeeds member(?n0,[?n|?ns])],
           %s)],
         %s)],
       %s)],
     fails big_even(?n) & ?l = ?l1,
     [succeeds member(?e,?l1),
      %s,
      exist([n0,p1,q1],
       ?e = [?n0,?p1,?q1] & succeeds member(?n0,?ns) & succeeds big_even(?n0) &
       succeeds plus(?p1,?q1,?n0) & succeeds is_prime(?p1) & succeeds is_prime(?q1),
       [succeeds member(?n0,[?n|?ns])],
       %s)],
     %s),
    %s),
   %s)])
).
""" % (SOUND("?r","?l"), SOUND("?r","?l"), SOUNDB("[]"), SOUND("[]","[]"),
       SOUND("?ns","?l1"), DISJ, GBSOUND,
       SOUNDB("?ns"), SOUNDB("[?n|?ns]"), SOUNDB("[?n|?ns]"), SOUNDB("[?n|?ns]"),
       SOUNDB("?ns"), SOUNDB("[?n|?ns]"), SOUNDB("[?n|?ns]"), SOUNDB("[?n|?ns]"),
       SOUND("[?n|?ns]","?l")))

# completeness
out.append(""":- lemma(gb_evens:complete,
all [r,l]: succeeds gb_evens(?r,?l) =>
  (%s),
induction(
 [all [r,l]: succeeds gb_evens(?r,?l) =>
   (%s)],
 [step([], [],
   assume(succeeds member(?m,[]) & succeeds big_even(?m) & succeeds goldbach(?m,?g0),
    [def succeeds member(?m,[]) by completion, ff],
    succeeds member([?m|?g0],[])),
   %s),
  step([n,ns,l,g,l1],
   [%s,
    %s,
    succeeds gb_evens(?ns,?l1)],
   assume(succeeds member(?m,[?n|?ns]) & succeeds big_even(?m) & succeeds goldbach(?m,?g0),
    [def succeeds member(?m,[?n|?ns]) by completion,
     cases(
      ?m = ?n,
      cases(
       succeeds big_even(?n) & succeeds goldbach(?n,?g) & ?l = [[?n|?g]|?l1],
       [succeeds goldbach(?n,?g0),
        ?g = ?g0 by theorem(goldbach:uniqueness),
        succeeds member([?n|?g],[[?n|?g]|?l1]),
        succeeds member([?m|?g0],?l)],
       fails big_even(?n) & ?l = ?l1,
       [succeeds big_even(?n), ff],
       succeeds member([?m|?g0],?l)),
      succeeds member(?m,?ns),
      [succeeds member([?m|?g0],?l1),
       cases(
        succeeds big_even(?n) & succeeds goldbach(?n,?g) & ?l = [[?n|?g]|?l1],
        [succeeds member([?m|?g0],[[?n|?g]|?l1]), succeeds member([?m|?g0],?l)],
        fails big_even(?n) & ?l = ?l1,
        succeeds member([?m|?g0],?l),
        succeeds member([?m|?g0],?l))],
      succeeds member([?m|?g0],?l))],
    succeeds member([?m|?g0],?l)),
   %s)])
).
""" % (COMP("?r","?l"), COMP("?r","?l"), COMP("[]","[]"), COMP("?ns","?l1"), DISJ, COMP("[?n|?ns]","?l")))

# types
out.append(""":- lemma(gb_evens:types,
all [r,l]: succeeds gb_evens(?r,?l) => succeeds list(?l),
induction(
 [all [r,l]: succeeds gb_evens(?r,?l) => succeeds list(?l)],
 [step([], [], [], succeeds list([])),
  step([n,ns,l,g,l1],
   [succeeds list(?l1), %s, succeeds gb_evens(?ns,?l1)],
   cases(
    succeeds big_even(?n) & succeeds goldbach(?n,?g) & ?l = [[?n|?g]|?l1], succeeds list(?l),
    fails big_even(?n) & ?l = ?l1, succeeds list(?l),
    succeeds list(?l)),
   succeeds list(?l))])
).
""" % DISJ)

# ground
out.append(""":- lemma(gb_evens:ground,
all [r,l]: succeeds gb_evens(?r,?l) & gr(?r) => gr(?l),
[induction(
  [all [r,l]: succeeds gb_evens(?r,?l) => gr(?r) => gr(?l)],
  [step([], [], [], gr([]) => gr([])),
   step([n,ns,l,g,l1],
    [gr(?ns) => gr(?l1), %s, succeeds gb_evens(?ns,?l1)],
    assume(gr([?n|?ns]),
     [gr(?n), gr(?ns), gr(?l1),
      cases(
       succeeds big_even(?n) & succeeds goldbach(?n,?g) & ?l = [[?n|?g]|?l1],
       [gr(?g) by lemma(goldbach:ground), gr([[?n|?g]|?l1]), gr(?l)],
       fails big_even(?n) & ?l = ?l1,
       gr(?l),
       gr(?l))],
     gr(?l)),
    gr([?n|?ns]) => gr(?l))]),
 assume(succeeds gb_evens(?r,?l) & gr(?r), [gr(?r) => gr(?l), gr(?l)], gr(?l))]
).
""" % DISJ)

# termination
out.append(""":- lemma(gb_evens:termination,
all [r,l]: succeeds list(?r) & %s => terminates gb_evens(?r,?l),
[induction(
  [all r: succeeds list(?r) => %s => (all l: terminates gb_evens(?r,?l))],
  [step([], [],
    assume(%s, terminates gb_evens([],?l) by completion, all l: terminates gb_evens([],?l)),
    %s => (all l: terminates gb_evens([],?l))),
   step([n,ns],
    [%s => (all l: terminates gb_evens(?ns,?l)), succeeds list(?ns)],
    assume(%s,
     [succeeds member(?n,[?n|?ns]),
      succeeds nat(?n),
      assume(succeeds member(?x,?ns),
       [succeeds member(?x,[?n|?ns]), succeeds nat(?x)],
       succeeds nat(?x)),
      all l: terminates gb_evens(?ns,?l),
      terminates big_even(?n) by lemma(big_even:termination),
      gr(?n) by lemma(nat:ground),
      assume(succeeds big_even(?n),
       terminates goldbach(?n,?g) by theorem(goldbach:termination),
       terminates goldbach(?n,?g)),
      terminates (big_even(?n) & goldbach(?n,?g) & ?l = [[?n|?g]|?l1]),
      terminates (~ big_even(?n) & ?l = ?l1),
      terminates gb_evens(?ns,?l1),
      terminates ((big_even(?n) & goldbach(?n,?g) & ?l = [[?n|?g]|?l1] \\/
                   ~ big_even(?n) & ?l = ?l1) & gb_evens(?ns,?l1)),
      all [g,l1]: terminates ((big_even(?n) & goldbach(?n,?g) & ?l = [[?n|?g]|?l1] \\/
                   ~ big_even(?n) & ?l = ?l1) & gb_evens(?ns,?l1)),
      terminates gb_evens([?n|?ns],?l) by completion],
     all l: terminates gb_evens([?n|?ns],?l)),
    %s => (all l: terminates gb_evens([?n|?ns],?l)))]),
 assume(succeeds list(?r) & %s,
  [%s => (all l: terminates gb_evens(?r,?l)), terminates gb_evens(?r,?l)],
  terminates gb_evens(?r,?l))]
).
""" % (NATS, NATS, NATSX("[]"), NATSX("[]"), NATSX("?ns"),
       NATSX("[?n|?ns]").replace("all x","all y").replace("?x","?y"),
       NATSX("[?n|?ns]").replace("all x","all y").replace("?x","?y"), NATS, NATS))

# existence
out.append(""":- lemma(gb_evens:existence,
all r: succeeds list(?r) & %s & %s => (ex l: succeeds gb_evens(?r,?l)),
[induction(
  [all r: succeeds list(?r) => %s & %s => (ex l: succeeds gb_evens(?r,?l))],
  [step([], [],
    assume(%s & %s,
     [succeeds gb_evens([],[]), ex l: succeeds gb_evens([],?l)],
     ex l: succeeds gb_evens([],?l)),
    %s & %s => (ex l: succeeds gb_evens([],?l))),
   step([n,ns],
    [%s & %s => (ex l: succeeds gb_evens(?ns,?l)), succeeds list(?ns)],
    assume(%s & %s,
     [succeeds member(?n,[?n|?ns]),
      succeeds nat(?n),
      assume(succeeds member(?x,?ns),
       [succeeds member(?x,[?n|?ns]), succeeds nat(?x)],
       succeeds nat(?x)),
      assume(succeeds member(?m,?ns) & succeeds big_even(?m),
       [succeeds member(?m,[?n|?ns]), ex g: succeeds goldbach(?m,?g)],
       ex g: succeeds goldbach(?m,?g)),
      ex l: succeeds gb_evens(?ns,?l),
      exist(l1, succeeds gb_evens(?ns,?l1),
       [terminates big_even(?n) by lemma(big_even:termination),
        succeeds big_even(?n) \\/ fails big_even(?n),
        cases(
         succeeds big_even(?n),
         [ex g: succeeds goldbach(?n,?g),
          exist(g, succeeds goldbach(?n,?g),
           [[[?n|?g]|?l1] = [[?n|?g]|?l1],
            succeeds gb_evens([?n|?ns],[[?n|?g]|?l1]) by sld,
            ex l: succeeds gb_evens([?n|?ns],?l)],
           ex l: succeeds gb_evens([?n|?ns],?l))],
         fails big_even(?n),
         [?l1 = ?l1,
          succeeds gb_evens([?n|?ns],?l1) by sld,
          ex l: succeeds gb_evens([?n|?ns],?l)],
         ex l: succeeds gb_evens([?n|?ns],?l))],
       ex l: succeeds gb_evens([?n|?ns],?l))],
     ex l: succeeds gb_evens([?n|?ns],?l)),
    %s & %s => (ex l: succeeds gb_evens([?n|?ns],?l)))]),
 assume(succeeds list(?r) & %s & %s,
  [%s & %s => (ex l: succeeds gb_evens(?r,?l)), ex l: succeeds gb_evens(?r,?l)],
  ex l: succeeds gb_evens(?r,?l))]
).
""" % ((NATS, GBEX("?r"))*2 + (NATSX("[]"), GBEX("[]"))*2 + (NATSX("?ns"), GBEX("?ns")) +
       (NATSX("[?n|?ns]").replace("all x","all y").replace("?x","?y"), GBEX("[?n|?ns]"))*2 +
       (NATS, GBEX("?r"))*2))

# uniqueness
out.append(""":- lemma(gb_evens:uniqueness,
all [r,l1,l2]: succeeds gb_evens(?r,?l1) & succeeds gb_evens(?r,?l2) => ?l1 = ?l2,
[induction(
  [all [r,l1]: succeeds gb_evens(?r,?l1) => (all l2: succeeds gb_evens(?r,?l2) => ?l1 = ?l2)],
  [step([], [],
    assume(succeeds gb_evens([],?l2), [def succeeds gb_evens([],?l2) by completion], [] = ?l2),
    all l2: succeeds gb_evens([],?l2) => [] = ?l2),
   step([n,ns,l,g,l1],
    [all l2: succeeds gb_evens(?ns,?l2) => ?l1 = ?l2, %s, succeeds gb_evens(?ns,?l1)],
    assume(succeeds gb_evens([?n|?ns],?l2),
     [def succeeds gb_evens([?n|?ns],?l2) by completion,
      exist([g2,l3],
       (succeeds big_even(?n) & succeeds goldbach(?n,?g2) & ?l2 = [[?n|?g2]|?l3] \\/
        fails big_even(?n) & ?l2 = ?l3) & succeeds gb_evens(?ns,?l3),
       [?l1 = ?l3,
        cases(
         succeeds big_even(?n) & succeeds goldbach(?n,?g) & ?l = [[?n|?g]|?l1],
         cases(
          succeeds big_even(?n) & succeeds goldbach(?n,?g2) & ?l2 = [[?n|?g2]|?l3],
          [?g = ?g2 by theorem(goldbach:uniqueness), ?l = ?l2],
          fails big_even(?n) & ?l2 = ?l3, [ff], ?l = ?l2),
         fails big_even(?n) & ?l = ?l1,
         cases(
          succeeds big_even(?n) & succeeds goldbach(?n,?g2) & ?l2 = [[?n|?g2]|?l3], [ff],
          fails big_even(?n) & ?l2 = ?l3, ?l = ?l2, ?l = ?l2),
         ?l = ?l2)],
       ?l = ?l2)],
     ?l = ?l2),
    all l2: succeeds gb_evens([?n|?ns],?l2) => ?l = ?l2)]),
 assume(succeeds gb_evens(?r,?l1) & succeeds gb_evens(?r,?l2),
  [all l2: succeeds gb_evens(?r,?l2) => ?l1 = ?l2, ?l1 = ?l2], ?l1 = ?l2)]
).
""" % DISJ)

exec(open('genC.py').read())
open('partB.pr','w').write("\n".join(out))
