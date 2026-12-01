[
  { name: "Camila Reis", email: "camila@helpdesk.test" },
  { name: "Rafael Moura", email: "rafael@helpdesk.test" }
].each do |attributes|
  User.find_or_create_by!(email: attributes[:email]) do |user|
    user.name = attributes[:name]
    user.password = "password"
    user.role = :agent
  end
end
