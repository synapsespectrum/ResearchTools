#!/bin/bash
DEFAULT_FILE="training.py"
FILE_EXEC="$DEFAULT_FILE"
OUTPUT_FILE="output.out"
PID_FILE="process.pid"

prompt_for_training_file() {
    echo "How to use this script:"
    echo "  - Default training file: $DEFAULT_FILE"
    echo "  - torchrun launches 4 processes."
    echo "Do you want to enter a custom training filename? (yes/no) [no]:"
    read -r response

    if [[ "$response" =~ ^[Yy]([Ee][Ss])?$ ]]; then
        echo "Enter training filename:"
        read -r user_file
        if [ -n "$user_file" ]; then
            FILE_EXEC="$user_file"
        else
            FILE_EXEC="$DEFAULT_FILE"
            echo "No filename entered. Using default: $FILE_EXEC"
        fi
    else
        FILE_EXEC="$DEFAULT_FILE"
        echo "Using default: $FILE_EXEC"
    fi
}

start() {
    if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
        echo "Process is already running with PID $(cat "$PID_FILE")."
        return 1
    fi

    local command="torchrun --standalone --nproc_per_node=4 $FILE_EXEC"

    echo "Starting training with $FILE_EXEC..."
    $command > "$OUTPUT_FILE" 2>&1 &
    local pid=$!

    sleep 1
    if kill -0 "$pid" 2>/dev/null; then
        echo "$pid" > "$PID_FILE"
        echo "Process started with PID $pid."
    else
        echo "Failed to start process."
        return 1
    fi
}

status() {
    if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
        echo "Process is running with PID $(cat "$PID_FILE")."
    else
        echo "Process is not running."
        if [ -f "$PID_FILE" ]; then
            echo "Removing stale PID file."
            rm -f "$PID_FILE"
        fi
    fi
}

stop() {
    if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
        local pid
        pid=$(cat "$PID_FILE")
        echo "Stopping process with PID $pid..."
        kill -TERM "$pid"
        for _ in {1..5}; do
            if ! kill -0 "$pid" 2>/dev/null; then
                echo "Process stopped."
                rm -f "$PID_FILE"
                return 0
            fi
            sleep 1
        done
        echo "Process did not stop gracefully, sending SIGKILL..."
        kill -KILL "$pid" 2>/dev/null
        rm -f "$PID_FILE"
        echo "Process forcefully stopped."
    else
        echo "Process is not running."
        if [ -f "$PID_FILE" ]; then
            echo "Removing stale PID file."
            rm -f "$PID_FILE"
        fi
    fi
}

main() {
    prompt_for_training_file

    echo "What do you want to do? (start/status/stop) [start]:"
    read -r action
    if [ -z "$action" ]; then
        action="start"
    fi

    case "$action" in
        start)
            start
            ;;
        status)
            status
            ;;
        stop)
            stop
            ;;
        *)
            echo "Invalid action: $action"
            exit 1
            ;;
    esac
}

main