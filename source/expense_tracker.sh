# ===== PROJECT FILE PATHS AND ERROR HANDLING =====
DATA_DIR="../data"
BACKUP_DIR="../backup"
INCOME_FILE="$DATA_DIR/income.txt"
EXPENSE_FILE="$DATA_DIR/expense.txt"

# Show an error message if a command unexpectedly fails.
trap 'echo "Warning: A command could not be completed. Please check the file/folder permissions."' ERR

# ===== COMMON UTILITY FUNCTION =====
# Pause the screen before returning to the main menu.
pause_screen() {
    echo
    read -r -p "Press Enter to continue..."
}

# ===== CREATE REQUIRED DATA AND BACKUP FILES =====
prepare_files() {
    if [ ! -d "$DATA_DIR" ]; then
        mkdir -p "$DATA_DIR" || return 1
    fi
    if [ ! -d "$BACKUP_DIR" ]; then
        mkdir -p "$BACKUP_DIR" || return 1
    fi
    if [ ! -f "$INCOME_FILE" ]; then
        touch "$INCOME_FILE" || return 1
    fi
    if [ ! -f "$EXPENSE_FILE" ]; then
        touch "$EXPENSE_FILE" || return 1
    fi
}

# ===== INPUT VALIDATION =====
# Check that an amount is a positive whole number.
valid_amount() {
    # This beginner version accepts whole-number amounts only.
    [[ "$1" =~ ^[0-9]+$ ]] && [ "$1" -gt 0 ]
}

# ===== ADD INCOME =====
# Collect income details and save them in income.txt.
add_income() {
    echo
    echo "------ ADD INCOME ------"
    read -r -p "Income source (e.g. Salary, Tuition): " category
    if [ -z "$category" ]; then
        echo "Error: Income source cannot be empty."
        return
    fi

    read -r -p "Amount (whole number, BDT): " amount
    if ! valid_amount "$amount"; then
        echo "Error: Please enter a positive whole number."
        return
    fi

    read -r -p "Short note (optional): " note
    today=$(date +%Y-%m-%d)

    if echo "$today|$category|$amount|$note" >> "$INCOME_FILE"; then
        echo "Income saved successfully!"
    else
        echo "Error: Could not save income."
    fi
}

# ===== EXPENSE CATEGORY SELECTION =====
# Let the user choose an expense category.
choose_expense_category() {
    echo
    echo "Select Expense Category"
    echo "1. Food"
    echo "2. Transport"
    echo "3. Education"
    echo "4. Shopping"
    echo "5. Bills"
    echo "6. Other"
    read -r -p "Choose category: " category_choice

    case "$category_choice" in
        1) selected_category="Food" ;;
        2) selected_category="Transport" ;;
        3) selected_category="Education" ;;
        4) selected_category="Shopping" ;;
        5) selected_category="Bills" ;;
        6) selected_category="Other" ;;
        *) selected_category="" ;;
    esac
}

# ===== ADD EXPENSE =====
# Collect expense details and save them in expense.txt.
add_expense() {
    echo
    echo "------ ADD EXPENSE ------"
    choose_expense_category

    if [ -z "$selected_category" ]; then
        echo "Invalid category. Please try again."
        return
    fi

    read -r -p "Amount (whole number, BDT): " amount
    if ! valid_amount "$amount"; then
        echo "Error: Please enter a positive whole number."
        return
    fi

    read -r -p "Short note (optional): " note
    today=$(date +%Y-%m-%d)

    if echo "$today|$selected_category|$amount|$note" >> "$EXPENSE_FILE"; then
        echo "Expense saved successfully!"
    else
        echo "Error: Could not save expense."
    fi
}

# ===== TOTAL CALCULATION =====
# Calculate the total amount stored in a data file.
calculate_total() {
    file_name="$1"
    total=0
    if [ -f "$file_name" ]; then
        while IFS='|' read -r record_date category amount note; do
            if valid_amount "$amount"; then
                total=$((total + amount))
            fi
        done < "$file_name"
    fi
    echo "$total"
}

# ===== VIEW TOTAL BALANCE =====
# Display total income, total expense, and current balance.
view_balance() {
    total_income=$(calculate_total "$INCOME_FILE")
    total_expense=$(calculate_total "$EXPENSE_FILE")
    balance=$((total_income - total_expense))

    echo
    echo "------ TOTAL BALANCE ------"
    echo "Total Income : BDT $total_income"
    echo "Total Expense: BDT $total_expense"
    echo "Current Balance: BDT $balance"
}

# ===== DAILY REPORT =====
# Calculate income and expenses for the current date.
daily_report() {
    today=$(date +%Y-%m-%d)
    income_today=0
    expense_today=0

    while IFS='|' read -r record_date category amount note; do
        if [ "$record_date" = "$today" ] && valid_amount "$amount"; then
            income_today=$((income_today + amount))
        fi
    done < "$INCOME_FILE"

    while IFS='|' read -r record_date category amount note; do
        if [ "$record_date" = "$today" ] && valid_amount "$amount"; then
            expense_today=$((expense_today + amount))
        fi
    done < "$EXPENSE_FILE"

    echo
    echo "------ DAILY REPORT ($today) ------"
    echo "Today's Income : BDT $income_today"
    echo "Today's Expense: BDT $expense_today"
    echo "Today's Net    : BDT $((income_today - expense_today))"
}

