:- use_module(library(clpfd)).
:- use_module(library(readutil)).
:- use_module(library(dcg/basics)).
:- use_module(library(pcre)).

% Parsing:

:- dynamic wire/2.
:- dynamic light/1.


list(_, [Adj]) --> number(Adj).

list(N, [Adj|Adjs]) -->
    number(Adj),
    ",",
    list(N, Adjs).


lines -->
    (call(eos)),
    !.

lines -->
    number(N),
    "-",
    list(N,Adjs),
    "\n",
    {forall(member(Adj, Adjs), assertz(wire(N,Adj)))},
    lines.


load(File) :-
    retractall(wire(_,_)),
    retractall(light(_)),
    once(phrase_from_file(lines, File, [])),
    forall(adj(A,B), (light(A) -> true ; assertz(light(A)))).

% Graph Rep:

adj(A,B) :-
    (  wire(A,B)
    ;  wire(B,A)
    ).

neighbours(N,Count) :-
    light(N),
    aggregate_all(count, adj(N,_), Count).

corner(N) :- neighbours(N,2).

edge(N) :- neighbours(N,3).

% Solution:

all_different([]).
all_different([X|Xs]) :-
    maplist(dif(X), Xs),
    all_different(Xs).


opposite(A,B,C) :-
    adj(A,B),
    adj(B,C),
    A \= C,
    \+ (adj(A,Bad), adj(C,Bad), Bad \= B).

opposite(A,B,C) :-
    adj(A,M1),
    adj(B,M1),
    adj(A,M2),
    adj(B,M2),
    adj(B,M3),
    adj(C,M3),
    adj(B,M4),
    adj(C,M4),
    M1 > M2,
    M3 > M4,
    all_different([A,B,C,M1,M2,M3,M4]).


square(A,B,C,D) :-
    adj(A,B),
    adj(B,C),
    adj(C,D),
    adj(D,A),
    all_different([A,B,C,D]).


line(Fst,Snd,[Fst,Snd],Snd) :- \+ opposite(Fst,Snd,Thrd).

line(Fst,Snd,[Fst|Line],End) :-
    opposite(Fst,Snd,Thrd),
    line(Snd,Thrd,Line,End).


part1(Center, Line) :-
    corner(C),
    square(C,_,N,_),
    line(C,N,Line,_),
    length(Line,L),
    Idx is L // 2,
    nth0(Idx, Line, Center),
    !.


coords(Light,[0,0]) :- aggregate_all(min(C),corner(C),Light).

coords(Light,[X,Y]) :-
    X #= 0,
    Y #> 0,
    coords(Origin,[0,0]),
    aggregate_all(min(D),adj(Origin,D),Dir),
    line(Origin,Dir,Line,_),
    nth0(Y,Line,Light).

coords(Light,[X,Y]) :-
    X #> 0,
    Y #= 0,
    coords(Origin,[0,0]),
    aggregate_all(max(D),adj(Origin,D),Dir),
    line(Origin,Dir,Line,_),
    nth0(X,Line,Light).

coords(Light,[X,Y]) :-
    (  nonvar(X)
    ;  nonvar(Y)
    ),
    X #> 0,
    Y #> 0,
    coords(C1,[X,0]),
    coords(C2,[0,Y]),
    adj(C1,C1D),
    \+ opposite(_,C1,C1D),
    adj(C2,C2D),
    \+ opposite(_,C2,C2D),
    line(C1,C1D,Col,_),
    line(C2,C2D,Row,_),
    intersection(Col,Row,[Light]),
    !.

coords(Light,[X,Y]) :-
    nonvar(Light),
    X #> 0,
    Y #> 0,
    adj(Light,D1),
    adj(Light,D2),
    D1 \= D2,
    line(Light,D1,_,X0),
    line(Light,D2,_,Y0),
    coords(X0,[0,Y]),
    coords(Y0,[X,0]),
    !.


