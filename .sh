#!/bin/bash

# ===============================
# Auto Java Build & WAR Script
# ===============================

# Check Java & javac
if ! command -v java &> /dev/null || ! command -v javac &> /dev/null; then
    echo "❌ Java/Javac not installed."
    exit 1
fi

echo "✅ Java environment OK"

# Clean old class files and build folder
echo "Cleaning old build..."
find . -name "*.class" -type f -delete
rm -rf build
mkdir -p build/WEB-INF/classes

# Find all Java files
echo "Finding all Java source files..."
find . -name "*.java" > sources.txt
if [ ! -s sources.txt ]; then
    echo "❌ No Java files found."
    exit 1
fi

# Detect main class automatically
MAIN_CLASS=$(grep -rl "public static void main" $(cat sources.txt) | head -n 1)
if [ -z "$MAIN_CLASS" ]; then
    echo "❌ No class with main() found."
    exit 1
fi

# Convert file path to Java class path
MAIN_CLASS=${MAIN_CLASS#./}           # remove leading ./
MAIN_CLASS=${MAIN_CLASS//\//.}        # replace / with .
MAIN_CLASS=${MAIN_CLASS%.java}        # remove .java extension

echo "✅ Detected main class: $MAIN_CLASS"

# Compile all Java files
echo "Compiling Java files..."
javac @sources.txt -d build/WEB-INF/classes

if [ $? -ne 0 ]; then
    echo "❌ Compilation failed"
    exit 1
fi
echo "✅ Compilation successful"

# Copy resources automatically (any non-java files)
echo "Copying resources..."
find . -type f ! -name "*.java" ! -name "*.class" ! -path "./build/*" -exec bash -c '
    for f; do
        dest="build/${f#./}"
        mkdir -p "$(dirname "$dest")"
        cp "$f" "$dest"
    done
' bash {} +

# Generate WAR file
WAR_FILE="javaproject.war"
cd build
jar cvf ../$WAR_FILE *
cd ..

echo "✅ WAR file generated: $WAR_FILE"

# Run the program (optional)
echo "Running program..."
java -cp build/WEB-INF/classes $MAIN_CLASS
