:- module(sudoku, [sudoku_menu/0, play_sudoku/0, solve_grid/2, parse_row/2, example_grid/1]).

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

play_sudoku :-
    nl, writeln('== Play Sudoku =='),
    writeln('1  Warm-up (3 empty squares)'),
    writeln('2  Classic puzzle'),
    writeln('3  Play your own puzzle'),
    writeln('0  Main menu'),
    prompt_line('Choose a number: ', Choice),
    (   memberchk(Choice, [eof, "0", "q"]) -> true
    ;   Choice == "1" -> warmup_grid(Grid), start_board(Grid)
    ;   Choice == "2" -> example_grid(Grid), start_board(Grid)
    ;   Choice == "3" ->
        row_instructions,
        (   read_rows(1, Grid)
        ->  (   once(solve_grid(Grid, _)) -> start_board(Grid)
            ;   writeln('These clues have no solution. Check your puzzle.'), play_sudoku )
        ;   true )
    ;   writeln('Enter 1, 2, 3, or 0.'), play_sudoku
    ).

warmup_grid([[5,3,0,6,7,8,9,1,2],
             [6,7,2,1,9,5,3,4,8],
             [1,9,8,3,4,2,5,6,7],
             [8,5,9,7,6,1,4,2,3],
             [4,2,6,8,0,3,7,9,1],
             [7,1,3,9,2,4,8,5,6],
             [9,6,1,5,3,7,2,8,4],
             [2,8,7,4,1,9,6,3,5],
             [3,4,5,2,8,6,1,7,0]]).

start_board(Clues) :-
    writeln('Fill each dot. Use 1-9 once in every row, column and 3x3 box.'),
    writeln('Type row column digit, like 1 3 4. Use 0 to erase your entry, or q to leave.'),
    play_board(Clues, Clues).

play_board(Clues, Board) :-
    nl, writeln('      1 2 3   4 5 6   7 8 9'),
    print_grid(Board, numbered),
    (   member(Row, Board), memberchk(0, Row)
    ->  read_move(Clues, Board)
    ;   writeln('You solved the Sudoku!')
    ).

read_move(Clues, Board) :-
    prompt_line('Your move (row column digit): ', Line),
    (   memberchk(Line, [eof, "q"]) -> true
    ;   parse_move(Line, R, C, Digit)
    ->  apply_move(Clues, Board, R, C, Digit, Result),
        (   Result = moved(Next) -> play_board(Clues, Next)
        ;   Result = error(Message), writeln(Message), read_move(Clues, Board) )
    ;   writeln('Enter three digits separated by spaces. Rows and columns run from 1 to 9.'),
        read_move(Clues, Board)
    ).

parse_move(Line, R, C, Digit) :-
    split_string(Line, " ", "", [Row, Column, Value]),
    maplist(string_codes, [Row,Column,Value], [[A],[B],[D]]),
    between(49, 57, A), between(49, 57, B), between(48, 57, D),
    R is A - 48, C is B - 48, Digit is D - 48.

apply_move(Clues, Board, R, C, Digit, Result) :-
    nth1(R, Clues, ClueRow), nth1(C, ClueRow, Clue),
    (   Clue =\= 0 -> Result = error('That is a starting clue. Choose a different square.')
    ;   nth1(R, Board, Row, OtherRows), nth1(C, Row, _, OtherCells),
        nth1(C, NewRow, Digit, OtherCells), nth1(R, Next, NewRow, OtherRows),
        (   Digit == 0 -> Result = moved(Next)
        ;   once(solve_grid(Next, _)) -> Result = moved(Next)
        ;   Result = error('That number cannot complete this puzzle. Try another.')
        )
    ).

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
    ->  row_instructions,
        ( read_rows(1, Grid) -> show_result(Grid), sudoku_menu ; true )
    ;   writeln('Enter 1, 2, or 0.'), sudoku_menu
    ).

row_instructions :-
    writeln('Enter 9 rows. Use 1-9 for clues and . or 0 for blanks.'),
    writeln('Spaces are optional. Enter q to return to the main menu.').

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

print_grid(Grid) :- print_grid(Grid, plain).

print_grid(Grid, Style) :-
    forall(nth1(Index, Grid, Row),
           ( ( 1 =:= Index mod 3 -> border(Style) ; true ),
             ( Style == numbered -> format('~d   ', [Index]) ; true ),
             maplist(display_cell, Row, [A,B,C,D,E,F,G,H,I]),
             format('| ~w ~w ~w | ~w ~w ~w | ~w ~w ~w |~n', [A,B,C,D,E,F,G,H,I]) )),
    border(Style).

border(Style) :-
    ( Style == numbered -> write('    ') ; true ),
    writeln('+-------+-------+-------+').
display_cell(0, '.') :- !.
display_cell(N, N).
