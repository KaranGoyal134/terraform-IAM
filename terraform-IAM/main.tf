resource "aws_iam_user" "users" {

  for_each = { for user in local.users : user.first_name => user }

  name = "${substr(each.value.first_name, 0, 1)}${each.value.last_name}"
  path = "/users/"

  tags = {
"Department" = each.value.department
}

resource "aws_iam_user_login_profile" "users" {
for_each = aws_iam_user.users

user = each.value.name
password_reset_required = true

lifecycle {
ignore_changes = [ password_reset_required,password_length ]
}
}

resource "aws_iam_group" "engineers" {
name = "Engineers"
path = "/groups/"
}

resource "aws_iam_group" "managers" {
name = "Managers"
path = "/groups/"
}

resource "aws_iam_group_membership" "engineers_members" {
name = "engineer-group-membership"
group = aws_iam_group.engineers.name

users = [
for user in aws_iam_users : user.name if user.tags.department == "Engineer"
]
}

resource "aws_iam_group_membership" "managers_members" {
name = "manager-group-membership"
group = aws_iam_group.managers.name

users = [
for user in aws_iam_users : user.name if user.tags.Department == "Manager"
]
}
