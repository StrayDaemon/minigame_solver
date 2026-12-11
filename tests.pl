:- use_module(library(plunit)).
:- use_module(console).
:- use_module(sudoku).
:- use_module(tictactoe).

:- begin_tests(board_cursor).

test(stops_at_edges, [forall(member(Size, [3,9]))]) :-
    Bottom is Size*Size,
    console:cursor_step(up, Size, 1, 1),
    console:cursor_step(left, Size, 1, 1),
    console:cursor_step(right, Size, Size, Size),
    console:cursor_step(down, Size, Bottom, Bottom).

test(moves_one_row_or_column, [forall(member(Size, [3,9]))]) :-
    Below is Size+2,
    console:cursor_step(right, Size, 1, 2),
    console:cursor_step(down, Size, 2, Below),
    console:cursor_step(up, Size, Below, 2),
    console:cursor_step(left, Size, 2, 1).

test(cursor_and_last_move_remain_distinct) :-
    with_output_to(string(">[X]<"), marked_cell(5, 5, 5, accent, 'X')),
    with_output_to(string(" [X] "), marked_cell(5, 6, 5, accent, 'X')),
    with_output_to(string("> 6 <"), marked_cell(6, 6, 5, plain, 6)).

:- end_tests(board_cursor).

:- begin_tests(sudoku).

test(center_peers, true(Cells == [5,14,23,31,32,33,37,38,39,40,42,43,44,45,49,50,51,59,68,77])) :-
    findall(Pos, (between(1,9,R), between(1,9,C), sudoku:sudoku_peer(41,R,C), Pos is (R-1)*9+C), Cells).

test(corner_peers, true(Cells == [2,3,4,5,6,7,8,9,10,11,12,19,20,21,28,37,46,55,64,73])) :-
    findall(Pos, (between(1,9,R), between(1,9,C), sudoku:sudoku_peer(1,R,C), Pos is (R-1)*9+C), Cells).

test(no_peers_without_cursor, [fail]) :- sudoku:sudoku_peer(none, 1, 1).

test(last_move_inside_shading) :-
    with_output_to(string("\u2591[+4]\u2591"), marked_cell(3, 4, 3, shaded, accent, '+4')),
    with_output_to(string(">[+4]<"), marked_cell(3, 3, 3, shaded, accent, '+4')).

test(example_has_one_solution) :-
    example_grid(Puzzle),
    findall(Grid, solve_grid(Puzzle, Grid), [Solution]),
    Solution = [[5,3,4,6,7,8,9,1,2]|_],
    last(Solution, [3,4,5,2,8,6,1,7,9]).

test(box_conflict, [fail]) :-
    example_grid([First,[6,_|Tail]|Rows]),
    solve_grid([First,[6,5|Tail]|Rows], _).

test(ambiguous) :-
    length(Blank, 9), maplist(=(0), Blank),
    length(Puzzle, 9), maplist(=(Blank), Puzzle),
    once(findnsols(2, Grid, solve_grid(Puzzle, Grid), [A,B])),
    A \== B.

test(mixed_blanks_and_spaces) :-
    parse_row("5 3 . . 7 0 0 0 0", [5,3,0,0,7,0,0,0,0]).
test(short_row, [fail]) :- parse_row(".3.", _).
test(invalid_character, [fail]) :- parse_row("1234x6789", _).

test(player_can_fill_then_erase) :-
    sudoku:warmup_grid(Start),
    sudoku:apply_move(Start, Start, 1, 3, 4, moved(Next)),
    Next = [[5,3,4|_]|_],
    sudoku:apply_move(Start, Next, 1, 3, 0, moved(Start)).

test(clue_is_locked) :-
    sudoku:warmup_grid(Start),
    sudoku:apply_move(Start, Start, 1, 1, 0, error(_)).

test(rejects_wrong_digit) :-
    sudoku:warmup_grid(Start),
    sudoku:apply_move(Start, Start, 1, 3, 5, error(_)).

test(accepts_alternative_solution_for_custom_grid) :-
    sudoku:warmup_grid(Start),
    once(solve_grid(Start, Solution)),
    maplist(maplist(remove_one_two), Solution, Puzzle),
    sudoku:apply_move(Puzzle, Puzzle, 1, 8, 2, moved(_)),
    sudoku:apply_move(Puzzle, Puzzle, 1, 8, 1, moved(_)).

remove_one_two(N, Blank) :- ( memberchk(N, [1,2]) -> Blank = 0 ; Blank = N ).

:- end_tests(sudoku).

:- begin_tests(tictactoe).

test(takes_win) :-
    best_move([x,x,empty,o,o,empty,empty,empty,empty], x, Move), Move == 3.
test(blocks_loss) :-
    best_move([x,x,empty,empty,o,empty,empty,empty,empty], o, Move), Move == 3.
test(stops_after_win, [fail]) :-
    best_move([x,o,empty,x,o,empty,x,empty,empty], o, _).

% Follow the AI's chosen move and branch over every legal human reply.
test(ai_cannot_lose, [forall(member(AI, [x,o]))]) :-
    length(Board, 9), maplist(=(empty), Board),
    safe_game(Board, x, AI).

safe_game(Board, Turn, AI) :-
    (   winner(Board, Winner) -> Winner == AI
    ;   \+ memberchk(empty, Board) -> true
    ;   tictactoe:other(Turn, NextTurn),
        (   Turn == AI
        ->  best_move(Board, Turn, Position),
            tictactoe:move(Board, Turn, Position, Next),
            safe_game(Next, NextTurn, AI)
        ;   forall(tictactoe:move(Board, Turn, _, Next), safe_game(Next, NextTurn, AI))
        )
    ).

:- end_tests(tictactoe).
