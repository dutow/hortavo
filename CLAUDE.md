- The Taskfile.yml is only for user task execution.
  For internal execution, use direct commands, e.g. rake spec, db:migrate, etc (the database is running on the host "db")
- When thinking about tests for user visible feature, especially for turbo/javascript based, always think about properly verifying the flow using capybara/selenium
