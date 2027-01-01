# Code Book

Data: UCI Human Activity Recognition Using Smartphones (30 subjects).

- subject: person ID, 1 to 30
- activity: walking, walking upstairs, walking downstairs, sitting, standing, laying
- 66 other columns: averages of mean (_Mean) and standard deviation (_STD) measurements. X, Y, Z are axes. Values are normalized, so no units.

Steps: merged train and test, kept mean() and std(), named activities and variables, averaged by subject and activity.
