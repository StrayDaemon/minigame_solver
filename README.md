# Prolog Puzzle Arcade

Fill a Sudoku grid one square at a time or play Tic-Tac-Toe against the computer. Both games use the keyboard. A separate Sudoku solver can check a puzzle for you.

![From double-click to first move: open Play Games.bat, choose 2 for Tic-Tac-Toe, pick X, and enter 5. Your cyan X takes the center and the computer’s yellow O takes the top-left square.](docs/images/first-move.gif)

**Try the move shown above.** Double-click `Play Games.bat`, then enter **2**, **X**, and **5**, pressing **Enter** after each. The board’s key shows which mark belongs to you.

## Start on Windows

1. **Install [SWI-Prolog for Windows](https://www.swi-prolog.org/download/stable)** once. The default installation folder works with the launcher.
2. **[Download the games as a ZIP](https://github.com/StrayDaemon/minigame_solver/archive/refs/heads/main.zip)**. Right-click the downloaded ZIP, choose **Extract All**, then **Extract**.
3. Open the extracted `minigame_solver-main` folder and **double-click `Play Games.bat`**. If Windows hides file extensions, it appears as **Play Games**. A window opens with the game menu.

Next time, just double-click the same launcher. Type a menu number and press **Enter**. Each menu or move replaces the previous screen. After a game or solver result, press **Enter** to return to the menu.

<details>
<summary>Start on macOS or Linux</summary>

Install [SWI-Prolog](https://www.swi-prolog.org/download/stable) and extract the game ZIP. Open Terminal, type `cd` followed by a space, drag the folder containing `main.pl` into the window, and press **Enter**. Then run:

```sh
swipl -q -s main.pl
```

</details>

## What the colors and symbols mean

| Indicator | How to read it |
| --- | --- |
| Cyan mark or `+digit` | Your Tic-Tac-Toe mark or a Sudoku number you entered. For example, `+4` is your 4 and a plain `4` is a starting clue. |
| Yellow mark | The computer’s Tic-Tac-Toe mark. If you play O, the computer’s X is yellow. |
| `.` or a numbered square | A dot is an empty Sudoku cell. In Tic-Tac-Toe, a number is an open square you can choose. |
| Red `[!]` | Read the message and try a different entry. |
| Green `[OK]` | The round or solver run has finished. The text beside it gives the result. |

## Switch menus and make a move

Try the sequence in the demo. Choose **3** to open Sudoku Solver, then **0** to return to the main menu. Choose **2** for Tic-Tac-Toe, pick **X**, and type **5** to take the center. After you press **Enter**, the board refreshes with your X in the center and the computer’s O in the top-left square.

![Windows console switching from the main menu to Sudoku Solver and back. The player opens Tic-Tac-Toe and enters 5. One updated board appears with the message “AI chooses 1.”](docs/images/switch-menus.gif)

## Play your first Sudoku

Choose **1 → Play Sudoku**, then **1 → Warm-up**. Just three squares are empty. Each row, column, and 3×3 box needs the digits 1 through 9 exactly once.

Look at row **1**. It is missing a **4**, and the dot is in column **3**. Type `1 3 4` and press **Enter**. The first number picks the row, the second picks the column, and the last fills the square.

| Your next move | What happens |
| --- | --- |
| `5 5 5` | You fill the center square with a 5. |
| `9 9 9` | You fill the bottom-right square. **You solved the Sudoku!** |

![A complete Sudoku warm-up. The player enters 1 3 4, then 5 5 5, then 9 9 9 to fill the three empty squares.](docs/images/play-sudoku.gif)

For a full game, choose **2 → Classic puzzle** in the Play Sudoku menu. To erase a move, enter its row and column followed by `0`. For example, `1 3 0` clears your entry in row 1, column 3. Starting clues stay in place. If a digit makes the puzzle impossible to finish, the game lets you try again.

## Play Tic-Tac-Toe

Choose **2 → Play Tic-Tac-Toe** at the main menu. Pick **X** to go first or **O** to go second. Type the number of any empty square and press **Enter**. The computer plays its reply, then it's your turn again. Get three marks across, down, or diagonally to win.

**Try this round as X.** Enter `5` to take the center. The computer takes the top-left corner. On your next turns, enter `3`, `4`, `9`, and `8`, one per turn. Your `4` blocks the computer's left column, and the last move earns a draw.

![A complete Tic-Tac-Toe round. X plays 5, 3, 4, 9, and 8. O replies with 1, 7, 6, and 2. The board fills and the game announces a draw.](docs/images/play-tic-tac-toe.gif)

## Bring your own Sudoku

To **play** a puzzle from paper, choose **1 → Play Sudoku**, then **3 → Play your own puzzle**. To **see its answer**, choose **3 → Sudoku Solver** from the main menu, then **2 → Enter a puzzle**.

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

- **To leave a game**, type `q` and press **Enter**. This returns you to the main menu and ends the current round. Choose **0** at the main menu to close the arcade.
- **If the launcher asks for SWI-Prolog**, install it in the default folder, then double-click the launcher again. For a custom installation, make sure the folder containing `swipl.exe` is on your Windows PATH.
- **If the launcher can't find the game**, extract the whole ZIP and open the launcher beside `main.pl`. Keep the files in the same folder.
