#!/bin/bash

# Función para crear estructura Clean Architecture
create_feature() {
    local feature=$1
    local pages=$2
    
    # Crear estructura de carpetas
    mkdir -p "$feature/data/models"
    mkdir -p "$feature/data/repositories"
    mkdir -p "$feature/data/datasources"
    mkdir -p "$feature/domain/entities"
    mkdir -p "$feature/domain/repositories"
    mkdir -p "$feature/domain/usecases"
    mkdir -p "$feature/presentation/pages"
    mkdir -p "$feature/presentation/viewmodels"
    mkdir -p "$feature/presentation/widgets"
    
    # Crear archivos .gitkeep para carpetas vacías
    touch "$feature/data/models/.gitkeep"
    touch "$feature/data/datasources/.gitkeep"
    touch "$feature/domain/entities/.gitkeep"
    touch "$feature/domain/usecases/.gitkeep"
    touch "$feature/presentation/widgets/.gitkeep"
}

# OTP Verification
create_feature "otp" ""

# Role Selector
create_feature "role_selector" ""

# Welcome
create_feature "welcome" ""

# Forgot Password
create_feature "forgot_password" ""

# Parking (Detail, Booking, Payment)
create_feature "parking" ""

# Active Pass
create_feature "active_pass" ""

# Vehicles
create_feature "vehicles" ""

# Support & Chat
create_feature "support" ""

# Admin
create_feature "admin" ""

# Profile
create_feature "profile" ""

# Notifications
create_feature "notifications" ""

# Withdraw (Propietario)
create_feature "withdraw" ""

# Shift (Operador)
create_feature "shift" ""

echo "✅ Estructura de carpetas creada"
