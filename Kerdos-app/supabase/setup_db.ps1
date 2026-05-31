# ============================================================
# Kerdos - Script de Setup de Base de Datos
# ============================================================
# Requisito: Supabase CLI instalado (npm install -g supabase)
# ============================================================

$ErrorActionPreference = "Stop"
$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $projectDir

Write-Host "╔══════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║        Kerdos - Setup de Base de Datos          ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Check if Supabase CLI is installed
try {
    supabase --version | Out-Null
} catch {
    Write-Host "❌ Supabase CLI no encontrado. Instálalo con:" -ForegroundColor Red
    Write-Host "   npm install -g supabase" -ForegroundColor Yellow
    exit 1
}

# Check if logged in
$loginStatus = supabase login 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  No has iniciado sesión en Supabase CLI." -ForegroundColor Yellow
    Write-Host "   Ve a https://supabase.com/dashboard/account/tokens" -ForegroundColor Yellow
    Write-Host "   Crea un Personal Access Token y pégalo arriba." -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ Supabase CLI listo" -ForegroundColor Green
Write-Host ""

# Link to project
Write-Host "🔗 Vinculando al proyecto bdistkrcwwfxcxubsyfl..." -ForegroundColor Cyan
supabase link --project-ref bdistkrcwwfxcxubsyfl 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error al vincular. Verifica tu acceso al proyecto." -ForegroundColor Red
    exit 1
}

Write-Host "✅ Proyecto vinculado" -ForegroundColor Green
Write-Host ""

# Push migrations
Write-Host "📦 Aplicando migraciones..." -ForegroundColor Cyan
supabase db push 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error al aplicar migraciones." -ForegroundColor Red
    exit 1
}

Write-Host "✅ Migraciones aplicadas" -ForegroundColor Green
Write-Host ""

# Apply seed data
Write-Host "🌱 Insertando datos semilla (contenido del MVP)..." -ForegroundColor Cyan
supabase db execute --file supabase/seed.sql 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  No se pudieron insertar los datos semilla automáticamente." -ForegroundColor Yellow
    Write-Host "   Puedes insertarlos manualmente desde el SQL Editor de Supabase." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "╔══════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║      ✅ Base de datos lista para Kerdos!        ║" -ForegroundColor Green
Write-Host "╚══════════════════════════════════════════════════╝" -ForegroundColor Green
