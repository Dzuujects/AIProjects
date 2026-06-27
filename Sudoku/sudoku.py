import time
import tkinter as tk
from tkinter import filedialog, messagebox
from datetime import timedelta

# Define grid size
smallBox = 3
puzzleSize = smallBox * smallBox
square = range(puzzleSize*puzzleSize)
Square = int
Digit = str
digitSet = set('123456789')

def roundDown (i:int, j:int) -> int:
    return j*(i//j)

# To find all the rows, columns, and box that the square belongs to (units) and return the index
def unitsFind (s: Square) -> list[list[Square]]:
    row = roundDown (s, puzzleSize)
    col = (s % puzzleSize)
    box = roundDown(s, puzzleSize*smallBox) + roundDown(col, smallBox)

    rowIndices = []
    for position in range(9):  # 9 squares in each row
        rowIndices.append(row + position)

    colIndices = []
    for position in range(9):  # 9 squares in each column
        colIndices.append(col + position * 9)

    boxIndices = []
    for boxR in range(box, box+ puzzleSize*smallBox, puzzleSize):
        for boxC in range(smallBox):
            boxIndices.append(boxR + boxC)

    return [rowIndices, colIndices, boxIndices]

units = []
for s in square:
    units.append(unitsFind(s))

# Finds all the squares that are in the same units as the square s and removing s itself
sharedSquares = [set().union(*unitsFind(s)) - {s} for s in square]
# All possible units (rows/columns/boxes) in the full sudoku grid
allUnits = set(tuple(u) for s in square for u in units[s])

empty = '_'

## Taking gridstring from the filereader and converting to list of values for squares
## If character is '0' then replace with empty character
def grid(gridstring: str) -> list[str]:
    gridstring = gridstring.replace('0', empty)
    gridlist = []
    for c in gridstring:
        if c in digitSet or c == empty:
            gridlist.append(c)

    if len(gridlist) != 81:
        raise ValueError(f'Grid must have 81 squares, there are currently {len(gridlist)} squares')
    return gridlist


#Variables for output data
steps = 0
recursions = 0
backtracks = 0
Failure = None

# Select an empty square, try each possible digit in the set using recursion.
# When all squares are filled then return final grid
# When all possible allocations have been tried in the square, return Failure.
def searchValidation(grid: grid) -> grid:
    global steps, backtracks, recursions
    steps += 1

    if nextSquare(grid) is None:
        return grid
    elif grid is Failure:
        return Failure
    else:
        return continueSearch(grid)

def continueSearch(grid: grid) -> grid:
    global steps, backtracks, recursions
    currentSquare = nextSquare(grid)
    for d in possibleValues(grid, currentSquare):
        recursions += 1
        newGrid = assignValue(grid[:], currentSquare, d)
        result = searchValidation(newGrid)
        if result is not Failure:
            return result
        backtracks += 1
        steps += 1
    return Failure

# Find the next empty square. Return None if no more empty square.
def nextSquare(grid: grid) -> Square:
    for squareIndex in square:
        if grid[squareIndex] not in digitSet:
            return squareIndex
    return None

#finds the shared squares of current square and returns values that can be assigned
def possibleValues(grid: grid, s: Square) -> set[Digit]:
    return digitSet - set(grid[i] for i in sharedSquares[s])

# assign a value to a square and return the new grid.
# and call GUI to show steps
def assignValue(grid, s, d):
    grid[s] = d
    if current_app is not None:
        current_app.showSteps(grid)
    return grid

# Main function to solve the Sudoku puzzle and display results for terminal
def solve(gridstring):
    start_ns = time.perf_counter_ns()
    print("    ")
    "Parse gridstring and search for a solution."
    solution = searchValidation(grid(gridstring))
    end_ns = time.perf_counter_ns()
    elapsed_ns = (end_ns - start_ns)
    elapsed_us = elapsed_ns / 1_000
    elamsed_ms = elapsed_us / 1_000
    print(f"Elapsed: {elapsed_us:.3f} µs  ({elapsed_ns} ns) ({elamsed_ms:.3f} ms)")
    print("timedelta:", timedelta(microseconds=elapsed_ns // 1_000))
    print("Steps taken:", steps)
    print("Backtracks:", backtracks)
    print("Recursions:", recursions)
    return solution, elapsed_ns

# GUI Implementation using Tkinter
class SudokuGUI:
    def __init__(self, root):
        self.root = root
        self.root.title("Sudoku Solver (File Input Only)")
        self.text_display = tk.Text(root, width=30, height=15, font=("Consolas", 16), padx=10, pady=10)
        self.text_display.tag_configure("center", justify="center")
        self.text_display.grid(row=0, column=0, padx=10, pady=10)
        self.text_display.config(state="disabled")

        # Button to load
        tk.Button(
            root,
            text="Load Puzzle",
            command=self.loadFile,
            bg="#FFC107", fg="black", font=("Arial", 12)
        ).grid(row=1, column=0, pady=5, sticky="ew")

        # Button to solve the puzzle
        tk.Button(
            root,
            text="Solve Puzzle",
            command=self.solveGUI,
            bg="#2196F3", fg="white", font=("Arial", 12)
        ).grid(row=2, column=0, pady=5, sticky="ew")

        self.stats_label = tk.Label(root, text="", font=("Arial", 10))
        self.stats_label.grid(row=4, column=0, pady=(0,10))

        # Slider to adjust delay between steps
        self.delay_var = tk.DoubleVar(value=0.00)  # default 0.00s so that it shows the fastest solution
        delay_frame = tk.Frame(root)
        delay_frame.grid(row=3, column=0, pady=(5, 0), sticky="ew")

        tk.Label(delay_frame, text="Solve Delay (seconds):", font=("Arial", 10)).pack(side="left", padx=(5, 5))
        tk.Scale(
            delay_frame,
            variable=self.delay_var,
            from_=0.0,
            to=0.2,
            resolution=0.01,
            orient="horizontal",
            length=180
        ).pack(side="left")
        self.gridstring = None

    #check if the loaded grid has conflicting values
    def validGrid(self) -> bool:
        for i in range(9):
            rowDigits = set()
            colDigits = set()
            for j in range(9):
                # Check rows
                rowIndex = i * 9 + j
                if self.gridstring[rowIndex] in digitSet:
                    if self.gridstring[rowIndex] in rowDigits:
                        return False
                    rowDigits.add(self.gridstring[rowIndex])

                # Check columns
                colIndex = j * 9 + i
                if self.gridstring[colIndex] in digitSet:
                    if self.gridstring[colIndex] in colDigits:
                        return False
                    colDigits.add(self.gridstring[colIndex])

        # Check boxes
        for boxNum in range(9):
            boxDigits = set()
            boxRow = (boxNum // 3) * 3
            boxCol = (boxNum % 3) * 3
            for r in range(3):
                for c in range(3):
                    boxIndex = (boxRow + r) * 9 + (boxCol + c)
                    if self.gridstring[boxIndex] in digitSet:
                        if self.gridstring[boxIndex] in boxDigits:
                            return False
                        boxDigits.add(self.gridstring[boxIndex])
        return True

    # Update the text display with the current grid state
    def showSteps(self, grid):
        N = 9
        blockSize = 3
        lines = []
        for r in range(N):
            elemInRow = []
            for c in range(N):
                val = grid[r*N + c]
                if val != '_':
                    elemInRow.append(val)
                else:
                    elemInRow.append('_')
                if (c + 1) % blockSize == 0 and c != N - 1:
                    elemInRow.append("   ")
            spaced = " ".join(elemInRow)
            lines.append(spaced)
            #space between blocks every 3 rows
            if (r + 1) % blockSize == 0 and r != N - 1:
                lines.append("")
        result = "\n".join(lines)

        self.text_display.config(state="normal")
        self.text_display.delete("1.0", tk.END)
        self.text_display.insert("1.0", result)
        self.text_display.config(state="disabled")
        self.root.update()   # update everytime there is a change
        time.sleep(self.delay_var.get()) # adjustable delay to visualize solving process

    ## Load puzzle from .txt file and display initial grid
    def loadFile(self):
        filename = filedialog.askopenfilename(
            title="Select Sudoku File",
            filetypes=[("Text files", "*.txt")]
        )
        if not filename:
            return

        try:
            with open(filename, "r") as f:
                data = f.read()
        except Exception as e:
            messagebox.showerror("Error", f" Unableto open file:\n{e}")
            return

        gridstring = ''.join(c for c in data if c in digitSet or c in {'.', '0', '_'})
        if len(gridstring) < 81:
            messagebox.showerror("Error", "Invalid Sudoku file: must contain 81 characters.")
            return

        self.gridstring = gridstring
        if not self.validGrid():
            messagebox.showerror("Error", "Invalid Sudoku file: contains conflicting digits.")
            self.gridstring = None
            return
        self.showSteps(gridstring.replace('0', '_').replace('.', '_'))
        self.stats_label.config(text="Puzzle loaded. Ready to solve.")

    # Solve puzzle when button is clicked, if puzzle is not loaded, show alert
    def solveGUI(self):
        self.stats_label.config(text= "Solving puzzle...")
        if not self.gridstring:
            messagebox.showinfo("Alert", "Please load a puzzle first.")
            return

        try:
            solution, elapsed_ns = solve(self.gridstring)
            if solution is Failure:
                messagebox.showerror("Sudoku Solver", "No solution found")
                return
        except Exception as e:
            messagebox.showerror("Error", f"Solver failed:\n{e}")
            return

        # Display solved grid with associated data
        elapsed_s = elapsed_ns / 1_000_000_000
        self.stats_label.config(
            text=f"Solved in {elapsed_s:.3f} s | Steps: {steps} | Backtracks: {backtracks} | Recursions: {recursions}"
        )

## Main loop to run the GUI
if __name__ == "__main__":
    root = tk.Tk()
    global current_app
    current_app = SudokuGUI(root)
    root.mainloop()

## REFERENCE:

## 1
# Title: Solving Every Sudoku Puzzle Quickly
# Author: Peter Norvig
# Reference Date: 1/10/2025
# Availability: https://norvig.com/CQ/sudoku.html