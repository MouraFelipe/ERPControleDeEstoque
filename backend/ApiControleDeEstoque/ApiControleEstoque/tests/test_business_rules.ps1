# Suíte de Testes Automatizada: Regras de Negócio e Integridade do Backend
# Desenvolvido para validar o controle de estoque, compras, produtos e funcionários.

$ConnectionString = "Data Source=(localdb)\MSSQLLocalDB;Initial Catalog=trabalhofinaldb;Integrated Security=True;Encrypt=False"
$BaseUrl = "http://127.0.0.1:5010/api"

Write-Host "==========================================================" -ForegroundColor Green
Write-Host "🚀 INICIANDO SUÍTE DE TESTES AUTOMATIZADOS DO BACKEND" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green

# -------------------------------------------------------------------
# 1. GERENCIAMENTO DE INICIALIZAÇÃO DA API
# -------------------------------------------------------------------
$isListening = $false
try {
    $tcp = New-Object System.Net.Sockets.TcpClient("127.0.0.1", 5010)
    $isListening = $true
    $tcp.Close()
} catch {}

$apiProcess = $null
if (-not $isListening) {
    Write-Host "[SYSTEM] API não está rodando. Inicializando 'dotnet run'..." -ForegroundColor Yellow
    $apiProcess = Start-Process dotnet -ArgumentList "run", "--project", "." -NoNewWindow -PassThru
    
    $retries = 15
    while ($retries -gt 0 -and -not $isListening) {
        Write-Host "Waiting for API to start on port 5010... ($retries retries left)" -ForegroundColor Gray
        Start-Sleep -Seconds 1
        try {
            $tcp = New-Object System.Net.Sockets.TcpClient("127.0.0.1", 5010)
            $isListening = $true
            $tcp.Close()
        } catch {}
        $retries--
    }
}

if (-not $isListening) {
    Write-Error "FALHA CRÍTICA: Não foi possível conectar na API na porta 5010."
    exit 1
}
Write-Host "✅ API Conectada e escutando na porta 5010!" -ForegroundColor Green

# -------------------------------------------------------------------
# 2. CONEXÃO COM O BANCO DE DADOS E SEEDING SEGURO DE DADOS
# -------------------------------------------------------------------
Write-Host "[DATABASE] Conectando ao banco de dados trabalhofinaldb..." -ForegroundColor Cyan

$connection = New-Object System.Data.SqlClient.SqlConnection($ConnectionString)
try {
    $connection.Open()
} catch {
    Write-Error "FALHA CRÍTICA: Não foi possível conectar ao banco de dados LocalDB. Detalhes: $_"
    if ($apiProcess) { Stop-Process -Id $apiProcess.Id }
    exit 1
}

function Execute-Query($query, $parameters = @{}) {
    $command = New-Object System.Data.SqlClient.SqlCommand($query, $connection)
    foreach ($key in $parameters.Keys) {
        $pName = if ($key.StartsWith("@")) { $key } else { "@$key" }
        $command.Parameters.AddWithValue($pName, $parameters[$key]) | Out-Null
    }
    $adapter = New-Object System.Data.SqlClient.SqlDataAdapter($command)
    $dataset = New-Object System.Data.DataSet
    $adapter.Fill($dataset) | Out-Null
    return $dataset.Tables[0]
}

function Execute-Scalar($query, $parameters = @{}) {
    $command = New-Object System.Data.SqlClient.SqlCommand($query, $connection)
    foreach ($key in $parameters.Keys) {
        $pName = if ($key.StartsWith("@")) { $key } else { "@$key" }
        $command.Parameters.AddWithValue($pName, $parameters[$key]) | Out-Null
    }
    return $command.ExecuteScalar()
}

function Execute-NonQuery($query, $parameters = @{}) {
    $command = New-Object System.Data.SqlClient.SqlCommand($query, $connection)
    foreach ($key in $parameters.Keys) {
        $pName = if ($key.StartsWith("@")) { $key } else { "@$key" }
        $command.Parameters.AddWithValue($pName, $parameters[$key]) | Out-Null
    }
    return $command.ExecuteNonQuery()
}

