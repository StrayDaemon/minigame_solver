# Prolog Puzzle Arcade on camera

**Suggested video title** — Prolog Puzzle Arcade | Play Sudoku, Solve a Puzzle, and Challenge the AI

**Target length** — 2 minutes 15 seconds. Start with SWI-Prolog installed and the extracted game folder open. Size the console so all nine Sudoku rows and the result message fit in the recording. Read the quoted lines aloud. The key sequences are cues for the person playing.

### 0:00–0:12 · Open the arcade

**On screen** — Start on `Play Games.bat` in the extracted folder. Double-click it. Hold on the main menu long enough to read the three choices.

> “This is Prolog Puzzle Arcade. I’ll play both games and show how the solver works. First up is a Sudoku I can finish in three moves.”

### 0:12–0:44 · Fill the Sudoku warm-up

**On screen** — Press **Enter** twice to open **Play Sudoku → Warm-up**. Pause on the top row before placing the first digit. Follow the moves below, leaving a beat after the cursor moves away from the 4 so viewers can see its brackets.

| Start | Press | What viewers see |
| --- | --- | --- |
| Row 1, column 3 | **4** | The first blank becomes `>[+4]<`. |
| On the 4 | **↓** | The blue cursor moves down. The magenta brackets stay on the 4. |
| Row 2, column 3 | **↓ ×3**, **→ ×2**, **5** | A 5 fills the center square. |
| Row 5, column 5 | **↓ ×4**, **→ ×4**, **9** | The bottom-right square fills and **You solved the Sudoku!** appears. |

> “Look across the top row. The only missing digit is four, so I press four. When I move down, the blue cursor follows me. The pink brackets stay on the four so I can see my last move. The middle row needs a five, and the bottom row needs a nine. That finishes the warm-up.”

### 0:44–1:06 · Let Prolog solve a puzzle

**On screen** — Press **Enter** to return to the main menu, then **↓ ↓ Enter** for **Sudoku Solver**. Press **Enter** on **Solve the example**. Show the original top row, then the completed row beneath **Unique solution**. Pause on `5 3 4` at the start of the answer. Press **Enter** for the solver menu, then **Q** for the main menu.

> “Now I’ll give Prolog a puzzle with more blanks. Each row, column, and three-by-three box has to contain the digits one through nine. The solver uses those rules to narrow down the choices. Here’s the completed grid. ‘Unique solution’ means exactly one answer fits the clues.”

### 1:06–1:33 · Take the center and spot the threat

**On screen** — From the main menu, press **↓ Enter** for **Play Tic-Tac-Toe**, then **Enter** to play as X. Each set of arrows below starts where your blue cursor ended the previous turn.

| Your turn | Press | Computer’s reply |
| --- | --- | --- |
| Take square 5 | **→ ↓ Enter** | O takes 1, the top-left corner. |
| Take square 3 | **↑ → Enter** | O takes 7, the bottom-left corner. |

> “I’m X. I’ll take the center, and the computer answers in the corner. It uses minimax to look ahead at what each of us could do. Watch what happens when I take the top right. O now has both ends of the left column. Which square do I have to play?”

### 1:33–2:03 · Block the computer and finish the round

**On screen** — Hold the board for two seconds so viewers can spot square 4. Play these moves. Pause after the first reply to show the blocked middle row.

| Your turn | Press | Result |
| --- | --- | --- |
| From 3, take square 4 | **↓ ← ← Enter** | X blocks O’s column. O takes 6 to block X’s row. |
| From 4, take square 9 | **↓ → → Enter** | O takes 2. |
| From 9, take square 8 | **← Enter** | The board fills and **Draw.** appears. |

> “Four. That blocks O, and now my two Xs across the middle threaten a win of their own. The computer spots it and takes six. I take nine, it takes two, and eight is the last open square. A full board with no line of three is a draw.”

### 2:03–2:15 · Show viewers where to play

**On screen** — Hold on **Draw.**, then cut to the GitHub README. End with **Download the games as a ZIP** visible under **Start on Windows**.

> “You can try that same round or bring your own Sudoku. The project link is in the description. Download the ZIP, extract it, and double-click Play Games to start.”

## After recording

1. Put the [project README](https://github.com/StrayDaemon/minigame_solver#readme) in the YouTube description so viewers can follow the closing line.
2. Upload the recording to YouTube, select **Unlisted** under **Visibility**, and copy its share URL. Anyone who opens the public README will be able to follow and share that link. [YouTube visibility guide](https://support.google.com/youtube/answer/157177?hl=en)
3. Near the top of `README.md`, replace the entire `VIDEO_DEMO` comment with the line below. Substitute the copied URL for `YOUR_YOUTUBE_SHARE_URL`, save, and click the rendered link to check playback.

   ```markdown
   [Watch the narrated game demo on YouTube](YOUR_YOUTUBE_SHARE_URL)
   ```
