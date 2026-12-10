:- use_module(console).
:- use_module(sudoku).
:- use_module(tictactoe).

:- initialization(main, main).

main :-
    writeln('Prolog Puzzle Arcade'),
    main_menu.

main_menu :-
    nl, writeln('== Main menu =='),
    writeln('1  Play Sudoku'),
    writeln('2  Play Tic-Tac-Toe'),
    writeln('3  Sudoku Solver'),
    writeln('0  Quit'),
    prompt_line('Choose a number: ', Choice),
    (   memberchk(Choice, [eof, "0", "q"])
    ->  writeln('Goodbye!')
    ;   (   Choice == "1" -> play_sudoku
        ;   Choice == "2" -> play_tictactoe
        ;   Choice == "3" -> sudoku_menu
        ;   writeln('Enter 1, 2, 3, or 0.')
        ),
        main_menu
    ).
