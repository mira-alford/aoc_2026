:- use_module(library(clpq)).
:- use_module(library(readutil)).
:- use_module(library(dcg/basics)).
:- use_module(library(pcre)).
:- use_module(library(assoc)).

% Parsing:

var(V) -->
    string(V_),
    {string_codes(V,V_)}.

coord(X,Y) -->
    integer(X),
    ",",
    integer(Y).


constraint(V, at(V,X,Y)) -->
    "at",
    whites,
    coord(X,Y).

constraint(V, between(V,A,B)) -->
    "between",
    whites,
    var(A),
    whites,
    "and",
    whites,
    var(B).

constraint(V, from(V,DX,DY,O)) -->
    coord(DX,DY),
    whites,
    "from",
    whites,
    var(O).


line(Constraint) -->
    var(V),
    whites,
    "is",
    whites,
    constraint(V, Constraint).


lines([]) -->
    call(eos),
    !.

lines([L|Ls]) -->
    line(L),
    "\n",
    lines(Ls).

% Encoding Constraints:

constrain(at(V,X,Y), Assoc) :-
    get_assoc(V,Assoc,Ax- Ay),
    {'=:='(Ax, X)},
    {'=:='(Ay, Y)}.

constrain(between(V,L,U), Assoc) :-
    get_assoc(V,Assoc,Vx- Vy),
    get_assoc(L,Assoc,Lx- Ly),
    get_assoc(U,Assoc,Ux- Uy),
    {'=:='(Vx, (Lx + Ux) / 2)},
    {'=:='(Vy, (Ly + Uy) / 2)}.

constrain(from(A,Dx,Dy,B), Assoc) :-
    get_assoc(A,Assoc,Ax- Ay),
    get_assoc(B,Assoc,Bx- By),
    {'=:='(Ax, Bx + Dx)},
    {'=:='(Ay, By + Dy)}.


constraints([],_).
constraints([C|Cons], Assoc) :-
    constrain(C,Assoc),
    constraints(Cons, Assoc).

% The other stuff:

vars(at(A,_,_), [A]).
vars(between(A,B,C), [A,B,C]).
vars(from(A,_,_,B), [A,B]).


attach_unbound(K,K- _).

make_assoc(Constraints, Assoc) :-
    maplist(vars,Constraints,List),
    flatten(List,List1),
    list_to_set(List1, List2),
    maplist(attach_unbound,List2,List3),
    list_to_assoc(List3,Assoc).

relation(Constraints, Assoc) :-
    make_assoc(Constraints, Assoc),
    constraints(Constraints, Assoc).

solve_for(Constraints, Key, Result) :-
    relation(Constraints, Solutions),
    get_assoc(Key, Solutions, Result).

day7(Part, Result) :-
    member(Part, [part1, part2]),
    % File = "test_input",
    File = "./inputs/day7",
    once(phrase_from_file(lines(Constraints), File, [])),
    (  (Part = part1 -> Key = "SHOVEL")
    ;  (Part = part2 -> Key = "X")
    ),
    solve_for(Constraints, Key, Result).
