#!/bin/bash
# Simple install script for setting up dev tools

echo "Starting installation..."
echo "Updating package list..."
sudo apt-get update -y

echo "Installing curl..."
sudo apt-get install -y curl

echo "Installation complete!"
