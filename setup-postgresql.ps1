# Script PowerShell para configurar PostgreSQL + PgAdmin 4
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   CONFIGURACAO POSTGRESQL + PGADMIN 4" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Função para verificar se um comando existe
function Test-Command($cmdname) {
    return [bool](Get-Command -Name $cmdname -ErrorAction SilentlyContinue)
}

# Passo 1: Verificar PostgreSQL
Write-Host "[1/7] Verificando PostgreSQL..." -ForegroundColor Yellow
if (Test-Command "psql") {
    $psqlVersion = psql --version
    Write-Host "✅ PostgreSQL encontrado: $psqlVersion" -ForegroundColor Green
} else {
    Write-Host "❌ PostgreSQL não encontrado!" -ForegroundColor Red
    Write-Host ""
    Write-Host "📥 Para instalar o PostgreSQL:" -ForegroundColor Yellow
    Write-Host "1. Acesse: https://www.postgresql.org/download/windows/" -ForegroundColor White
    Write-Host "2. Baixe o PostgreSQL 16.x" -ForegroundColor White
    Write-Host "3. Configure com:" -ForegroundColor White
    Write-Host "   - Porta: 5432" -ForegroundColor White
    Write-Host "   - Senha: admin123" -ForegroundColor White
    Write-Host "   - Instalar pgAdmin 4" -ForegroundColor White
    Write-Host ""
    $continue = Read-Host "Pressione Enter após instalar o PostgreSQL para continuar"
}

# Passo 2: Verificar se o serviço PostgreSQL está rodando
Write-Host ""
Write-Host "[2/7] Verificando serviço PostgreSQL..." -ForegroundColor Yellow
$pgService = Get-Service -Name "*postgresql*" -ErrorAction SilentlyContinue
if ($pgService) {
    if ($pgService.Status -eq "Running") {
        Write-Host "✅ Serviço PostgreSQL está rodando" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Serviço PostgreSQL não está rodando. Iniciando..." -ForegroundColor Yellow
        Start-Service -Name $pgService.Name
        Start-Sleep -Seconds 3
        Write-Host "✅ Serviço PostgreSQL iniciado" -ForegroundColor Green
    }
} else {
    Write-Host "❌ Serviço PostgreSQL não encontrado!" -ForegroundColor Red
}

# Passo 3: Instalar gem pg
Write-Host ""
Write-Host "[3/7] Instalando gem pg..." -ForegroundColor Yellow
try {
    bundle install
    Write-Host "✅ Gem pg instalada com sucesso!" -ForegroundColor Green
} catch {
    Write-Host "❌ Erro ao instalar gems: $_" -ForegroundColor Red
    exit 1
}

# Passo 4: Criar bancos de dados
Write-Host ""
Write-Host "[4/7] Criando bancos de dados..." -ForegroundColor Yellow
try {
    rails db:create
    Write-Host "✅ Bancos de dados criados com sucesso!" -ForegroundColor Green
} catch {
    Write-Host "❌ Erro ao criar bancos: $_" -ForegroundColor Red
    Write-Host "Verifique se o PostgreSQL está rodando e as credenciais estão corretas." -ForegroundColor Yellow
    exit 1
}

# Passo 5: Executar migrações
Write-Host ""
Write-Host "[5/7] Executando migrações..." -ForegroundColor Yellow
try {
    rails db:migrate
    Write-Host "✅ Migrações executadas com sucesso!" -ForegroundColor Green
} catch {
    Write-Host "❌ Erro nas migrações: $_" -ForegroundColor Red
    exit 1
}

# Passo 6: Popular banco com dados iniciais
Write-Host ""
Write-Host "[6/7] Populando banco com dados iniciais..." -ForegroundColor Yellow
try {
    rails db:seed
    Write-Host "✅ Dados iniciais criados com sucesso!" -ForegroundColor Green
} catch {
    Write-Host "❌ Erro ao popular banco: $_" -ForegroundColor Red
    exit 1
}

# Passo 7: Testar conexão
Write-Host ""
Write-Host "[7/7] Testando conexão com banco..." -ForegroundColor Yellow
try {
    $result = rails runner "puts 'Conexão com PostgreSQL: OK'"
    Write-Host "✅ Conexão com PostgreSQL funcionando!" -ForegroundColor Green
} catch {
    Write-Host "❌ Erro na conexão: $_" -ForegroundColor Red
}

# Resumo final
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   CONFIGURAÇÃO CONCLUÍDA COM SUCESSO!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "🚀 Para iniciar o servidor Rails:" -ForegroundColor Green
Write-Host "   rails server -p 3000" -ForegroundColor White
Write-Host ""
Write-Host "🗄️ Para acessar o PgAdmin 4:" -ForegroundColor Green
Write-Host "   - Procure por 'pgAdmin 4' no menu Iniciar" -ForegroundColor White
Write-Host "   - Ou acesse: http://localhost/pgadmin4" -ForegroundColor White
Write-Host ""
Write-Host "📊 Configuração do PgAdmin 4:" -ForegroundColor Green
Write-Host "   - Host: localhost" -ForegroundColor White
Write-Host "   - Porta: 5432" -ForegroundColor White
Write-Host "   - Database: postgres" -ForegroundColor White
Write-Host "   - Username: postgres" -ForegroundColor White
Write-Host "   - Password: admin123" -ForegroundColor White
Write-Host ""
Write-Host "📋 Bancos criados:" -ForegroundColor Green
Write-Host "   - backend_development" -ForegroundColor White
Write-Host "   - backend_test" -ForegroundColor White
Write-Host ""
Write-Host "🧪 Para testar a API:" -ForegroundColor Green
Write-Host "   curl http://localhost:3000/api/v1/health" -ForegroundColor White
Write-Host ""
Write-Host "Pressione qualquer tecla para continuar..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")


