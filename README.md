# Vani Voice AI - MVP

A functional MVP of an AI-powered voice calling system with support for Indian telecom infrastructure and regional languages.

![Vani Voice AI](images/vanivoice-logo.svg)

## Current MVP Features

This is a **working Minimum Viable Product** that demonstrates:

- ✅ **Web Dashboard**: Real-time call monitoring and management
- ✅ **Call Management API**: RESTful API for call operations
- ✅ **Database Integration**: SQLite for call logs and analytics
- ✅ **Speech Services Framework**: Ready for TTS/STT integration
- ✅ **Multi-language Support**: Framework for Hindi, English, Hinglish
- ✅ **Docker Deployment**: Containerized deployment ready
- ✅ **Statistics & Analytics**: Real-time call metrics
- ✅ **Call Simulation**: Demo mode for testing workflows

## Quick Start

### Option 1: Docker Deployment (Recommended)

```bash
# Clone the repository
git clone https://github.com/yourusername/Vani-Voice-AI.git
cd Vani-Voice-AI

# Deploy with Docker
./deploy.sh
# Select option 1 for Docker Compose deployment

# Access the dashboard
open http://localhost:5000
```

### Option 2: Local Development

```bash
# Install Python dependencies
pip install -r requirements-python.txt

# Run the application
python app.py

# Access the dashboard
open http://localhost:5000
```

## System Requirements

### Minimal Setup (MVP)
- Single server or local machine
- 2+ vCPUs, 4GB+ RAM
- 10GB+ disk space
- Python 3.11+ or Docker
- Internet connection

### Production Ready
- 4+ vCPUs, 8GB+ RAM
- 50GB+ SSD storage
- Stable network connection
- Ubuntu 20.04+ or Docker

## Architecture

```
┌─────────────────────────────────────────────┐
│           Web Dashboard (HTML/JS)            │
└──────────────────┬──────────────────────────┘
                   │ HTTP/REST API
┌──────────────────▼──────────────────────────┐
│         Flask Application (Python)           │
│  ┌─────────────────────────────────────┐    │
│  │  Call Management    │  Speech API   │    │
│  │  Analytics Engine   │  Config System│    │
│  └─────────────────────────────────────┘    │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│          SQLite Database                     │
│   Calls • Logs • Transcripts • Config       │
└─────────────────────────────────────────────┘
```

## API Endpoints

### Health & Status
- `GET /health` - Health check endpoint
- `GET /api/stats` - Call statistics

### Call Management
- `GET /api/calls` - List all calls
- `GET /api/calls/<id>` - Get call details
- `POST /api/calls/initiate` - Start new call
- `POST /api/calls/<id>/update` - Update call status
- `POST /api/calls/<id>/transcript` - Add transcript

### Speech Services
- `POST /api/speech/synthesize` - Text-to-speech
- `POST /api/speech/recognize` - Speech-to-text

### Configuration
- `GET /api/config` - Get configuration
- `POST /api/config` - Update configuration

## Configuration

Copy `.env.example` to `.env` and customize:

```bash
# Application
PORT=5000
DEBUG=False
SECRET_KEY=your-secret-key-here

# Database
DATABASE_PATH=/data/vani_voice.db

# Optional: External Services (for production)
# TWILIO_ACCOUNT_SID=your_account_sid
# TWILIO_AUTH_TOKEN=your_auth_token
```

## Using the Dashboard

1. **View Statistics**: See real-time call metrics on the dashboard
2. **Initiate Call**: Enter phone number, select language, and provide script
3. **Monitor Calls**: Watch calls progress through different states
4. **View Logs**: Check call history and transcripts

## Development Roadmap

### Phase 1: MVP (Current) ✅
- Basic call management system
- Web dashboard
- API endpoints
- Database integration
- Docker deployment

### Phase 2: Integration (Next)
- [ ] Real SIP provider integration (Twilio/Exotel)
- [ ] Google Cloud Speech-to-Text integration
- [ ] Google Cloud Text-to-Speech integration
- [ ] Webhook support for callbacks

### Phase 3: Enhanced Features
- [ ] Multi-language speech models
- [ ] Call recording storage
- [ ] Advanced analytics dashboard
- [ ] CRM integration webhooks

### Phase 4: Enterprise Features
- [ ] Kubernetes deployment
- [ ] High availability setup
- [ ] Advanced monitoring
- [ ] Multi-tenant support

## Integration Guide

### Adding SIP Provider

To integrate with a real SIP provider like Twilio or Exotel:

1. Sign up for provider account
2. Get API credentials
3. Add credentials to `.env`
4. Update `app.py` to use provider SDK
5. Implement actual call initiation logic

### Adding Speech Services

To integrate Google Cloud Speech services:

```bash
# Install Google Cloud SDK
pip install google-cloud-speech google-cloud-texttospeech

# Add credentials
export GOOGLE_APPLICATION_CREDENTIALS="path/to/credentials.json"

# Update speech endpoints in app.py
```

## Docker Deployment

The application includes complete Docker support:

```bash
# Build image
docker build -t vani-voice-ai .

# Run container
docker run -d -p 5000:5000 -v vani-data:/data vani-voice-ai

# Or use Docker Compose
docker-compose up -d

# View logs
docker-compose logs -f

# Stop
docker-compose down
```

## Troubleshooting

### Port Already in Use
```bash
# Change port in .env or docker-compose.yml
PORT=8080
```

### Database Issues
```bash
# Reset database
rm data/vani_voice.db
python app.py  # Will recreate database
```

### Docker Issues
```bash
# Rebuild containers
docker-compose down
docker-compose up -d --build
```

## Testing

### Test the API

```bash
# Health check
curl http://localhost:5000/health

# Get statistics
curl http://localhost:5000/api/stats

# Initiate a test call
curl -X POST http://localhost:5000/api/calls/initiate \
  -H "Content-Type: application/json" \
  -d '{
    "phone_number": "+91 98765 43210",
    "language": "en-IN",
    "script": "Hello, this is a test call."
  }'

# List calls
curl http://localhost:5000/api/calls
```

## Project Structure

```
Vani-Voice-AI/
├── app.py                      # Main Flask application
├── requirements-python.txt     # Python dependencies
├── Dockerfile                  # Docker configuration
├── docker-compose.yml          # Docker Compose setup
├── deploy.sh                   # Deployment script
├── .env.example               # Environment template
├── templates/
│   └── index.html             # Web dashboard
├── data/                       # Database directory (created at runtime)
└── images/                     # Assets
    ├── vanivoice-logo.svg
    └── image.png
```

## Technology Stack

- **Backend**: Python 3.11, Flask
- **Database**: SQLite (upgradable to PostgreSQL)
- **Frontend**: HTML, CSS, Vanilla JavaScript
- **Deployment**: Docker, Docker Compose
- **Web Server**: Gunicorn

## Contributing

This is an MVP designed for expansion. Contributions welcome for:
- Real SIP provider integrations
- Enhanced speech recognition
- Additional language support
- UI/UX improvements
- Documentation

## License

MIT License - See LICENSE file for details

## Support

For issues and questions:
- Open an issue on GitHub
- Check existing issues for solutions
- Review API documentation above

## Acknowledgments

Built as a functional MVP demonstrating voice AI calling capabilities with a focus on Indian markets.

---

**Note**: This is an MVP implementation. For production use, implement proper SIP provider integration, production-grade speech services, authentication, rate limiting, and comprehensive error handling.
