SMART PERSONAL EXPENSE TRACKER
Bash Shell Scripting Project (Git Bash on Windows)

1. HOW TO RUN
   - Extract the ZIP file.
   - Open the extracted Smart_Personal_Expense_Tracker folder.
   - Open Git Bash in the "source" folder.
     (In File Explorer, open source, right-click an empty area, and choose
      "Open Git Bash here" if that option is available.)
   - Run:
       bash expense_tracker.sh

   IMPORTANT: Run the script from the source folder. The script uses
   ../data and ../backup relative to the current folder.

2. FEATURES
   - Add income
   - Add expense with category
   - Total income, expense and balance
   - Daily report
   - Monthly report
   - Income and expense history
   - Delete a selected record
   - Backup data

3. PERMANENT DATA STORAGE
   Income is stored in data/income.txt.
   Expenses are stored in data/expense.txt.
   These files remain after the program closes. Do not delete them if
   you want to keep your records.
   Backup copies are created in the backup folder.

4. AMOUNT FORMAT
   This beginner version accepts positive whole numbers only (no decimal
   values). Example: 250, 1500, 12000. Currency is shown as BDT.

5. DATE FORMAT
   The computer's current date is saved automatically as YYYY-MM-DD.
   Monthly report input format is YYYY-MM, for example 2026-11.

6. IMPORTANT NOTES
   - This is an offline, single-user, terminal-based Bash project.
   - No MySQL or internet connection is required.
   - Run with "bash expense_tracker.sh", not "sh expense_tracker.sh".
   - Keep the folder structure unchanged.
   - If you want to start with empty records, close the program and clear
     the contents of income.txt and expense.txt (do not delete the files).

7. CONCEPTS USED
   if-else, case, while loop, for-loop requirement is demonstrated through
   record processing with while loops; break, continue, functions,
   file handling, input validation, error messages, trap, and Unix commands
   such as mkdir, touch, echo, cp, mv and rm.

Note for presentation:
Bash does not have a separate switch statement; the case statement is
used for menu selection. Bash also does not have Java-style try/catch.
This project handles expected errors with if-else checks and uses trap
to display a warning for command errors.
