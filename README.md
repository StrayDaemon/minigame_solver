# Prolog Puzzle Arcade

Fill a Sudoku grid one square at a time or play Tic-Tac-Toe against the computer. Both games use the keyboard. A separate Sudoku solver can check a puzzle for you.

## Project manual

📖 [Read the PDF manual in your browser](docs/prolog-puzzle-arcade.pdf) · 📝 [Download the Word manual (.docx)](https://github.com/StrayDaemon/minigame_solver/raw/refs/heads/main/docs/prolog-puzzle-arcade.docx) · [🎥 Watch the demo][demo-video]

<!-- When the unlisted YouTube video is ready, replace the destination on the next line with its URL. -->
[demo-video]: #switch-menus-and-make-a-move

![From double-click to first move: open Play Games.bat, press Down and Enter for Tic-Tac-Toe, select X, move the blue cursor to the center, and press Enter. Magenta brackets surround the computer’s O in the top-left square.](docs/images/first-move.gif)

**Try the move shown above.** Double-click `Play Games.bat`, press **↓** once to highlight **Play Tic-Tac-Toe**, then press **Enter**. Press **Enter** again to play as X. Press **→**, **↓**, then **Enter** to take the center. Your cursor stays on your X. The computer replies in the top-left square, marked `[O]`.

## Start on Windows

1. **Install [SWI-Prolog for Windows](https://www.swi-prolog.org/download/stable)** once. The default installation folder works with the launcher.
2. **[Download the games as a ZIP](https://github.com/StrayDaemon/minigame_solver/archive/refs/heads/main.zip)**. Right-click the downloaded ZIP, choose **Extract All**, then **Extract**.
3. Open the extracted `minigame_solver-main` folder and **double-click `Play Games.bat`**. If Windows hides file extensions, it appears as **Play Games**. A window opens with the game menu.

Next time, just double-click the same launcher. Use **↑** and **↓** to move the **>** pointer. Press **Enter** to open the highlighted option. The selection wraps at either end of the list. Each menu or move replaces the previous screen. After a game or solver result, press **Enter** to return to the menu.

<details>
<summary>Start on macOS or Linux</summary>

Install [SWI-Prolog](https://www.swi-prolog.org/download/stable) and extract the game ZIP. Open Terminal, type `cd` followed by a space, drag the project folder containing `README.md` into the window, and press **Enter**. Then run:

```sh
swipl -q -s src/main.pl
```

</details>

## What the colors and symbols mean

| Indicator | How to read it |
| --- | --- |
| Highlighted row with `>` | The current menu choice. Press **Enter** to open it. |
| Blue square with cyan `> <` | Your board cursor. Move one square with **↑ ↓ ← →**. It stops at the edges. When you select the last move, both indicators appear together, as in `>[X]<`. |
| Magenta brackets `[ ]` on a square | The most recent move. In Sudoku, `[+4]` is a newly placed 4 and `[ .]` is a newly erased square. In Tic-Tac-Toe, `[X]` or `[O]` marks the last move by either side. |
| Cyan mark or `+digit` | Your Tic-Tac-Toe mark or a Sudoku number you entered. For example, `+4` is your 4 and a plain `4` is a starting clue. |
| Yellow mark | The computer’s Tic-Tac-Toe mark. If you play O, the computer’s X is yellow. |
| `.` or a numbered square | A dot is an empty Sudoku cell. In Tic-Tac-Toe, a number is an open square you can choose. |
| Red `[!]` | Read the message and try a different entry. |
| Green `[OK]` | The round or solver run has finished. The text beside it gives the result. |

## Switch menus and make a move

Press **↓** twice to highlight **Sudoku Solver**, then **Enter** to open it. Press **↑** once to wrap to **Main menu**, then **Enter** to return. The demo then selects **Play Tic-Tac-Toe**, moves the cursor to the center, and presses **Enter**. The cursor stays on X while magenta brackets mark the computer’s reply.

![The pointer moves down to Sudoku Solver and wraps up to Main menu. After the player moves the board cursor to square 5 and presses Enter, the refreshed board shows [O] in square 1.](docs/images/switch-menus.gif)

## Play your first Sudoku

Select **Play Sudoku**, then **Warm-up**. Both are the first choice, so you can press **Enter** twice from the main menu. Just three squares are empty. Each row, column, and 3×3 box needs the digits 1 through 9 exactly once.

The cursor starts on the first blank, in **row 1, column 3**. The row is missing a **4**. Press **4** to fill that square immediately. You’ll see `>[+4]<` because the cursor and last move are on the same square. Move left once and the brackets stay around the 4.

| Your next move | What happens |
| --- | --- |
| Move to row 5, column 5 and press **5** | The center square fills and the brackets move to your 5. |
| Move to row 9, column 9 and press **9** | You fill the bottom-right square. **You solved the Sudoku!** |

![The blue cursor fills the first blank, moves away from the bracketed 4, then fills the center and bottom-right squares to solve the warm-up.](docs/images/play-sudoku.gif)

For a full game, choose **Classic puzzle** in the Play Sudoku menu. To erase your entry, move the cursor back to it and press **0**. Starting clues stay in place. If a digit makes the puzzle impossible to finish, the game lets you try again.

## Play Tic-Tac-Toe

Select **Play Tic-Tac-Toe** at the main menu. Highlight **Play as X** to go first or **Play as O** to go second, then press **Enter**. Use the four arrow keys to highlight an empty square and press **Enter** to place your mark. The computer plays its reply, then it's your turn again. Get three marks across, down, or diagonally to win.

**Try this round as X.** From the top-left square, press **→**, **↓**, then **Enter** to take the center. The computer takes the top-left corner. On your next turns, move the cursor to squares **3**, **4**, **9**, and **8**, pressing **Enter** on each. Your `4` blocks the computer's left column, and the last move earns a draw.

![A complete Tic-Tac-Toe round. The player moves the blue cursor and presses Enter to place X in squares 5, 3, 4, 9, and 8. O replies with 1, 7, 6, and 2. The brackets follow the latest mark and finish on X in square 8 for a draw.](docs/images/play-tic-tac-toe.gif)

## Bring your own Sudoku

To **play** a puzzle from paper, choose **Play Sudoku**, then **Play your own puzzle**. To **see its answer**, choose **Sudoku Solver** from the main menu, then **Enter a puzzle**.

Enter the clues one row at a time, left to right. Use a dot or `0` for each blank. For example, `53..7....` means the row starts with 5 and 3, skips two squares, then has a 7. You can paste these nine lines at the first row prompt to try the classic puzzle:

```text
53..7....
6..195...
.98....6.
8...6...3
4..8.3..1
7...2...6
.6....28.
...419..5
....8..79
```

The solver reports whether there is one answer, several, or none. If no answer fits, check the clues you entered.

## Leaving a game or fixing a startup problem

- **To leave a board**, press **Q**. This returns you to the main menu and ends the current round. At a menu, **Q** leaves immediately. Select **Quit** at the main menu to close the arcade.
- **If the launcher asks for SWI-Prolog**, install it in the default folder, then double-click the launcher again. For a custom installation, make sure the folder containing `swipl.exe` is on your Windows PATH.
- **If the launcher can't find the game**, extract the whole ZIP and open the launcher beside the `src` folder.

## Project layout

- `Play Games.bat` opens the arcade on Windows.
- `src/` contains the Prolog entry point, game logic, and console controls.
- `tests/` contains the automated game and control checks.
- `docs/` contains the PDF and Word versions of the manual and the README images.

To run the checks from the project folder:

```sh
swipl -q -s tests/tests.pl -g run_tests -t halt
```
