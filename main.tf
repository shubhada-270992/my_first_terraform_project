provider "aws" {
  region = "us-east-1"
}

# १. Security Group बनवणे (Firewall)
resource "aws_security_group" "web_sg" {
  name        = "web-server-sg"
  description = "Allow HTTP traffic"

  # Inbound Rules (येणारा ट्रॅफिक - Port 80 ओपन करणे)
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # 0.0.0.0/0 म्हणजे जगात कुठूनही वेबसाईट पाहता येईल
  }

  # Outbound Rules (बाहेर जाणारा ट्रॅफिक)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# २. आपला EC2 सर्व्हर 
resource "aws_instance" "my_first_server" {
  ami           = "ami-04b70fa74e45c3917" 
  instance_type = "t3.micro"              

  # वर बनवलेला Security Group या सर्व्हरला जोडणे
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  # सर्व्हर चालू होताना Nginx इन्स्टॉल करण्याची Linux स्क्रिप्ट (Bootstrapping)
  user_data = <<-EOF
              #!/bin/bash
              apt-get update -y
              apt-get install nginx -y
              systemctl start nginx
              systemctl enable nginx
              EOF

  tags = {
    Name = "My-Web-Server"
  }
}

# ३. Output Block (काम झाल्यावर सर्व्हरचा IP ॲड्रेस कन्सोलवर प्रिंट करण्यासाठी)
output "website_url" {
  value       = "http://${aws_instance.my_first_server.public_ip}"
  description = "Click this link to see your website!"
}