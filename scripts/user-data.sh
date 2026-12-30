# #!/bin/bash
# set -euxo pipefail
# # 1. Install Python 3, pip, and CloudWatch Agent (Amazon Linux 2023)
dnf update -y
dnf install -y python3 python3-pip amazon-cloudwatch-agent
# # 2. Create app directory and write Flask app + requirements
mkdir -p /opt/webapp
cat <<'EOF' > /opt/webapp/requirements.txt
flask>=3.0.0
gunicorn>=21.2.0
EOF
cat <<'EOF' > /opt/webapp/app.py
import math
import os
import socket
import time
from flask import Flask, jsonify
app = Flask(__name__)
@app.route("/")
def index():
    return jsonify(
        status="ok",
        hostname=socket.gethostname(),
        environment=os.getenv("ENVIRONMENT", "unknown"),
    )

@app.route("/health")
def health():
    return jsonify(status="healthy"), 200

@app.route("/api/load")
def load():
    # Short CPU burn to test CloudWatch alarms and ASG scaling
    start  = time.time()
    total  = 0.0
    for i in range(1, 500_000):
        total += math.sqrt(i)
    return jsonify(
        status="done",
        duration_sec=round(time.time() - start, 3),
        result=round(total, 2),
    )
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
EOF

# # 3. Install Python dependencies
pip3 install --no-cache-dir -r /opt/webapp/requirements.txt
# 4. Keep the local systemd journal persistent with a bounded retention window
mkdir -p /etc/systemd/journald.conf.d
cat <<'EOF' > /etc/systemd/journald.conf.d/retention.conf
[Journal]
Storage=persistent
SystemMaxUse=200M
SystemKeepFree=500M
MaxRetentionSec=7day
EOF
systemctl restart systemd-journald
# 5. Create systemd service for Gunicorn on port 5000
cat <<'EOF' > /etc/systemd/system/webapp.service
[Unit]
Description=Gunicorn instance to serve Flask webapp
After=network.target
[Service]
User=root
WorkingDirectory=/opt/webapp
ExecStart=/usr/local/bin/gunicorn --workers 2 --bind 0.0.0.0:5000 --access-logfile - --error-logfile - app:app
StandardOutput=journal
StandardError=journal
Restart=always
RestartSec=3
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable webapp
systemctl start webapp

# # 6. Start CloudWatch Agent fetching config directly from SSM Parameter Store
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 -s \
  -c ssm:/__CW_AGENT_CONFIG_PARAMETER__ || true
