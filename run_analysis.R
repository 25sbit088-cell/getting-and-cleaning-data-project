library(dplyr)

# 1. Download and unzip the UCI HAR Dataset if not already present
data_dir <- "UCI HAR Dataset"
zip_file <- "getdata_projectfiles_UCI HAR Dataset.zip"

if (!dir.exists(data_dir)) {
  if (!file.exists(zip_file)) {
    url <- "https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip"
    download.file(url, destfile = zip_file, mode = "wb")
  }
  unzip(zip_file)
}

# 2. Load feature names and activity labels
features <- read.table(
  file.path(data_dir, "features.txt"),
  col.names = c("index", "feature_name"),
  stringsAsFactors = FALSE
)

activity_labels <- read.table(
  file.path(data_dir, "activity_labels.txt"),
  col.names = c("activity_id", "activity_name"),
  stringsAsFactors = FALSE
)

# Identify mean() and std() measurements (excluding meanFreq and angle)
selected_idx <- grep("-(mean|std)\\(\\)", features$feature_name)
selected_names <- features$feature_name[selected_idx]

# 3. Helper to read either "train" or "test" split
load_split <- function(split) {
  x_path <- file.path(data_dir, split, paste0("X_", split, ".txt"))
  y_path <- file.path(data_dir, split, paste0("y_", split, ".txt"))
  s_path <- file.path(data_dir, split, paste0("subject_", split, ".txt"))
  
  x_data <- read.table(x_path)[, selected_idx]
  names(x_data) <- selected_names
  
  y_data <- read.table(y_path, col.names = "activity_id")
  subject_data <- read.table(s_path, col.names = "subject")
  
  cbind(subject_data, y_data, x_data)
}

# 4. Merge training and test sets
merged_data <- rbind(load_split("train"), load_split("test"))

# 5. Use descriptive activity names
merged_data$activity <- factor(
  merged_data$activity_id,
  levels = activity_labels$activity_id,
  labels = activity_labels$activity_name
)

# 6. Clean up variable names to be more descriptive and readable
clean_names <- names(merged_data)
clean_names <- gsub("^t", "TimeDomain_", clean_names)
clean_names <- gsub("^f", "FrequencyDomain_", clean_names)
clean_names <- gsub("Acc", "Accelerometer", clean_names)
clean_names <- gsub("Gyro", "Gyroscope", clean_names)
clean_names <- gsub("Mag", "Magnitude", clean_names)
clean_names <- gsub("BodyBody", "Body", clean_names)
clean_names <- gsub("-mean\\(\\)", "_Mean", clean_names)
clean_names <- gsub("-std\\(\\)", "_STD", clean_names)
clean_names <- gsub("-", "_", clean_names)
names(merged_data) <- clean_names

# Keep subject, activity, and extracted measurements
tidy_source <- merged_data %>%
  select(subject, activity, contains("_Mean"), contains("STD"))

# 7. Create second independent tidy dataset with averages per subject and activity
tidy_summary <- tidy_source %>%
  group_by(subject, activity) %>%
  summarise(across(everything(), mean), .groups = "drop")

# Write output for Coursera submission
write.table(tidy_summary, file = "tidy_data.txt", row.names = FALSE)
