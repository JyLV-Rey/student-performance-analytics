# ==============================================================================
# COMP 036 R Programming Final Project
# Student Performance & Academic Analytics System
#
# File:   crud_create_read.R
# Owner:  Ashley Nicole S. Fullero
# Branch: FulleroAshley
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Input Validation Helpers
# ------------------------------------------------------------------------------

#' Check whether the user typed "cancel" (any case, ignoring extra spaces).
#'
#' @param raw_input Text returned by readline().
#' @return TRUE if cancelled, FALSE otherwise.
cr_is_cancel_input <- function(raw_input) {
  is.character(raw_input) &&
    length(raw_input) == 1L &&
    !is.na(raw_input) &&
    identical(tolower(trimws(raw_input)), "cancel")
}

#' Prompt for a non-blank text value.
#'
#' @param label Field name shown in the prompt and error messages.
#' @param uppercase If TRUE, converts the result to uppercase.
#' @param hint Optional example text shown in the prompt.
#' @return Trimmed string, or NULL if cancelled.
cr_prompt_non_empty_text <- function(label, uppercase = FALSE, hint = "") {
  prompt_msg <- if (nzchar(hint)) {
    sprintf("Enter %s (%s; type 'cancel' to abort): ", label, hint)
  } else {
    sprintf("Enter %s (type 'cancel' to abort): ", label)
  }

  repeat {
    raw_input <- readline(prompt_msg)

    # Check cancel before trimming or validating so it is never saved
    if (cr_is_cancel_input(raw_input)) {
      return(NULL)
    }

    cleaned <- trimws(raw_input)

    if (!nzchar(cleaned)) {
      cat(sprintf("Invalid %s: input cannot be blank. Please try again.\n", label))
      next
    }

    if (uppercase) {
      cleaned <- toupper(cleaned)
    }

    return(cleaned)
  }
}

#' Prompt for a whole-number year level from min_year to max_year.
#'
#' @param min_year Minimum allowed year level (default: 1L).
#' @param max_year Maximum allowed year level (default: 4L).
#' @return Validated integer, or NULL if cancelled.
cr_prompt_year_level <- function(min_year = 1L, max_year = 4L) {
  prompt_msg <- sprintf(
    "Enter Year Level [%d-%d] (type 'cancel' to abort): ",
    min_year,
    max_year
  )

  repeat {
    raw_input <- readline(prompt_msg)

    if (cr_is_cancel_input(raw_input)) {
      return(NULL)
    }

    cleaned <- trimws(raw_input)

    if (!nzchar(cleaned)) {
      cat("Invalid Year Level: input cannot be blank. Please try again.\n")
      next
    }

    # Reject decimals like 2.5 or 2.0 by accepting digits only (with optional sign)
    if (!grepl("^[+-]?[0-9]+$", cleaned)) {
      cat(sprintf(
        "Invalid Year Level: please enter a whole number from %d to %d.\n",
        min_year,
        max_year
      ))
      next
    }

    year_val <- suppressWarnings(as.integer(cleaned))

    if (is.na(year_val) || year_val < min_year || year_val > max_year) {
      cat(sprintf(
        "Invalid Year Level: value must be a whole number from %d to %d.\n",
        min_year,
        max_year
      ))
      next
    }

    return(year_val)
  }
}

#' Prompt for a finite number between min_val and max_val.
#'
#' @param label Field name shown in the prompt and error messages.
#' @param min_val Minimum allowed value (default: 0).
#' @param max_val Maximum allowed value (default: 100).
#' @return Validated number, or NULL if cancelled.
cr_prompt_bounded_numeric <- function(label, min_val = 0, max_val = 100) {
  prompt_msg <- sprintf(
    "Enter %s [%.0f-%.0f] (type 'cancel' to abort): ",
    label,
    min_val,
    max_val
  )

  repeat {
    raw_input <- readline(prompt_msg)

    if (cr_is_cancel_input(raw_input)) {
      return(NULL)
    }

    cleaned <- trimws(raw_input)

    if (!nzchar(cleaned)) {
      cat(sprintf("Invalid %s: input cannot be blank. Please try again.\n", label))
      next
    }

    num_val <- suppressWarnings(as.numeric(cleaned))

    if (is.na(num_val) || !is.finite(num_val)) {
      cat(sprintf("Invalid %s: please enter a valid finite number.\n", label))
      next
    }

    if (num_val < min_val || num_val > max_val) {
      cat(sprintf(
        "Invalid %s: value must be between %.0f and %.0f.\n",
        label,
        min_val,
        max_val
      ))
      next
    }

    return(as.numeric(num_val))
  }
}

# ------------------------------------------------------------------------------
# 2. CRUD Functions: Create & Read
# ------------------------------------------------------------------------------

