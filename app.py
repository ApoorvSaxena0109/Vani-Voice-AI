"""
Vani Voice AI - Main Application
Enterprise Voice AI Telecaller System
"""
import os
import json
import logging
from datetime import datetime
from flask import Flask, request, jsonify, render_template, send_from_directory
from flask_cors import CORS
import sqlite3
from pathlib import Path

# Initialize Flask app
app = Flask(__name__)
CORS(app)

# Configuration
app.config['SECRET_KEY'] = os.environ.get('SECRET_KEY', 'dev-secret-key-change-in-production')
app.config['DATABASE'] = os.environ.get('DATABASE_PATH', 'vani_voice.db')
app.config['MAX_CONTENT_LENGTH'] = 16 * 1024 * 1024  # 16MB max file size

# Setup logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Database initialization
def init_db():
    """Initialize the database with required tables"""
    db_path = Path(app.config['DATABASE'])
    conn = sqlite3.connect(str(db_path))
    cursor = conn.cursor()

    # Create calls table
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS calls (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            phone_number TEXT NOT NULL,
            direction TEXT NOT NULL,
            status TEXT NOT NULL,
            duration INTEGER DEFAULT 0,
            transcript TEXT,
            language TEXT DEFAULT 'en-IN',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ''')

    # Create call_logs table
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS call_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            call_id INTEGER NOT NULL,
            event_type TEXT NOT NULL,
            event_data TEXT,
            timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (call_id) REFERENCES calls (id)
        )
    ''')

    # Create configurations table
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS configurations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            key TEXT UNIQUE NOT NULL,
            value TEXT NOT NULL,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ''')

    conn.commit()
    conn.close()
    logger.info("Database initialized successfully")

# Initialize database on startup
init_db()

# Database helper functions
def get_db():
    """Get database connection"""
    conn = sqlite3.connect(app.config['DATABASE'])
    conn.row_factory = sqlite3.Row
    return conn

def log_call_event(call_id, event_type, event_data=None):
    """Log a call event"""
    conn = get_db()
    cursor = conn.cursor()
    cursor.execute(
        'INSERT INTO call_logs (call_id, event_type, event_data) VALUES (?, ?, ?)',
        (call_id, event_type, json.dumps(event_data) if event_data else None)
    )
    conn.commit()
    conn.close()

# Routes
@app.route('/')
def index():
    """Main dashboard"""
    return render_template('index.html')

@app.route('/health')
def health():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'service': 'vani-voice-ai',
        'timestamp': datetime.utcnow().isoformat()
    })

@app.route('/api/calls', methods=['GET'])
def get_calls():
    """Get all calls with optional filtering"""
    status = request.args.get('status')
    limit = request.args.get('limit', 100, type=int)

    conn = get_db()
    cursor = conn.cursor()

    if status:
        cursor.execute(
            'SELECT * FROM calls WHERE status = ? ORDER BY created_at DESC LIMIT ?',
            (status, limit)
        )
    else:
        cursor.execute(
            'SELECT * FROM calls ORDER BY created_at DESC LIMIT ?',
            (limit,)
        )

    calls = [dict(row) for row in cursor.fetchall()]
    conn.close()

    return jsonify({
        'success': True,
        'calls': calls,
        'count': len(calls)
    })

@app.route('/api/calls/<int:call_id>', methods=['GET'])
def get_call(call_id):
    """Get specific call details"""
    conn = get_db()
    cursor = conn.cursor()

    cursor.execute('SELECT * FROM calls WHERE id = ?', (call_id,))
    call = cursor.fetchone()

    if not call:
        conn.close()
        return jsonify({'success': False, 'error': 'Call not found'}), 404

    # Get call logs
    cursor.execute(
        'SELECT * FROM call_logs WHERE call_id = ? ORDER BY timestamp ASC',
        (call_id,)
    )
    logs = [dict(row) for row in cursor.fetchall()]

    conn.close()

    return jsonify({
        'success': True,
        'call': dict(call),
        'logs': logs
    })

@app.route('/api/calls/initiate', methods=['POST'])
def initiate_call():
    """Initiate an outbound call"""
    data = request.get_json()

    if not data or 'phone_number' not in data:
        return jsonify({
            'success': False,
            'error': 'Phone number is required'
        }), 400

    phone_number = data['phone_number']
    language = data.get('language', 'en-IN')
    script = data.get('script', 'Hello, this is a call from Vani Voice AI.')

    # Create call record
    conn = get_db()
    cursor = conn.cursor()
    cursor.execute(
        'INSERT INTO calls (phone_number, direction, status, language) VALUES (?, ?, ?, ?)',
        (phone_number, 'outbound', 'initiated', language)
    )
    call_id = cursor.lastrowid
    conn.commit()
    conn.close()

    # Log event
    log_call_event(call_id, 'initiated', {
        'phone_number': phone_number,
        'language': language,
        'script': script
    })

    logger.info(f"Call initiated: ID={call_id}, Phone={phone_number}")

    # In a real system, this would trigger the actual call through SIP provider
    # For MVP, we simulate the call process

    return jsonify({
        'success': True,
        'call_id': call_id,
        'status': 'initiated',
        'message': 'Call initiated successfully'
    })

@app.route('/api/calls/<int:call_id>/update', methods=['POST'])
def update_call(call_id):
    """Update call status"""
    data = request.get_json()

    if not data or 'status' not in data:
        return jsonify({
            'success': False,
            'error': 'Status is required'
        }), 400

    status = data['status']
    transcript = data.get('transcript')
    duration = data.get('duration')

    conn = get_db()
    cursor = conn.cursor()

    # Update call
    update_fields = ['status = ?', 'updated_at = CURRENT_TIMESTAMP']
    update_values = [status]

    if transcript:
        update_fields.append('transcript = ?')
        update_values.append(transcript)

    if duration:
        update_fields.append('duration = ?')
        update_values.append(duration)

    update_values.append(call_id)

    cursor.execute(
        f'UPDATE calls SET {", ".join(update_fields)} WHERE id = ?',
        update_values
    )
    conn.commit()
    conn.close()

    # Log event
    log_call_event(call_id, 'status_updated', {
        'status': status,
        'duration': duration
    })

    return jsonify({
        'success': True,
        'call_id': call_id,
        'status': status
    })

@app.route('/api/calls/<int:call_id>/transcript', methods=['POST'])
def add_transcript(call_id):
    """Add or update call transcript"""
    data = request.get_json()

    if not data or 'transcript' not in data:
        return jsonify({
            'success': False,
            'error': 'Transcript is required'
        }), 400

    transcript = data['transcript']

    conn = get_db()
    cursor = conn.cursor()
    cursor.execute(
        'UPDATE calls SET transcript = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?',
        (transcript, call_id)
    )
    conn.commit()
    conn.close()

    log_call_event(call_id, 'transcript_added', {'transcript': transcript})

    return jsonify({
        'success': True,
        'call_id': call_id,
        'message': 'Transcript updated'
    })

@app.route('/api/speech/synthesize', methods=['POST'])
def synthesize_speech():
    """Convert text to speech"""
    data = request.get_json()

    if not data or 'text' not in data:
        return jsonify({
            'success': False,
            'error': 'Text is required'
        }), 400

    text = data['text']
    language = data.get('language', 'en-IN')

    # In a real system, this would use a TTS service
    # For MVP, we return a simulated response
    logger.info(f"TTS request: text='{text[:50]}...', language={language}")

    return jsonify({
        'success': True,
        'text': text,
        'language': language,
        'audio_url': '/api/audio/sample.mp3',  # Placeholder
        'duration': len(text.split()) * 0.5  # Rough estimate
    })

@app.route('/api/speech/recognize', methods=['POST'])
def recognize_speech():
    """Convert speech to text"""
    if 'audio' not in request.files:
        return jsonify({
            'success': False,
            'error': 'Audio file is required'
        }), 400

    audio_file = request.files['audio']
    language = request.form.get('language', 'en-IN')

    # In a real system, this would use an STT service
    # For MVP, we return a simulated response
    logger.info(f"STT request: filename={audio_file.filename}, language={language}")

    return jsonify({
        'success': True,
        'transcript': 'This is a simulated transcription for MVP testing.',
        'language': language,
        'confidence': 0.95
    })

@app.route('/api/stats', methods=['GET'])
def get_stats():
    """Get call statistics"""
    conn = get_db()
    cursor = conn.cursor()

    # Total calls
    cursor.execute('SELECT COUNT(*) as total FROM calls')
    total_calls = cursor.fetchone()['total']

    # Calls by status
    cursor.execute('SELECT status, COUNT(*) as count FROM calls GROUP BY status')
    status_counts = {row['status']: row['count'] for row in cursor.fetchall()}

    # Average duration
    cursor.execute('SELECT AVG(duration) as avg_duration FROM calls WHERE duration > 0')
    avg_duration = cursor.fetchone()['avg_duration'] or 0

    # Recent calls
    cursor.execute('SELECT COUNT(*) as count FROM calls WHERE created_at > datetime("now", "-24 hours")')
    recent_calls = cursor.fetchone()['count']

    conn.close()

    return jsonify({
        'success': True,
        'stats': {
            'total_calls': total_calls,
            'status_breakdown': status_counts,
            'average_duration': round(avg_duration, 2),
            'calls_last_24h': recent_calls
        }
    })

@app.route('/api/config', methods=['GET'])
def get_config():
    """Get system configuration"""
    conn = get_db()
    cursor = conn.cursor()
    cursor.execute('SELECT key, value FROM configurations')
    configs = {row['key']: row['value'] for row in cursor.fetchall()}
    conn.close()

    return jsonify({
        'success': True,
        'config': configs
    })

@app.route('/api/config', methods=['POST'])
def update_config():
    """Update system configuration"""
    data = request.get_json()

    if not data:
        return jsonify({
            'success': False,
            'error': 'Configuration data is required'
        }), 400

    conn = get_db()
    cursor = conn.cursor()

    for key, value in data.items():
        cursor.execute(
            'INSERT OR REPLACE INTO configurations (key, value, updated_at) VALUES (?, ?, CURRENT_TIMESTAMP)',
            (key, value)
        )

    conn.commit()
    conn.close()

    return jsonify({
        'success': True,
        'message': 'Configuration updated'
    })

@app.errorhandler(404)
def not_found(error):
    """Handle 404 errors"""
    return jsonify({
        'success': False,
        'error': 'Endpoint not found'
    }), 404

@app.errorhandler(500)
def internal_error(error):
    """Handle 500 errors"""
    logger.error(f"Internal error: {error}")
    return jsonify({
        'success': False,
        'error': 'Internal server error'
    }), 500

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    debug = os.environ.get('DEBUG', 'False').lower() == 'true'

    logger.info(f"Starting Vani Voice AI on port {port}")
    app.run(host='0.0.0.0', port=port, debug=debug)
