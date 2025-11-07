from flask import Flask, request
import json
from datetime import datetime

app = Flask(__name__)

@app.route('/webhook', methods=['POST'])
def webhook():
    data = request.json
    
    # Extract alert information
    alerts = data['alerts']
    for alert in alerts:
        alert_name = alert['labels']['alertname']
        alert_status = alert['status']
        
        # Log the alert
        timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        with open('alert_log.txt', 'a') as f:
            f.write(f'[{timestamp}] Alert: {alert_name} - Status: {alert_status}\n')
        
        print(f'[{timestamp}] Received alert: {alert_name} - Status: {alert_status}')
    
    return 'OK', 200

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)