#' Add a new student record to the records data.frame.
#'
#' Returns an updated data frame without using global assignment (`<<-`).
#'
#' @param records Existing 10-column student_records data.frame.
#' @return Updated 10-column student_records data.frame with the new record
#'   appended (or `records` unchanged if cancelled).
add_student_record <- function(records) {
  cat("\n--- Add Student Record ---\n")
  cat("Type 'cancel' at any prompt to stop without saving.\n")

  full_name <- cr_prompt_non_empty_text("Full Name")
  if (is.null(full_name)) {
    cat("Add record cancelled. Existing records unchanged.\n")
    return(records)
  }

  program <- cr_prompt_non_empty_text(
    "Program",
    uppercase = TRUE,
    hint = "e.g., BSIT, BSCS, BSIS"
  )
  if (is.null(program)) {
    cat("Add record cancelled. Existing records unchanged.\n")
    return(records)
  }

  year_level <- cr_prompt_year_level(1L, 4L)
  if (is.null(year_level)) {
    cat("Add record cancelled. Existing records unchanged.\n")
    return(records)
  }

  midterm_grade <- cr_prompt_bounded_numeric("Midterm Grade", 0, 100)
  if (is.null(midterm_grade)) {
    cat("Add record cancelled. Existing records unchanged.\n")
    return(records)
  }

  final_exam_grade <- cr_prompt_bounded_numeric("Final Exam Grade", 0, 100)
  if (is.null(final_exam_grade)) {
    cat("Add record cancelled. Existing records unchanged.\n")
    return(records)
  }

  attendance_rate <- cr_prompt_bounded_numeric("Attendance Rate", 0, 100)
  if (is.null(attendance_rate)) {
    cat("Add record cancelled. Existing records unchanged.\n")
    return(records)
  }

  # Start at 2026001L when there are no records yet
  next_id <- if (nrow(records) == 0L) {
    2026001L
  } else {
    as.integer(max(records$StudentId, na.rm = TRUE) + 1L)
  }

  final_average <- round((midterm_grade * 0.40) + (final_exam_grade * 0.60), 2)
  remarks <- if (final_average >= 75) "Passed" else "Failed"
  date_recorded <- Sys.Date()

  new_record <- data.frame(
    StudentId      = as.integer(next_id),
    FullName       = as.character(full_name),
    Program        = as.character(program),
    YearLevel      = as.integer(year_level),
    MidtermGrade   = as.numeric(midterm_grade),
    FinalExamGrade = as.numeric(final_exam_grade),
    AttendanceRate = as.numeric(attendance_rate),
    FinalAverage   = as.numeric(final_average),
    Remarks        = as.character(remarks),
    DateRecorded   = as.Date(date_recorded),
    stringsAsFactors = FALSE
  )

  updated_records <- rbind(records, new_record)
  rownames(updated_records) <- NULL

  cat("\nStudent record added successfully!\n")
  cat("------------------------------------------------------\n")
  cat(sprintf("Student ID      : %d\n", next_id))
  cat(sprintf("Full Name       : %s\n", full_name))
  cat(sprintf("Program         : %s\n", program))
  cat(sprintf("Year Level      : %d\n", year_level))
  cat(sprintf("Midterm Grade   : %.2f\n", midterm_grade))
  cat(sprintf("Final Exam Grade: %.2f\n", final_exam_grade))
  cat(sprintf("Attendance Rate : %.2f\n", attendance_rate))
  cat(sprintf("Final Average   : %.2f\n", final_average))
  cat(sprintf("Remarks         : %s\n", remarks))
  cat(sprintf("Date Recorded   : %s\n", format(date_recorded, "%Y-%m-%d")))
  cat("------------------------------------------------------\n")

  updated_records
}

#' Display all student records in a readable console format.
#'
#' @param records Existing 10-column student_records data.frame.
#' @return Invisibly returns `records`.
view_all_records <- function(records) {
  cat("\n--- All Student Records ---\n")

  if (nrow(records) == 0L) {
    cat("No student records found.\n")
    cat("Total records: 0\n")
    return(invisible(records))
  }

  # Format a display copy so the original column types stay unchanged
  display_records <- records
  display_records$MidtermGrade   <- round(display_records$MidtermGrade, 2)
  display_records$FinalExamGrade <- round(display_records$FinalExamGrade, 2)
  display_records$AttendanceRate <- round(display_records$AttendanceRate, 2)
  display_records$FinalAverage   <- round(display_records$FinalAverage, 2)
  display_records$DateRecorded   <- format(as.Date(display_records$DateRecorded), "%Y-%m-%d")

  print(display_records, row.names = FALSE)
  cat(sprintf("\nTotal records: %d\n", nrow(records)))

  invisible(records)
}
