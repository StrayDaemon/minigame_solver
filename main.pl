:- use_module(console).
:- use_module(sudoku).
:- use_module(tictactoe).

:- initialization(main, main).

main :-
    writeln('Prolog Puzzle Arcade'),
    main_menu.

main_menu :-
    nl, writeln('== Main menu =='),
    writeln('1  Sudoku Solver'),
    writeln('2  Tic-Tac-Toe AI'),
    writeln('0  Quit'),
    prompt_line('Choose a number: ', Choice),
    (   memberchk(Choice, [eof, "0", "q"])
    ->  writeln('Goodbye!')
    ;   (   Choice == "1" -> sudoku_menu
        ;   Choice == "2" -> play_tictactoe
        ;   writeln('Enter 1, 2, or 0.')
        ),
        main_menu
    ).
