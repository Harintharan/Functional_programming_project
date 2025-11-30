#!/usr/bin/env pwsh
# Demo script for Budget Tracker

Write-Host "=== Budget Tracker Demo ===" -ForegroundColor Green

# Build the project first
Write-Host "Building project..." -ForegroundColor Yellow
cabal v2-build

if ($LASTEXITCODE -eq 0) {
    Write-Host "Build successful! Starting application..." -ForegroundColor Green
    Write-Host ""
    Write-Host "Available commands in the application:" -ForegroundColor Cyan
    Write-Host "1) Load transactions from CSV - Use 'sample-transactions.csv'"
    Write-Host "2) Enter transactions interactively"
    Write-Host "3) Define / update budget plan"
    Write-Host "4) Show summary & recommendations"
    Write-Host "5) Exit"
    Write-Host ""
    Write-Host "Starting the application now..." -ForegroundColor Yellow
    
    # Run the application
    cabal v2-run budget-tracker
} else {
    Write-Host "Build failed!" -ForegroundColor Red
}