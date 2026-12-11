:- module(console, [prompt_line/2, new_screen/0, menu_choice/3, notice/1, continue_screen/0,
                    ink/2, result_line/1, interactive_screen/0, pick_cell/6, marked_cell/5,
                    marked_cell/6]).

:- meta_predicate with_keys(+, 1), pick_cell(+, +, +, 1, -, -).

:- use_module(library(readutil)).
:- use_module(library(ansi_term), [ansi_format/3]).
:- if(current_prolog_flag(windows, true)).
:- use_module(library(process)).
:- endif.

interactive_screen :-
    stream_property(user_input, tty(true)),
    stream_property(user_output, tty(true)).

new_screen :-
    ( interactive_screen -> flush_output, clear_terminal ; true ).

:- if(current_prolog_flag(windows, true)).
clear_terminal :-
    getenv('ComSpec', Cmd),
    process_create(Cmd, ['/d', '/c', cls], []).
:- else.
clear_terminal :-
    format('\e[H\e[2J').
:- endif.

continue_screen :-
    ( interactive_screen -> prompt_line('Press Enter to continue. ', _) ; true ).

% ansi_format also falls back to plain text when output is redirected.
ink(Role, Text) :-
    palette(Role, Color),
    paint([bold, fg(Color)], Text).

paint(Attributes, Text) :-
    ( getenv('NO_COLOR', Value), Value \== ''
    -> write(Text)
    ;  ansi_format(Attributes, '~w', [Text])
    ).

palette(accent, cyan).
palette(computer, yellow).
palette(warning, red).
palette(result, green).
palette(latest, magenta).
palette(shade, black).

notice(none) :- !.
notice(ai(Message)) :- !, ink(computer, Message), nl.
notice(Message) :- ink(warning, '[!] '), writeln(Message).

result_line(Message) :- ink(result, '[OK] '), writeln(Message).

menu_choice(Title, Options, Choice) :-
    (   interactive_screen -> interactive_menu(Title, Options, Choice)
    ;   line_menu(Title, Options, none, Choice)
    ).

line_menu(Title, Options, Message, Choice) :-
    new_screen,
    ink(accent, Title), nl,
    forall(member(Key-Label, Options), ( ink(accent, Key), format('  ~w~n', [Label]) )),
    notice(Message),
    prompt_line('Choose an option: ', Input),
    (   memberchk(Input, [eof, "q"]) -> Choice = "0"
    ;   memberchk(Input-_, Options) -> Choice = Input
    ;   line_menu(Title, Options, 'Choose one of the keys shown.', Choice)
    ).

interactive_menu(Title, Options, Choice) :-
    with_keys(select, menu_keys(Title, Options, Choice)).

menu_keys(Title, Options, Choice, Keys) :- arrow_menu(Title, Options, Keys, 0, Choice).