dims(N) :-
    aggregate_all(count,light(L),Count),
    Count #= N * N,
    N #>= 0.

flip(CX,CY,[X1,Y1],[X2,Y2]) :-
    dims(Dims),
    Mid is Dims // 2,
    [CX,CY] ins (-1 \/ 1),
    DX #= Mid - X1,
    DY #= Mid - Y1,
    X2 #= Mid + CX * DX,
    Y2 #= Mid + CY * DY.

offset([DX,DY],[X,Y],[X1,Y1]) :-
    X1 #= X + DX,
    Y1 #= Y + DY.


rotate(N,[X,Y],[X,Y]) :- N #= 0.

rotate(N,[X,Y],[X2,Y2]) :-
    N #> 0,
    dims(Dims),
    Mid is Dims // 2,
    XT  #= X - Mid,
    YT  #= Y - Mid,
    XT1 #= -YT,
    YT1 #= XT,
    X1  #= XT1 + Mid,
    Y1  #= YT1 + Mid,
    M   #= N-1,
    rotate(M,[X1,Y1],[X2,Y2]).


fit([],XY,XY).
fit([Goal|Goals],[X,Y],[Xt,Yt]) :-
    call(Goal,[X,Y],[X1,Y1]),
    fit(Goals,[X1,Y1],[Xt,Yt]).


fit(Dx,Dy,Fx,Fy,R,[X,Y],[Xt,Yt]) :-
    Goals = [offset([Dx,Dy]), flip(Fx,Fy), rotate(R)],
    fit(Goals,[X,Y],[Xt,Yt]).

%    offset([Dx,Dy],[X,Y],[X1,Y1]),
%    flip(Fx,Fy,[X1,Y1],Xt,Yt),
%    rotate(R,[X,Y])

coords_eq([X,Y],[A,B]) :-
    X #= A,
    Y #= B.

vec_mul(C,[X1,Y1],[X2,Y2]) :-
    {X2 = X1 * C},
    {Y2 = Y1 * C}.

vec_add([X1,Y1],[X2,Y2],[X3,Y3]) :-
    {X3 = X1 + X2},
    {Y3 = Y1 + Y2}.

vec_sub([X1,Y1],[X2,Y2],[X3,Y3]) :-
    {X3 = X1 - X2},
    {Y3 = Y1 - Y2}.

:- use_module(library(clpr)).

coefs([L1,L2,L3,LG],C1,C2) :-
    maplist(coords,[L1,L2,L3,LG],[P,P1,P2,G]),
    vec_sub(P1,P,B1),
    vec_sub(P2,P,B2),
    vec_mul(C1,B1,I),
    vec_mul(C2,B2,J),
    vec_add(I,J,Delta),
    vec_add(P,Delta,G).

part2(C1,C2,G) :-
    coefs([1,2,3,2026],C1,C2),
    % Transformed = [[11.0,20.0],[10.0,22.0],[12.0,20.0],[_,_]],
    Transformed = [[47,30],[29,59],[56,35],[_,_]],
    Transformed = [P,P1,P2,G],
    vec_sub(P1,P,B1),
    vec_sub(P2,P,B2),
    vec_mul(C1,B1,I),
    vec_mul(C2,B2,J),
    vec_add(I,J,Delta),
    vec_add(P,Delta,G).

%    Targets = [[11,20],[10,_],[_,_],[_,_]],
%    Targets = [[47,30],[29,59],[56,35],[_,_]],

%    maplist(fit(Dx,Dy,Fx,Fy,R),C,C1),
%    maplist(offset([Dx,Dy]),C,C1),
%    maplist(flip(Cx,Cy),C1,C2),
%    maplist(rotate(R),C2,C3),
%    maplist(coords_eq,C1,Targets).

day6(Part, Result) :-
    member(Part, [part1, part2]),
    load("./test_input"),
    (Part=part1 -> once(part1(Result))).
