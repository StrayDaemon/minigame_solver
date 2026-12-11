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
    menu_choice('== Play Sudoku ==',
                ["1"-'Warm-up (3 empty squares)', "2"-'Classic puzzle',
                 "3"-'Play your own puzzle', "0"-'Main menu'], Choice),
    (   Choice == "0" -> true
    ;   Choice == "1" -> warmup_grid(Grid), start_board(Grid)
    ;   Choice == "2" -> example_grid(Grid), start_board(Grid)
    ;   (   read_rows(1, [], none, Grid)
        ->  (   once(solve_grid(Grid, _)) -> start_board(Grid)
            ;   notice('These clues have no solution. Check your puzzle.'), continue_screen, play_sudoku )
        ;   true )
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
    append(Clues, Cells),
    ( nth1(Start, Cells, 0) -> true ; Start = none ),
    play_board(Clues, Clues, Start, none, none).

play_board(Clues, Board, Start, Last, Message) :-
    (   member(Row, Board), memberchk(0, Row)
    ->  (   interactive_screen
        ->  pick_cell(9, digit, Start, draw_sudoku(Clues, Board, Last, Message), Pos, Key),
            ( Key == quit -> true
            ; Key = digit(Digit), R is (Pos-1)//9+1, C is (Pos-1) mod 9+1,
              enter_cell(Clues, Board, Pos, Last, R, C, Digit) )
        ;   draw_sudoku(Clues, Board, Last, Message, none),
            read_move(Clues, Board, Last) )
    ;   draw_sudoku(Clues, Board, Last, none, none),
        result_line('You solved the Sudoku!'), continue_screen
    ).

draw_sudoku(Clues, Board, Last, Message, Cursor) :-
    new_screen,
    writeln('Fill each dot. Use 1-9 once in every row, column and 3x3 box.'),
    ( interactive_screen -> writeln('Arrows move    1-9 fill    0 erases    Q leaves')
    ; writeln('Type row column digit, like 1 3 4. Use 0 to erase your entry, or q to leave.') ),
    write('Key:  . empty    5 starting clue    '), ink(accent, '+5 your entry'),
    write('    '), ink(accent, '> <'), write(' cursor    '), ink(latest, '[ ]'), writeln(' last move'),
    ( integer(Cursor) -> writeln('Gray shading: squares in your row, column, or 3x3 box.') ; true ),
    nl, writeln('        1     2     3       4     5     6       7     8     9'),
    print_grid(Board, numbered(Clues,Cursor,Last)), notice(Message).

read_move(Clues, Board, Last) :-
    prompt_line('Your move (row column digit): ', Line),
    (   memberchk(Line, [eof, "q"]) -> true
    ;   parse_move(Line, R, C, Digit)
    ->  Pos is (R-1)*9+C, enter_cell(Clues, Board, Pos, Last, R, C, Digit)
    ;   play_board(Clues, Board, none, Last, 'Enter three digits separated by spaces. Rows and columns run from 1 to 9.')
    ).

enter_cell(Clues, Board, Pos, Last, R, C, Digit) :-
    apply_move(Clues, Board, R, C, Digit, Result),
    (   Result = moved(Next)
    ->  ( Next == Board -> Changed = Last ; Changed = Pos ),
        play_board(Clues, Next, Pos, Changed, none)
    ;   Result = error(Message), play_board(Clues, Board, Pos, Last, Message)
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
    menu_choice('== Sudoku Solver ==',
                ["1"-'Solve the example', "2"-'Enter a puzzle', "0"-'Main menu'], Choice),
    (   Choice == "0"
    ->  true
    ;   Choice == "1"
    ->  example_grid(Grid), show_result(Grid), sudoku_menu
    ;   ( read_rows(1, [], none, Grid) -> show_result(Grid), sudoku_menu ; true )
    ).

read_rows(10, Grid, _, Grid) :- !.
read_rows(Index, Rows, Message, Grid) :-
    new_screen,
    writeln('Enter 9 rows. Use 1-9 for clues and . or 0 for blanks.'),
    writeln('Spaces are optional. Enter q to return to the main menu.'),
    forall(nth1(N, Rows, Accepted),
           ( atomic_list_concat(Accepted, Digits), format('Row ~d: ~w~n', [N, Digits]) )),
    notice(Message),
    format(string(Prompt), 'Row ~d: ', [Index]),
    prompt_line(Prompt, Line),
    \+ memberchk(Line, [eof, "q"]),
    (   parse_row(Line, Row)
    ->  Next is Index + 1, append(Rows, [Row], Updated), read_rows(Next, Updated, none, Grid)
    ;   read_rows(Index, Rows, 'Use exactly 9 cells containing digits or dots.', Grid)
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
    new_screen, writeln('Puzzle'), print_grid(Grid),
    once(findnsols(2, Answer, solve_grid(Grid, Answer), Answers)),
    (   Answers = []
    ->  notice('No solution. Check the clues.')
    ;   Answers = [First|More],
        ( More == [] -> result_line('Unique solution') ; result_line('Multiple solutions. Showing one:') ),
        print_grid(First)
    ),
    continue_screen.

print_grid(Grid) :- print_grid(Grid, plain).

print_grid(Grid, Style) :-
    forall(nth1(Index, Grid, Row),
           ( ( 1 =:= Index mod 3 -> border(Style) ; true ),
             ( Style = numbered(Clues,Cursor,Last) -> format('~d   ', [Index]), nth1(Index, Clues, Givens)
             ; Givens = Row, Last = none, Cursor = none ),
             write('|'),
             forall(nth1(Col, Row, Value),
                    ( nth1(Col, Givens, Given), Pos is (Index-1)*9+Col,
                      cell_label(Value, Given, Role, Text),
                      ( sudoku_peer(Cursor, Index, Col) -> Region = shaded ; Region = plain ),
                      marked_cell(Pos, Cursor, Last, Region, Role, Text),
                      ( 0 =:= Col mod 3 -> write(' |') ; true ) )), nl )),
    border(Style).

sudoku_peer(Cursor, Row, Col) :-
    integer(Cursor),
    CursorRow is (Cursor-1)//9+1, CursorCol is (Cursor-1) mod 9+1,
    (   Row =:= CursorRow -> Col =\= CursorCol
    ;   Col =:= CursorCol -> true
    ;   (Row-1)//3 =:= (CursorRow-1)//3,
        (Col-1)//3 =:= (CursorCol-1)//3
    ).

border(Style) :-
    ( Style = numbered(_,_,_) -> write('    ') ; true ),
    writeln('+-------------------+-------------------+-------------------+').
cell_label(0, _, plain, ' .') :- !.
cell_label(N, 0, accent, Text) :- !, format(atom(Text), '+~d', [N]).
cell_label(N, _, plain, Text) :- format(atom(Text), ' ~d', [N]).