:- if(current_prolog_flag(windows, true)).
% Windows console arrow keys are key events, which get_single_char/1 skips.
% Stop reading at each commit so the next screen receives its own keystrokes.
with_keys(Commit, Goal) :-
    ( Commit == digit -> Stop = "$key -match '^[0-9]$'" ; Stop = "$key -eq 'Enter'" ),
    format(string(Script), "$ErrorActionPreference = 'Stop'
              do {
                  $event = [Console]::ReadKey($true)
                  $key = $event.Key.ToString()
                  if ($event.KeyChar -match '^[0-9]$') { $key = $event.KeyChar.ToString() }
                  [Console]::WriteLine($key)
              } until ($key -eq 'Q' -or (~s))", [Stop]),
    setup_call_cleanup(
        process_create(path(powershell), ['-NoLogo','-NoProfile','-Command',Script],
                       [stdout(pipe(Keys))]),
        call(Goal, Keys),
        close(Keys)).

read_key(Keys, Key) :-
    read_line_to_string(Keys, Name),
    ( Name == "UpArrow" -> Key = up
    ; Name == "DownArrow" -> Key = down
    ; Name == "LeftArrow" -> Key = left
    ; Name == "RightArrow" -> Key = right
    ; string(Name), string_codes(Name, [C]), between(48,57,C) -> N is C-48, Key = digit(N)
    ; Name == "Enter" -> Key = select
    ; memberchk(Name, ["Q",end_of_file]) -> Key = quit
    ; Key = ignored ).
:- else.
with_keys(_, Goal) :- with_tty_raw(call(Goal, user_input)).

read_key(Stream, Key) :-
    get_code(Stream, Code),
    ( Code =:= 27 -> escape_key(Stream, Key)
    ; memberchk(Code, [10,13]) -> Key = select
    ; between(48,57,Code) -> N is Code-48, Key = digit(N)
    ; memberchk(Code, [-1,4,81,113]) -> Key = quit
    ; Key = ignored ).

escape_key(Stream, Key) :-
    (   wait_for_input([Stream], [Stream], 0.1), get_code(Stream, Prefix),
        memberchk(Prefix, [91,79]), wait_for_input([Stream], [Stream], 0.1),
        get_code(Stream, Direction), memberchk(Direction-Key, [65-up,66-down,67-right,68-left])
    ->  true
    ;   Key = ignored ).
:- endif.

arrow_menu(Title, Options, Keys, Index, Choice) :-
    new_screen, ink(accent, Title), nl, nl,
    forall(nth0(I, Options, _-Label),
           ( I == Index -> format(atom(Row), '  >  ~w~t~36|', [Label]), paint([bg(cyan),fg(black)], Row), nl
           ; format('     ~w~n', [Label]) )),
    nl, writeln('Up / Down to move    Enter to select    Q to leave'), flush_output,
    repeat, read_key(Keys, Key), memberchk(Key, [select,quit,up,down]), !,
    (   Key == select -> nth0(Index, Options, Choice-_)
    ;   Key == quit -> Choice = "0"
    ;   length(Options, Count),
        ( Key == up -> Delta = -1 ; Delta = 1 ),
        Next is (Index + Delta) mod Count,
        arrow_menu(Title, Options, Keys, Next, Choice)
    ).

pick_cell(Size, Commit, Start, Draw, Position, Action) :-
    with_keys(Commit, cell_keys(Size, Commit, Start, Draw, Position, Action)).

cell_keys(Size, Commit, Current, Draw, Position, Action, Keys) :-
    call(Draw, Current), flush_output,
    repeat,
        read_key(Keys, Key),
        ( cursor_step(Key, Size, Current, Next) -> Next =\= Current, Event = move(Next)
        ; board_action(Key, Commit), Event = Key ),
    !,
    ( Event = move(Dest) -> cell_keys(Size, Commit, Dest, Draw, Position, Action, Keys)
    ; Position = Current, Action = Event ).

board_action(quit, _).
board_action(select, select).
board_action(digit(_), digit).

cursor_step(Direction, Size, Current, Next) :-
    Row is (Current-1) // Size, Col is (Current-1) mod Size,
    direction(Direction, DR, DC),
    Next is min(Size-1,max(0,Row+DR))*Size + min(Size-1,max(0,Col+DC)) + 1.

direction(up, -1, 0).
direction(down, 1, 0).
direction(left, 0, -1).
direction(right, 0, 1).

marked_cell(Position, Cursor, Last, Role, Text) :-
    marked_cell(Position, Cursor, Last, plain, Role, Text).

marked_cell(Position, Cursor, Last, Style, Role, Text) :-
    ( Position == Cursor -> Bg = [bg(blue)], Edge = accent, Left = '>', Right = '<', Pad = ' '
    ; Style == shaded -> Bg = [], Edge = shade, Left = '\u2591', Right = Left, Pad = Left
    ; Bg = [], Edge = plain, Left = ' ', Right = ' ', Pad = ' ' ),
    ( Position == Last -> Open = '[', Close = ']', Inner = latest
    ; Open = Pad, Close = Pad, Inner = Edge ),
    cell_text(Bg, Edge, Left), cell_text(Bg, Inner, Open),
    cell_text(Bg, Role, Text),
    cell_text(Bg, Inner, Close), cell_text(Bg, Edge, Right).

cell_text([], plain, Text) :- !, write(Text).
cell_text([], _, ' ') :- !, write(' ').
cell_text(Bg, Role, Text) :-
    ( Role == plain -> Color = white ; palette(Role, Color) ),
    paint([bold,fg(Color)|Bg], Text).

% Return a trimmed, lowercase string, or the atom eof when input closes.
prompt_line(Prompt, Reply) :-
    write(Prompt),
    flush_output,
    read_line_to_string(user_input, Raw),
    (   Raw == end_of_file
    ->  Reply = eof
    ;   normalize_space(string(Trimmed), Raw),
        string_lower(Trimmed, Reply)
    ).
