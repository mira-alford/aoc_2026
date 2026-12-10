:- use_module(library(clpfd)).
:- use_module(library(readutil)).
:- use_module(library(dcg/basics)).


lines(_, Cost, Cost) -->
    call(eos),
    !.

lines(Goal, C1, C2) -->
    call(Goal, Code),
    { barcode_cost(Code, _, Cost), C is Cost + C1 },
    lines(Goal, C, C2).


barcode(part1,[]) -->
    ("\n" | call(eos)),
    !.

barcode(part2,[]) -->
    (call(eos)),
    !.

barcode(part2,Cs) -->
    "\n",
    !,
    barcode(part2,Cs).

barcode(Part,[C|Cs]) -->
%    Constrain C to Raw unless it is _
%    in which case it is unconstrained.
    [Raw],
    { (Raw == 95 ; Raw == 63) ; Raw = C },
    barcode(Part, Cs).


barcode_cost(Barcode, [Pat|Pats], Cost) :-
    length(Pat, Cost),
    fits(Pat, Barcode).


fits([_|_], []).
fits([C|A], [C|Rem]) :-
    append(A, [C], Rotated),
    fits(Rotated, Rem).


day4(Part, Cost) :-
    member(Part, [part1, part2]),
    once(phrase_from_file(lines(barcode(Part), 0, Cost), "./inputs/day4")).
