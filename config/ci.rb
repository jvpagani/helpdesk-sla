# Run using bin/ci

CI.run do
  step "Setup", "ruby bin/setup --skip-server"

  step "Tests: Rails", "ruby bin/rails test"
  step "Tests: System", "ruby bin/rails test:system"
  step "Tests: Database", "env RAILS_ENV=test ruby bin/rails db:migrate db:seed:replant"
end
