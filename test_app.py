#!/usr/bin/env python3
"""
Simple test script for Vani Voice AI MVP
Tests basic functionality of the application
"""

import requests
import time
import sys

BASE_URL = "http://localhost:5000"

def test_health():
    """Test health endpoint"""
    print("Testing health endpoint...")
    try:
        response = requests.get(f"{BASE_URL}/health")
        if response.status_code == 200:
            data = response.json()
            print(f"  ✓ Health check passed: {data['status']}")
            return True
        else:
            print(f"  ✗ Health check failed: {response.status_code}")
            return False
    except Exception as e:
        print(f"  ✗ Health check error: {e}")
        return False

def test_stats():
    """Test stats endpoint"""
    print("Testing stats endpoint...")
    try:
        response = requests.get(f"{BASE_URL}/api/stats")
        if response.status_code == 200:
            data = response.json()
            print(f"  ✓ Stats retrieved: {data['stats']['total_calls']} total calls")
            return True
        else:
            print(f"  ✗ Stats failed: {response.status_code}")
            return False
    except Exception as e:
        print(f"  ✗ Stats error: {e}")
        return False

def test_initiate_call():
    """Test call initiation"""
    print("Testing call initiation...")
    try:
        response = requests.post(
            f"{BASE_URL}/api/calls/initiate",
            json={
                "phone_number": "+91 98765 43210",
                "language": "en-IN",
                "script": "Hello, this is a test call from the automated test suite."
            }
        )
        if response.status_code == 200:
            data = response.json()
            call_id = data['call_id']
            print(f"  ✓ Call initiated successfully: Call ID {call_id}")
            return call_id
        else:
            print(f"  ✗ Call initiation failed: {response.status_code}")
            return None
    except Exception as e:
        print(f"  ✗ Call initiation error: {e}")
        return None

def test_get_calls():
    """Test getting calls list"""
    print("Testing calls list...")
    try:
        response = requests.get(f"{BASE_URL}/api/calls")
        if response.status_code == 200:
            data = response.json()
            print(f"  ✓ Calls retrieved: {data['count']} calls found")
            return True
        else:
            print(f"  ✗ Get calls failed: {response.status_code}")
            return False
    except Exception as e:
        print(f"  ✗ Get calls error: {e}")
        return False

def test_tts():
    """Test text-to-speech"""
    print("Testing text-to-speech...")
    try:
        response = requests.post(
            f"{BASE_URL}/api/speech/synthesize",
            json={
                "text": "This is a test of the text to speech system.",
                "language": "en-IN"
            }
        )
        if response.status_code == 200:
            data = response.json()
            print(f"  ✓ TTS successful: Duration ~{data['duration']}s")
            return True
        else:
            print(f"  ✗ TTS failed: {response.status_code}")
            return False
    except Exception as e:
        print(f"  ✗ TTS error: {e}")
        return False

def main():
    """Run all tests"""
    print("=" * 60)
    print("Vani Voice AI - MVP Test Suite")
    print("=" * 60)
    print()

    # Wait for app to be ready
    print("Waiting for application to be ready...")
    time.sleep(2)

    tests = [
        test_health,
        test_stats,
        test_initiate_call,
        test_get_calls,
        test_tts
    ]

    passed = 0
    failed = 0

    for test in tests:
        result = test()
        if result or result is True:
            passed += 1
        else:
            failed += 1
        print()

    print("=" * 60)
    print(f"Test Results: {passed} passed, {failed} failed")
    print("=" * 60)

    return 0 if failed == 0 else 1

if __name__ == "__main__":
    sys.exit(main())
