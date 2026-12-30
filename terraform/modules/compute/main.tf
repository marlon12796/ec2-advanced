resource "aws_launch_template" "webapp" {
  name_prefix   = "${var.name_prefix}-lt-"
  image_id      = data.aws_ami.al2023.id
  instance_type = var.instance_type
  iam_instance_profile {
    name = var.ec2_instance_profile_name
  }
  vpc_security_group_ids = [var.ec2_security_group_id]
  user_data = base64encode(replace(
    file(var.user_data_path),
    "__CW_AGENT_CONFIG_PARAMETER__",
    "${var.name_prefix}/cloudwatch-agent-config"
  ))
  tag_specifications {
    resource_type = "instance"
    tags = {
      Name    = "${var.name_prefix}-ec2"
      Project = "webapp"
    }
  }
  tags = {
    Name = "${var.name_prefix}-lt"
  }
}
