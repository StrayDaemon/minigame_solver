# Prolog Puzzle Arcade

Have a Sudoku you want to check? Enter the clues and see the finished grid. Or play a round of Tic-Tac-Toe against the computer. Both games run on your computer and use the keyboard.

## Open the games

1. **Install the game runner.** Download and install [SWI-Prolog](https://www.swi-prolog.org/download/stable) for your computer. You only need to do this once.
2. **Download the games.** [Download the game folder as a ZIP](https://github.com/StrayDaemon/minigame_solver/archive/refs/heads/main.zip) and extract it. Open the folder that contains `main.pl`. If you already have that folder, use your existing copy.
3. **Open a terminal in that folder.** On Windows, click the address bar at the top of the folder window, type `cmd`, and press **Enter**. On macOS or Linux, open Terminal, type `cd` followed by a space, drag the extracted game folder into the window, and press **Enter**.
4. **Start the arcade.** Copy the line below into the terminal and press **Enter**. Use the same command the next time you play.

   ```sh
   swipl -q -s main.pl
   ```

The menu appears. Type a number and press **Enter** after each choice.

```text
== Main menu ==
1  Sudoku Solver
2  Tic-Tac-Toe AI
0  Quit
```

## Try Sudoku

Choose **1** for Sudoku, then **1** again for **Solve the example**. The dots are empty squares. The game shows the starting puzzle first, then the answer. Look at the third square in the top row. Its dot becomes a **4**.

![The example Sudoku before and after solving. The top row starts with 5, 3, and a blank. The completed row reads 5 3 4 6 7 8 9 1 2.](docs/images/sudoku-example.png)

### Use your own puzzle

Choose **2** from the Sudoku menu. Read your puzzle from left to right, starting at the top. Type one digit for each printed clue and a dot for each empty square. You can also use `0` for an empty square.

For example, at `Row 1:`, typing `53..7....` puts **5** and **3** in the first two squares, leaves the next two empty, and puts **7** in the fifth square. Press **Enter** and continue with the next row. To practice, paste all nine lines below at the first row prompt.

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

After row nine, **Unique solution** means exactly one answer fits. **Multiple solutions** means the game is showing one of several possible answers. If you see **No solution**, compare your entries with the original clues and choose **2** to try again.

## Play Tic-Tac-Toe

1. Choose **2** from the main menu. Type **X** to go first or **O** to let the computer start.
2. Choose an empty square by typing its number. Try playing as **X** and entering **5**. Your X takes the center, then the computer puts O in square **1**.
3. Pick any square that still shows a number. Aim for three of your marks in a row, column, or diagonal. If the board fills first, the game ends in a draw.

![One Tic-Tac-Toe turn. Before the move, the squares are numbered 1 through 9. After you choose 5, X occupies the center and the computer's O occupies the top-left corner.](docs/images/tic-tac-toe-move.png)

A finished round takes you back to the main menu. To leave either game early, type **q** and press **Enter**. At the main menu, choose **0** to close the arcade.

## If you get stuck

- **The computer can't find `swipl`.** Close and reopen the terminal after installing SWI-Prolog. Type `swipl --version`. Once it prints a version number, run the start command again.
- **The computer can't find `main.pl`.** Open the extracted folder and look for the file beside this README. Open the terminal in that folder.
- **Sudoku asks for the same row again.** Count nine cells, including every blank. Use digits or dots and leave out the grid lines.