# Garante lookups básicos
Execute-NonQuery(@"
IF NOT EXISTS (SELECT 1 FROM TiposEstoque WHERE IdTipoEstoque = 1)
BEGIN
    SET IDENTITY_INSERT TiposEstoque ON;
    INSERT INTO TiposEstoque (IdTipoEstoque, Descricao) VALUES (1, 'Físico');
    SET IDENTITY_INSERT TiposEstoque OFF;
END
IF NOT EXISTS (SELECT 1 FROM TiposMovimentacaoEstoque WHERE IdTipoMovimentacaoEstoque = 1)
BEGIN
    SET IDENTITY_INSERT TiposMovimentacaoEstoque ON;
    INSERT INTO TiposMovimentacaoEstoque (IdTipoMovimentacaoEstoque, Descricao) VALUES (1, 'Entrada');
    SET IDENTITY_INSERT TiposMovimentacaoEstoque OFF;
END
IF NOT EXISTS (SELECT 1 FROM TiposMovimentacaoEstoque WHERE IdTipoMovimentacaoEstoque = 2)
BEGIN
    SET IDENTITY_INSERT TiposMovimentacaoEstoque ON;
    INSERT INTO TiposMovimentacaoEstoque (IdTipoMovimentacaoEstoque, Descricao) VALUES (2, 'Saída');
    SET IDENTITY_INSERT TiposMovimentacaoEstoque OFF;
END
IF NOT EXISTS (SELECT 1 FROM TiposMovimentacaoEstoque WHERE IdTipoMovimentacaoEstoque = 3)
BEGIN
    SET IDENTITY_INSERT TiposMovimentacaoEstoque ON;
    INSERT INTO TiposMovimentacaoEstoque (IdTipoMovimentacaoEstoque, Descricao) VALUES (3, 'Descarte');
    SET IDENTITY_INSERT TiposMovimentacaoEstoque OFF;
END
IF NOT EXISTS (SELECT 1 FROM Estoque WHERE IdEstoque = 2)
BEGIN
    SET IDENTITY_INSERT Estoque ON;
    INSERT INTO Estoque (IdEstoque, IdTipoEstoque, Descricao) VALUES (2, 1, 'Depósito Central Compras');
    SET IDENTITY_INSERT Estoque OFF;
END
IF NOT EXISTS (SELECT 1 FROM Estoque WHERE IdEstoque = 3)
BEGIN
    SET IDENTITY_INSERT Estoque ON;
    INSERT INTO Estoque (IdEstoque, IdTipoEstoque, Descricao) VALUES (3, 1, 'Depósito Filial Teste');
    SET IDENTITY_INSERT Estoque OFF;
END
"@)

# Garante Produto de Teste
$IdProduto = Execute-Scalar("SELECT IdProduto FROM Produtos WHERE CodBarras = '7891234567890'")
if ($null -eq $IdProduto) {
    Execute-NonQuery("INSERT INTO Produtos (CodBarras, Descricao) VALUES ('7891234567890', 'Camiseta Polo de Teste')")
    $IdProduto = Execute-Scalar("SELECT IdProduto FROM Produtos WHERE CodBarras = '7891234567890'")
}

# Garante Fornecedor de Teste
$IdFornecedor = Execute-Scalar("SELECT IdFornecedor FROM Fornecedores WHERE CNPJ = '12.345.678/0001-99'")
if ($null -eq $IdFornecedor) {
    Execute-NonQuery("INSERT INTO Fornecedores (CNPJ, Nome) VALUES ('12.345.678/0001-99', 'Fornecedor de Testes LTDA')")
    $IdFornecedor = Execute-Scalar("SELECT IdFornecedor FROM Fornecedores WHERE CNPJ = '12.345.678/0001-99'")
}

# Garante Funcionários (Solicitador, Gestor Autenticador, Comum Autenticador)
$IdSolicitador = Execute-Scalar("SELECT IdFuncionario FROM Funcionarios WHERE Email = 'solicitador@teste.com'")
if ($null -eq $IdSolicitador) {
    Execute-NonQuery("INSERT INTO Funcionarios (Nome, Setor, Email, Senha) VALUES ('Solicitador Teste', 'Vendas', 'solicitador@teste.com', '123')")
    $IdSolicitador = Execute-Scalar("SELECT IdFuncionario FROM Funcionarios WHERE Email = 'solicitador@teste.com'")
}

$IdGestor = Execute-Scalar("SELECT IdFuncionario FROM Funcionarios WHERE Email = 'gestor@teste.com'")
if ($null -eq $IdGestor) {
    Execute-NonQuery("INSERT INTO Funcionarios (Nome, Setor, Email, Senha) VALUES ('Gestor Teste', 'Gestor', 'gestor@teste.com', 'senha123')")
    $IdGestor = Execute-Scalar("SELECT IdFuncionario FROM Funcionarios WHERE Email = 'gestor@teste.com'")
}

$IdComum = Execute-Scalar("SELECT IdFuncionario FROM Funcionarios WHERE Email = 'comum@teste.com'")
if ($null -eq $IdComum) {
    Execute-NonQuery("INSERT INTO Funcionarios (Nome, Setor, Email, Senha) VALUES ('Comum Teste', 'Vendas', 'comum@teste.com', 'senha123')")
    $IdComum = Execute-Scalar("SELECT IdFuncionario FROM Funcionarios WHERE Email = 'comum@teste.com'")
}

Write-Host "✅ Banco de dados pronto e semeado com sucesso! IDs de Teste obtidos:" -ForegroundColor Green
Write-Host "   - IdProduto: $IdProduto" -ForegroundColor Gray
Write-Host "   - IdFornecedor: $IdFornecedor" -ForegroundColor Gray
Write-Host "   - IdSolicitador: $IdSolicitador" -ForegroundColor Gray
Write-Host "   - IdGestor: $IdGestor (Gestor)" -ForegroundColor Gray
Write-Host "   - IdComum: $IdComum (Vendas)" -ForegroundColor Gray

# -------------------------------------------------------------------
# 3. ROTINAS AUXILIARES E RELATÓRIO DE RESULTADOS
# -------------------------------------------------------------------
$Results = @()

function Test-Endpoint {
    param(
        [string]$Name,
        [string]$Method,
        [string]$Endpoint,
        [object]$Body,
        [int]$ExpectedStatusCode,
        [string]$ExpectedMessageSubstring
    )

    $url = "$BaseUrl/$Endpoint"
    $headers = @{ "Content-Type" = "application/json; charset=utf-8" }
    
    $bodyBytes = $null
    if ($null -ne $Body) {
        $bodyJson = if ($Body -is [string]) { $Body } else { $Body | ConvertTo-Json -Compress }
        $bodyBytes = [System.Text.Encoding]::UTF8.GetBytes($bodyJson)
    }

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $statusCode = 0
    $responseBody = ""

    try {
        if ($Method -eq "POST") {
            $resp = Invoke-WebRequest -Uri $url -Method Post -Headers $headers -Body $bodyBytes -UseBasicParsing -ErrorAction Stop
        } elseif ($Method -eq "GET") {
            $resp = Invoke-WebRequest -Uri $url -Method Get -Headers $headers -UseBasicParsing -ErrorAction Stop
        } elseif ($Method -eq "PUT") {
            $resp = Invoke-WebRequest -Uri $url -Method Put -Headers $headers -Body $bodyBytes -UseBasicParsing -ErrorAction Stop
        } elseif ($Method -eq "DELETE") {
            $resp = Invoke-WebRequest -Uri $url -Method Delete -Headers $headers -UseBasicParsing -ErrorAction Stop
        }
        $statusCode = [int]$resp.StatusCode
        $responseBody = $resp.Content
    } catch {
        $statusCode = [int]$_.Exception.Response.StatusCode
        $streamReader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $responseBody = $streamReader.ReadToEnd()
        $streamReader.Close()
    }
    $sw.Stop()

    $passed = $true
    $failReason = ""

    if ($statusCode -ne $ExpectedStatusCode) {
        $passed = $false
        $failReason += "Código HTTP Incorreto: obtido $statusCode, esperado $ExpectedStatusCode. "
    }

    if (-not [string]::IsNullOrWhiteSpace($ExpectedMessageSubstring)) {
        if ($responseBody.IndexOf($ExpectedMessageSubstring, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
            $passed = $false
            $failReason += "Corpo de resposta não contém a mensagem esperada: '$ExpectedMessageSubstring'."
        }
    }

    $statusString = if ($passed) { "PASSED" } else { "FAILED" }
    $script:Results += [PSCustomObject]@{
        "ID"       = ("TC-" + ($script:Results.Count + 1).ToString("D3"))
        "Nome"     = $Name
        "Status"   = $statusString
        "Time"     = "$($sw.ElapsedMilliseconds) ms"
        "Details"  = if ($passed) { "Verificado com sucesso." } else { $failReason + " Resposta do server: $responseBody" }
    }
}

# -------------------------------------------------------------------
# 4. EXECUÇÃO DA MATRIZ DE CASOS DE TESTE
# -------------------------------------------------------------------

# Limpar qualquer estoque anterior do produto para garantir testes de saldo reproduzíveis
Execute-NonQuery "DELETE FROM MovimentacoesEstoque WHERE IdProduto = @IdProduto" @{ IdProduto = $IdProduto }

# --- GRUPO 1: MOVIMENTAÇÃO DE ESTOQUE (VENDA, DESCARTE, TRANSFERÊNCIA) ---

# TC-001: Venda com saldo inicial zero (deve falhar)
$vendaPayload = @{
    idProduto = $IdProduto
    idEstoque = 2
    quantidade = 5
    idFuncionarioSolicitador = $IdSolicitador
    idFuncionarioAutenticador = $IdGestor
    senhaFuncionarioAutenticador = "senha123"
    observacao = "Venda Teste 1"
}
Test-Endpoint "Venda com Saldo Insuficiente (Estoque Vazio)" "POST" "MovimentacoesEstoque/venderProduto" $vendaPayload 400 "insuficiente"

# TC-002: Lançamento manual de entrada de estoque para criar saldo (Sucesso)
$entradaPayload = @{
    idEstoque = 2
    idTipoMovimentacaoEstoque = 1 # Entrada
    idFuncionarioSolicitador = $IdSolicitador
    idFuncionarioAutenticador = $IdGestor
    idProduto = $IdProduto
    quantidade = 20
    dataHora = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss")
    observacao = "Entrada para saldo de teste"
    senhaFuncionarioAutenticador = "senha123"
}
Test-Endpoint "Lançamento de Entrada Generica (Criar Saldo)" "POST" "MovimentacoesEstoque" $entradaPayload 201 "cadastrada"

# TC-003: Venda com saldo suficiente (Sucesso)
$vendaPayload.quantidade = 8
Test-Endpoint "Venda com Saldo Suficiente" "POST" "MovimentacoesEstoque/venderProduto" $vendaPayload 201 "sucesso"

# TC-004: Venda com senha incorreta do autenticador (Falha)
$vendaPayloadWrongPwd = $vendaPayload.Clone()
$vendaPayloadWrongPwd.senhaFuncionarioAutenticador = "senha_errada"
Test-Endpoint "Venda com Senha Incorreta" "POST" "MovimentacoesEstoque/venderProduto" $vendaPayloadWrongPwd 400 "senha"

# TC-005: Venda de produto inexistente (Falha de validação prévia)
$vendaPayloadInvalido = $vendaPayload.Clone()
$vendaPayloadInvalido.idProduto = 999999
Test-Endpoint "Venda de Produto Inexistente" "POST" "MovimentacoesEstoque/venderProduto" $vendaPayloadInvalido 400 "inexistente"

# TC-006: Venda com funcionário solicitador inexistente (Falha)
$vendaPayloadInvalido = $vendaPayload.Clone()
$vendaPayloadInvalido.idFuncionarioSolicitador = 999999
Test-Endpoint "Venda com Solicitador Inexistente" "POST" "MovimentacoesEstoque/venderProduto" $vendaPayloadInvalido 400 "solicitador"

# TC-007: Venda com quantidade negativa (Falha)
$vendaPayloadInvalido = $vendaPayload.Clone()
$vendaPayloadInvalido.quantidade = -10
Test-Endpoint "Venda com Quantidade Negativa" "POST" "MovimentacoesEstoque/venderProduto" $vendaPayloadInvalido 400 "Quantidade"

# TC-008: Transferência entre depósitos com saldo suficiente (Sucesso)
$transferenciaPayload = @{
    idProduto = $IdProduto
    idEstoqueOrigem = 2
    idEstoqueDestino = 3
    quantidade = 5
    idFuncionarioSolicitador = $IdSolicitador
    idFuncionarioAutenticador = $IdGestor
    senhaFuncionarioAutenticador = "senha123"
    observacao = "Transferência Filial"
}
Test-Endpoint "Transferência com Saldo Suficiente" "POST" "MovimentacoesEstoque/transferirProduto" $transferenciaPayload 200 "sucesso"

# TC-009: Transferência com saldo insuficiente (Falha)
$transferenciaPayload.quantidade = 100
Test-Endpoint "Transferência com Saldo Insuficiente" "POST" "MovimentacoesEstoque/transferirProduto" $transferenciaPayload 400 "origem"

# TC-010: Transferência para o mesmo estoque de origem (Falha)
$transferenciaPayloadSame = $transferenciaPayload.Clone()
$transferenciaPayloadSame.idEstoqueDestino = 2
$transferenciaPayloadSame.quantidade = 1
Test-Endpoint "Transferência de Origem Igual ao Destino" "POST" "MovimentacoesEstoque/transferirProduto" $transferenciaPayloadSame 400 "iguais"

# TC-011: Descarte com saldo suficiente (Sucesso)
$descartePayload = @{
    idProduto = $IdProduto
    idEstoque = 2
    quantidade = 2
    idFuncionarioSolicitador = $IdSolicitador
    idFuncionarioAutenticador = $IdGestor
    senhaFuncionarioAutenticador = "senha123"
    observacao = "Descarte Teste 1"
}
Test-Endpoint "Descarte com Saldo Suficiente" "POST" "MovimentacoesEstoque/descartarProduto" $descartePayload 201 "sucesso"

# TC-012: Descarte com saldo insuficiente (Falha)
$descartePayloadInsuficiente = $descartePayload.Clone()
$descartePayloadInsuficiente.quantidade = 100
Test-Endpoint "Descarte com Saldo Insuficiente" "POST" "MovimentacoesEstoque/descartarProduto" $descartePayloadInsuficiente 400 "descarte"

# TC-013: Tentativa de Editar Movimentação (Falha de Operação não permitida)
$movimentacaoValida = @{
    idMovimentacaoEstoque = 1
    idEstoque = 2
    idTipoMovimentacaoEstoque = 1
    idFuncionarioSolicitador = $IdSolicitador
    idFuncionarioAutenticador = $IdGestor
    idProduto = $IdProduto
    quantidade = 10
    dataHora = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss")
    descricao = "Qualquer coisa"
}
Test-Endpoint "Editar Movimentação (PUT)" "PUT" "MovimentacoesEstoque/1" $movimentacaoValida 400 "permitida"

# TC-014: Tentativa de Excluir Movimentação (Falha de Operação não permitida)
Test-Endpoint "Excluir Movimentação (DELETE)" "DELETE" "MovimentacoesEstoque/1" $null 400 "permitida"


# --- GRUPO 2: COMPRAS MESTRES (COM ENTRADA AUTOMÁTICA) ---

# TC-015: Registro de Compra Mestre no Estoque 2 (Sucesso + Incremento de Saldo)
$compraPayload = @{
    idFornecedor = $IdFornecedor
    idProduto = $IdProduto
    idFuncionarioSolicitador = $IdSolicitador
    idFuncionarioAutenticador = $IdGestor
    idEstoque = 2
    idTipoMovimentacaoEstoque = 1
    quantidade = 15
    data = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss")
}
Test-Endpoint "Compra Mestre no Estoque 2" "POST" "Compras/Compra" $compraPayload 201 "sucesso"

# TC-016: Registro de Compra Mestre com Autenticador não-Gestor (Falha de permissão)
$compraPayloadComum = $compraPayload.Clone()
$compraPayloadComum.idFuncionarioAutenticador = $IdComum
Test-Endpoint "Compra Mestre com Autenticador Comum (Não-Gestor)" "POST" "Compras/Compra" $compraPayloadComum 400 "Gestor"

# TC-017: Registro de Compra com Fornecedor Inexistente (Falha de validação)
$compraPayloadInvalido = $compraPayload.Clone()
$compraPayloadInvalido.idFornecedor = 999999
Test-Endpoint "Compra com Fornecedor Inexistente" "POST" "Compras/Compra" $compraPayloadInvalido 400 "Fornecedor"

# TC-018: Registro de Compra com Produto Inexistente (Falha de validação)
$compraPayloadInvalido = $compraPayload.Clone()
$compraPayloadInvalido.idProduto = 999999
Test-Endpoint "Compra com Produto Inexistente" "POST" "Compras/Compra" $compraPayloadInvalido 400 "Produto"


# --- GRUPO 3: PRODUTOS (CADASTRO E REGRAS DE CÓDIGO DE BARRAS) ---

# TC-019: Criar Produto com Sucesso
$novoProdutoPayload = @{
    codBarras = "9999999999999"
    descricao = "Produto Único de Testes"
}
# Limpa se já existir do teste passado
Execute-NonQuery("DELETE FROM Produtos WHERE CodBarras = '9999999999999'")
Test-Endpoint "Cadastro de Produto com Sucesso" "POST" "Produtos" $novoProdutoPayload 201 "sucesso"

# TC-020: Criar Produto com Código de Barras Duplicado (Falha)
Test-Endpoint "Cadastro de Produto com Código de Barras Duplicado" "POST" "Produtos" $novoProdutoPayload 400 "existe"

# TC-021: Obter Quantidade de Produto por Estoque (Sucesso)
Test-Endpoint "Obter Quantidade por Estoque" "GET" "Produtos/quantPorEstoque/$IdProduto" $null 200 ""

# TC-022: Obter Movimentações Recentes do Produto (Sucesso)
Test-Endpoint "Obter Movimentações Recentes" "GET" "Produtos/movimentacoesRecentes/$IdProduto" $null 200 ""

# TC-023: Tentativa de Excluir Produto com Dependências (Falha de Integridade SQL)
Test-Endpoint "Excluir Produto Associado a Compras/Movimentações (Falha)" "DELETE" "Produtos/$IdProduto" $null 400 "diretamente"


# --- GRUPO 4: TESTES DE CAOS E TENTATIVAS DE QUEBRA (TC-024 a TC-039) ---

# TC-024: SQL Injection nos Parâmetros de Pesquisa de Produto
Test-Endpoint "SQL Injection na Busca de Produtos" "GET" "Produtos/descricao/' OR 1=1 --" $null 200 ""

# TC-025: Pesquisa de Produto com Caracteres Especiais e Curingas SQL
Test-Endpoint "Busca com Curingas SQL (%)" "GET" "Produtos/descricao/%" $null 200 ""

# TC-026: Quantidade Gigante (Integer Overflow) na Venda
$vendaPayloadOverflow = $vendaPayload.Clone()
$vendaPayloadOverflow.quantidade = 9999999999
Test-Endpoint "Venda com Overflow de Quantidade (Int32)" "POST" "MovimentacoesEstoque/venderProduto" $vendaPayloadOverflow 400 ""

# TC-027: Payload JSON Completamente Malformado (POST)
Test-Endpoint "Payload JSON Malformado" "POST" "MovimentacoesEstoque" '{"invalid_json: yes' 400 ""

# TC-028: ID de Produto Inválido/Negativo em Obter Quantidade por Estoque
Test-Endpoint "Quantidade por Estoque com ID Negativo" "GET" "Produtos/quantPorEstoque/-5" $null 400 "maior que zero"

# TC-029: Venda com Funcionário Autenticador Inexistente
$vendaPayloadInexistente = $vendaPayload.Clone()
$vendaPayloadInexistente.idFuncionarioAutenticador = 999999
Test-Endpoint "Venda com Autenticador Inexistente" "POST" "MovimentacoesEstoque/venderProduto" $vendaPayloadInexistente 400 "inexistente"

# TC-030: Registro de Compra com Quantidade Negativa
$compraPayloadNegativa = $compraPayload.Clone()
$compraPayloadNegativa.quantidade = -5
Test-Endpoint "Compra com Quantidade Negativa" "POST" "Compras/Compra" $compraPayloadNegativa 400 ""

# TC-031: Criar Fornecedor com Sucesso (para testes de integridade)
$novoFornecedorPayload = @{
    cnpj = "88.888.888/0001-88"
    nome = "Fornecedor Caos LTDA"
}
Execute-NonQuery "DELETE FROM Fornecedores WHERE CNPJ = '88.888.888/0001-88'"
Test-Endpoint "Cadastro de Fornecedor com Sucesso" "POST" "Fornecedores" $novoFornecedorPayload 201 "sucesso"

# TC-032: Criar Fornecedor com CNPJ Duplicado (Falha)
Test-Endpoint "Cadastro de Fornecedor com CNPJ Duplicado" "POST" "Fornecedores" $novoFornecedorPayload 400 "cadastrado"

# TC-033: Criar Fornecedor com Nome/CNPJ Vazios (Falha)
$fornecedorVazioPayload = @{
    cnpj = ""
    nome = ""
}
Test-Endpoint "Cadastro de Fornecedor com Dados Vazios" "POST" "Fornecedores" $fornecedorVazioPayload 400 "obrigat"

# TC-034: Exclusão de Fornecedor Inexistente (Falha/Not Found)
Test-Endpoint "Excluir Fornecedor Inexistente" "DELETE" "Fornecedores/999999" $null 404 "encontrado"

# TC-035: Busca de Fornecedor por CNPJ Inexistente (Falha/Not Found)
Test-Endpoint "Busca por CNPJ Inexistente" "GET" "Fornecedores/cnpj/99999999000199" $null 404 "encontrado"

# TC-036: Cadastro de Produto com Código de Barras Vazio (Falha)
$produtoCodBarrasVazio = @{
    codBarras = ""
    descricao = "Produto Sem Código"
}
Test-Endpoint "Cadastro de Produto com Código Vazio" "POST" "Produtos" $produtoCodBarrasVazio 400 "obrigat"

# TC-037: Modificação de Produto com ID URL Inconsistente com Corpo (Falha)
$produtoPutPayload = @{
    idProduto = 999
    codBarras = "9999999999999"
    descricao = "Tentativa PUT Inconsistente"
}
Test-Endpoint "PUT Produto com IDs Inconsistentes" "PUT" "Produtos/5" $produtoPutPayload 400 "corresponde"

# TC-038: Login com Credenciais Inválidas ou Inexistentes (Falha)
$loginInvalidoPayload = @{
    email = "naoexiste@caos.com"
    senha = "senha_errada"
}
Test-Endpoint "Autenticação com Credenciais Inválidas" "POST" "Auth/login" $loginInvalidoPayload 401 "Senha"

# TC-039: Alterar Senha com ID de Funcionário Negativo (Falha)
$alterarSenhaPayload = @{
    idFuncionario = -1
    email = "gestor@teste.com"
    senhaAtual = "senha123"
    novaSenha = "novasenha123"
}
Test-Endpoint "Alterar Senha com ID Negativo" "POST" "Auth/alterar-senha" $alterarSenhaPayload 400 "maior que zero"


# -------------------------------------------------------------------
# 5. LIMPEZA DOS DADOS DE TESTE (CLEANUP)
# -------------------------------------------------------------------
Write-Host "[CLEANUP] Excluindo registros criados e limpando banco..." -ForegroundColor Cyan

Execute-NonQuery "DELETE FROM Compras WHERE IdProduto = @IdProduto" @{ IdProduto = $IdProduto }
Execute-NonQuery "DELETE FROM MovimentacoesEstoque WHERE IdProduto = @IdProduto" @{ IdProduto = $IdProduto }
Execute-NonQuery("DELETE FROM Produtos WHERE CodBarras = '9999999999999'")
Execute-NonQuery "DELETE FROM Fornecedores WHERE CNPJ = '88.888.888/0001-88'"

# -------------------------------------------------------------------
# 6. RELATÓRIO FINAL
# -------------------------------------------------------------------
Write-Host ""
Write-Host "==========================================================" -ForegroundColor Green
Write-Host "📊 RELATÓRIO CONSOLIDADO DE EXECUÇÃO DE TESTES" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green

$format = "{0,-7} | {1,-38} | {2,-8} | {3,-10}"
Write-Host ($format -f "ID", "CASO DE TESTE", "STATUS", "TEMPO") -ForegroundColor White
Write-Host "------------------------------------------------------------------------" -ForegroundColor Gray

$allPassed = $true
foreach ($result in $script:Results) {
    $color = "Green"
    if ($result.Status -eq "FAILED") {
        $color = "Red"
        $allPassed = $false
    }
    
    $statusText = "[$($result.Status)]"
    Write-Host ("{0,-7} | {1,-38} | " -f $result.ID, $result.Nome) -NoNewline
    Write-Host ("{0,-8}" -f $statusText) -ForegroundColor $color -NoNewline
    Write-Host " | $($result.Time)"
    
    if ($result.Status -eq "FAILED") {
        Write-Host "   ⤷ Detalhes: $($result.Details)" -ForegroundColor Red
    }
}
Write-Host "------------------------------------------------------------------------" -ForegroundColor Gray

if ($allPassed) {
    Write-Host "🎉 TODOS OS CASOS DE TESTE PASSARAM COM SUCESSO!" -ForegroundColor Green
} else {
    Write-Warning "⚠️ ALGUNS CASOS DE TESTE FALHARAM. REVISE OS DETALHES ACIMA."
}

# Finaliza o processo em segundo plano se nós o iniciamos
if ($null -ne $apiProcess) {
    Write-Host "[SYSTEM] Parando API de testes..." -ForegroundColor Yellow
    Stop-Process -Id $apiProcess.Id -Force
}

$connection.Close()
if ($allPassed) { exit 0 } else { exit 1 }
