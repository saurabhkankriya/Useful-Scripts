#!/bin/bash

# Script to free up a specified port by killing the process using it
# Usage: ./free_port.sh <port_number>

# Check if port number is provided
if [ $# -eq 0 ]; then
    echo "Usage: $0 <port_number>"
    echo "Example: $0 8501"
    exit 1
fi

PORT=$1

# Validate that the input is a number
if ! [[ "$PORT" =~ ^[0-9]+$ ]]; then
    echo "Error: Port must be a number"
    echo "Usage: $0 <port_number>"
    exit 1
fi

# Validate port range (1-65535)
if [ "$PORT" -lt 1 ] || [ "$PORT" -gt 65535 ]; then
    echo "Error: Port must be between 1 and 65535"
    exit 1
fi

echo "Checking port $PORT..."

# Find process using the port
PID=$(lsof -ti:$PORT)

if [ -z "$PID" ]; then
    echo "✅ Port $PORT is not in use"
    exit 0
fi

echo "🔍 Found process(es) using port $PORT: $PID"

# Show process details
echo "Process details:"
ps -p $PID -o pid,ppid,user,command 2>/dev/null || echo "Could not get process details"

# Ask for confirmation before killing
echo ""
read -p "Do you want to kill the process(es) using port $PORT? (y/N): " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🔪 Killing process(es): $PID"
    
    # Try graceful kill first (SIGTERM)
    kill $PID 2>/dev/null
    
    # Wait a bit for graceful shutdown
    sleep 2
    
    # Check if process is still running
    if kill -0 $PID 2>/dev/null; then
        echo "⚠️  Process still running, forcing kill (SIGKILL)..."
        kill -9 $PID 2>/dev/null
        sleep 1
    fi
    
    # Verify the port is now free
    NEW_PID=$(lsof -ti:$PORT)
    if [ -z "$NEW_PID" ]; then
        echo "✅ Port $PORT is now free!"
    else
        echo "❌ Failed to free port $PORT. Process $NEW_PID is still using it."
        exit 1
    fi
else
    echo "❌ Operation cancelled"
    exit 1
fi
