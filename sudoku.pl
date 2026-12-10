:- module(sudoku, [sudoku_menu/0, solve_grid/2, parse_row/2, example_grid/1]).

:- use_module(library(clpfd)).
:- use_module(library(lists)).
:- use_module(console).

example_grid([[5,3,0,0,7,0,0,0,0],
              [6,0,0,1,9,5,0,0,0],
              [0,9,8,0,0,0,0,6,0],
              [8,0,0,0,6,0,0,0,3],
              [4,0,0,8,0,3,0,0,1],
              [7,0,0,0,2,0,0,0,6],
              [0,6,0,0,0,0,2,8,0],
              [0,0,0,4,1,9,0,0,5],
              [0,0,0,0,8,0,0,7,9]]).

% The input uses zero for blanks. Each answer is a completed grid.
solve_grid(Puzzle, Grid) :-
    length(Puzzle, 9),
    maplist(puzzle_row, Puzzle, Grid),
    append(Grid, Cells),
    Cells ins 1..9,
    maplist(all_distinct, Grid),
    transpose(Grid, Columns),
    maplist(all_distinct, Columns),
    block_rows(Grid),
    labeling([ff], Cells).

puzzle_row(Clues, Cells) :-
    length(Clues, 9),
    maplist(clue, Clues, Cells).

clue(0, _) :- !.
clue(Value, Value) :- integer(Value), between(1, 9, Value).

block_rows([]).
block_rows([A,B,C|Rest]) :-
    blocks(A, B, C),
    block_rows(Rest).

blocks([], [], []).
blocks([A,B,C|Top], [D,E,F|Middle], [G,H,I|Bottom]) :-
    all_distinct([A,B,C,D,E,F,G,H,I]),
    blocks(Top, Middle, Bottom).

sudoku_menu :-
    nl, writeln('== Sudoku Solver =='),
    writeln('1  Solve the example'),
    writeln('2  Enter a puzzle'),
    writeln('0  Main menu'),
    prompt_line('Choose a number: ', Choice),
    (   memberchk(Choice, [eof, "0", "q"])
    ->  true
    ;   Choice == "1"
    ->  example_grid(Grid), show_result(Grid), sudoku_menu
    ;   Choice == "2"
    ->  writeln('Enter 9 rows. Use 1-9 for clues and . or 0 for blanks.'),
        writeln('Spaces are optional. Enter q to return to the main menu.'),
        ( read_rows(1, Grid) -> show_result(Grid), sudoku_menu ; true )
    ;   writeln('Enter 1, 2, or 0.'), sudoku_menu
    ).

read_rows(10, []) :- !.
read_rows(Index, [Row|Rest]) :-
    format(string(Prompt), 'Row ~d: ', [Index]),
    prompt_line(Prompt, Line),
    \+ memberchk(Line, [eof, "q"]),
    (   parse_row(Line, Row)
    ->  Next is Index + 1, read_rows(Next, Rest)
    ;   writeln('Use exactly 9 cells containing digits or dots.'),
        read_rows(Index, [Row|Rest])
    ).

parse_row(Line, Row) :-
    string_chars(Line, Chars),
    exclude(space_char, Chars, Digits),
    length(Digits, 9),
    maplist(cell_digit, Digits, Row).

space_char(C) :- char_type(C, space).
cell_digit('.', 0) :- !.
cell_digit(C, N) :- char_code(C, Code), between(48, 57, Code), N is Code - 48.

show_result(Grid) :-
    nl, writeln('Puzzle'), print_grid(Grid),
    once(findnsols(2, Answer, solve_grid(Grid, Answer), Answers)),
    (   Answers = []
    ->  writeln('No solution. Check the clues.')
    ;   Answers = [First|More],
        ( More == [] -> writeln('Unique solution') ; writeln('Multiple solutions. Showing one:') ),
        print_grid(First)
    ).

print_grid(Grid) :-
    forall(nth1(Index, Grid, Row),
           ( ( 1 =:= Index mod 3 -> border ; true ),
             maplist(display_cell, Row, [A,B,C,D,E,F,G,H,I]),
             format('| ~w ~w ~w | ~w ~w ~w | ~w ~w ~w |~n', [A,B,C,D,E,F,G,H,I]) )),
    border.

border :- writeln('+-------+-------+-------+').
display_cell(0, '.') :- !.
display_cell(N, N).