# ===== MONTHLY REPORT =====
# Calculate income and expenses for the selected month.
monthly_report() {
    read -r -p "Enter month (YYYY-MM), e.g. 2026-11: " selected_month
    if [[ ! "$selected_month" =~ ^[0-9]{4}-[0-9]{2}$ ]]; then
        echo "Invalid format. Please use YYYY-MM."
        return
    fi

    income_month=0
    expense_month=0

    while IFS='|' read -r record_date category amount note; do
        if [[ "$record_date" == "$selected_month"-* ]] && valid_amount "$amount"; then
            income_month=$((income_month + amount))
        fi
    done < "$INCOME_FILE"

    while IFS='|' read -r record_date category amount note; do
        if [[ "$record_date" == "$selected_month"-* ]] && valid_amount "$amount"; then
            expense_month=$((expense_month + amount))
        fi
    done < "$EXPENSE_FILE"

    echo
    echo "------ MONTHLY REPORT ($selected_month) ------"
    echo "Monthly Income : BDT $income_month"
    echo "Monthly Expense: BDT $expense_month"
    echo "Monthly Net    : BDT $((income_month - expense_month))"
}

# ===== VIEW INCOME AND EXPENSE HISTORY =====
# Display all saved income and expense records.
view_history() {
    echo
    echo "------ INCOME HISTORY ------"
    if [ -s "$INCOME_FILE" ]; then
        count=1
        while IFS='|' read -r record_date category amount note; do
            echo "$count. Date: $record_date | Source: $category | Amount: BDT $amount | Note: $note"
            count=$((count + 1))
        done < "$INCOME_FILE"
    else
        echo "No income records found."
    fi

    echo
    echo "------ EXPENSE HISTORY ------"
    if [ -s "$EXPENSE_FILE" ]; then
        count=1
        while IFS='|' read -r record_date category amount note; do
            echo "$count. Date: $record_date | Category: $category | Amount: BDT $amount | Note: $note"
            count=$((count + 1))
        done < "$EXPENSE_FILE"
    else
        echo "No expense records found."
    fi
}

# ===== DELETE A SELECTED RECORD =====
delete_record_from_file() {
    file_name="$1"
    record_type="$2"

    if [ ! -s "$file_name" ]; then
        echo "No $record_type records are available to delete."
        return
    fi

    echo
    echo "------ $record_type RECORDS ------"
    line_number=1
    while IFS='|' read -r record_date category amount note; do
        echo "$line_number. $record_date | $category | BDT $amount | $note"
        line_number=$((line_number + 1))
    done < "$file_name"

    read -r -p "Enter record number to delete (0 to cancel): " selected_line
    if [ "$selected_line" = "0" ]; then
        echo "Delete cancelled."
        return
    fi
    if [[ ! "$selected_line" =~ ^[0-9]+$ ]] || [ "$selected_line" -lt 1 ] || [ "$selected_line" -ge "$line_number" ]; then
        echo "Invalid record number."
        return
    fi

    temp_file="$file_name.tmp"
    line_number=1
    while IFS= read -r record_line || [ -n "$record_line" ]; do
        if [ "$line_number" -ne "$selected_line" ]; then
            echo "$record_line" >> "$temp_file"
        fi
        line_number=$((line_number + 1))
    done < "$file_name"

    if mv "$temp_file" "$file_name"; then
        echo "$record_type record deleted successfully."
    else
        echo "Error: Could not update the data file."
        rm -f "$temp_file"
    fi
}

# ===== DELETE INCOME OR EXPENSE RECORD =====
delete_record() {
    echo
    echo "1. Delete an Income Record"
    echo "2. Delete an Expense Record"
    echo "3. Cancel"
    read -r -p "Choose: " delete_choice

    case "$delete_choice" in
        1) delete_record_from_file "$INCOME_FILE" "Income" ;;
        2) delete_record_from_file "$EXPENSE_FILE" "Expense" ;;
        3) echo "Delete cancelled." ;;
        *) echo "Invalid choice." ;;
    esac
}

# ===== BACKUP DATA =====
# Copy income and expense files into the backup folder.
backup_data() {
    if cp "$INCOME_FILE" "$BACKUP_DIR/income_backup.txt" &&
       cp "$EXPENSE_FILE" "$BACKUP_DIR/expense_backup.txt"; then
        echo "Backup completed successfully in the backup folder."
    else
        echo "Error: Backup could not be completed."
    fi
}

# ===== MAIN MENU =====
# Display the menu and call the selected project feature.
main_menu() {
    while true; do
        echo
        echo "=============================================="
        echo "       SMART PERSONAL EXPENSE TRACKER"
        echo "=============================================="
        echo "1. Add Income"
        echo "2. Add Expense"
        echo "3. View Total Balance"
        echo "4. View Daily Expense Report"
        echo "5. View Monthly Report"
        echo "6. View Income & Expense History"
        echo "7. Delete Record"
        echo "8. Backup Data"
        echo "9. Exit"
        echo "=============================================="
        read -r -p "Enter your choice: " choice

        case "$choice" in
            1) add_income; pause_screen ;;
            2) add_expense; pause_screen ;;
            3) view_balance; pause_screen ;;
            4) daily_report; pause_screen ;;
            5) monthly_report; pause_screen ;;
            6) view_history; pause_screen ;;
            7) delete_record; pause_screen ;;
            8) backup_data; pause_screen ;;
            9) echo "Thank you for using Expense Tracker. Goodbye!"; break ;;
            "") echo "Please enter a menu number."; continue ;;
            *) echo "Invalid choice. Select a number from 1 to 9."; pause_screen; continue ;;
        esac
    done
}

# ===== PROGRAM START =====

if prepare_files; then
    echo "Data files are ready."
    main_menu
else
    echo "Error: Could not prepare project data files. Check folder permissions."
    exit 1
fi
